/*
 * This program is free software; you can redistribute it and/or modify it
 * under the terms of the GNU General Public License as published by the
 * Free Software Foundation; either version 2 of the License, or (at your
 * option) any later version.
 *
 * This program is distributed in the hope that it will be useful, but WITHOUT
 * ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
 * FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
 * more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program. If not, see <http://www.gnu.org/licenses/>.
 */

// Swamp of Sorrows: the Harborage and Splinterspear (With Dying Breath, Remember the Light).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "CreatureTextMgr.h"
#include "ObjectAccessor.h"
#include "Player.h"

/*######
## With Dying Breath (27911, Horde): Helgrum's last moments
######*/

enum WithDyingBreath
{
    QUEST_WITH_DYING_BREATH         = 27911,
    NPC_HELGRUM_THE_SWIFT           = 1442,

    TALK_HELGRUM_WATCH_OVER_YOU     = 0,    // 1442 group 0: bt 49703 "Be strong, Neeka. I will watch over you..." (say)
    TALK_NEEKA_CRIES                = 0,    // 47041 group 0: bt 6104 "%s cries." (text emote, row emote 18 EMOTE_ONESHOT_CRY)

    EVENT_WDB_HELGRUM_RISES         = 1,
    EVENT_WDB_HELGRUM_DIES,
    EVENT_WDB_NEEKA_CRIES,
    EVENT_WDB_RESTORE_DELAYS,
};

// ===== With Dying Breath: the scene's choices, in one place =====
// Sourced (wiki quest_27911 "On accept"; Wowhead 27911 2011-08-25 [+13], 2012-04-30 [+23], 2014-05-19 [+1]): it plays on accept;
// Helgrum gets up out of bed, says "Be strong, Neeka. I will watch over you..." and dies with the normal death animation; Neeka
// cries; afterwards he is there again "like nothing happened", and every abandon and retake plays it again. Ours: the times below,
// about 30 s until he is back in bed (less in practice: he has no loot, so Creature::AllLootRemovedFromCorpse shortens corpse and
// respawn time by Rate.Corpse.Decay.Looted, about 17-18 s with the default 0.5; harmless, the delay restore waits until he is
// alive), and that it is public (everyone on the tower sees and hears it).
// Guard: an accept plays the scene when Helgrum lies alive in his bed and no scene is under way; an accept while one is (he is
// standing, dead, or not yet back) watches that one.
static constexpr uint32 WdbHelgrumRisesMs       = 1000;   // he stands up and says his line
static constexpr uint32 WdbHelgrumDiesMs        = 3500;   // he dies
static constexpr uint32 WdbNeekaCriesMs         = 4500;   // she cries
static constexpr uint32 WdbCorpseSeconds        = 25;     // his body lies by the bed this long...
static constexpr uint32 WdbRespawnSeconds       = 5;      // ...and he is back in bed (template addon StandState 3) this much later
static constexpr float  WdbHelgrumRange         = 15.0f;  // Helgrum's bed is 1.4 yd from Neeka (spawns 88553 / 88551)

// 47041 - Neeka Bloodscar
// With Dying Breath has no objective and completes on accept (Player::AddQuestAndCheckCompletion), so the scene carries no
// credit. The AI's sQuestAccept is called from AddQuestAndCheckCompletion for a creature quest giver (Player.cpp:19174); a
// share-accepted player fires no creature hook and plays nothing (nothing is lost). Helgrum's death and return use his own
// corpse and respawn delays (Creature::setDeathState: respawn = respawn delay + corpse delay), so he is back in bed even if Neeka
// dies meanwhile; the delays are put back once he is up (if Neeka's AI is gone by then they stay 25 / 5 s: harmless, nothing
// else kills him: faction 29, unit_flags 768). He kills himself: no loot recipient, so no loot, experience or reputation.
// If Neeka dies or evades after he stood up but before he died, he lies down in his bed again and the scene is over.
struct npc_neeka_bloodscar : public ScriptedAI
{
    explicit npc_neeka_bloodscar(Creature* creature) : ScriptedAI(creature) { }

    void sQuestAccept(Player* /*player*/, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_WITH_DYING_BREATH || _sceneActive)
            return;     // he is up and about to die: this accept watches that

        Creature* helgrum = ObjectAccessor::GetCreature(*me, _helgrumGUID);
        if (!helgrum)
            helgrum = me->FindNearestCreature(NPC_HELGRUM_THE_SWIFT, WdbHelgrumRange, true);
        if (!helgrum || !helgrum->IsAlive() || !helgrum->IsInWorld())
            return;     // dead, or not yet back in his bed: the scene under way is the one to watch

        _helgrumGUID = helgrum->GetGUID();
        _sceneActive = true;
        _events.ScheduleEvent(EVENT_WDB_HELGRUM_RISES, WdbHelgrumRisesMs);
        _events.ScheduleEvent(EVENT_WDB_HELGRUM_DIES, WdbHelgrumDiesMs);
        _events.ScheduleEvent(EVENT_WDB_NEEKA_CRIES, WdbNeekaCriesMs);
    }

    void JustDied(Unit* /*killer*/) override
    {
        StopScene();
    }

    void EnterEvadeMode() override
    {
        StopScene();
        ScriptedAI::EnterEvadeMode();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
            RunEvent(eventId);

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    void RunEvent(uint32 eventId)
    {
        Creature* helgrum = ObjectAccessor::GetCreature(*me, _helgrumGUID);
        switch (eventId)
        {
            case EVENT_WDB_HELGRUM_RISES:
                if (helgrum && helgrum->IsAlive())
                {
                    helgrum->SetStandState(UNIT_STAND_STATE_STAND);
                    sCreatureTextMgr->SendChat(helgrum, TALK_HELGRUM_WATCH_OVER_YOU);
                }
                break;
            case EVENT_WDB_HELGRUM_DIES:
                _sceneActive = false;   // from now on "he is dead" guards the replay, until he is back in his bed
                if (helgrum && helgrum->IsAlive())
                {
                    if (!_delaysSaved)
                    {
                        _oldCorpseDelay = helgrum->GetCorpseDelay();
                        _oldRespawnDelay = helgrum->GetRespawnDelay();
                        _delaysSaved = true;
                    }
                    helgrum->SetCorpseDelay(WdbCorpseSeconds);
                    helgrum->SetRespawnDelay(WdbRespawnSeconds);
                    helgrum->Kill(helgrum);
                    _events.ScheduleEvent(EVENT_WDB_RESTORE_DELAYS, (WdbCorpseSeconds + WdbRespawnSeconds + 1) * IN_MILLISECONDS);
                }
                break;
            case EVENT_WDB_NEEKA_CRIES:
                Talk(TALK_NEEKA_CRIES);
                break;
            case EVENT_WDB_RESTORE_DELAYS:
                if (helgrum && helgrum->IsAlive())
                {
                    helgrum->SetCorpseDelay(_oldCorpseDelay);
                    helgrum->SetRespawnDelay(_oldRespawnDelay);
                }
                else if (helgrum)
                    _events.ScheduleEvent(EVENT_WDB_RESTORE_DELAYS, 1 * IN_MILLISECONDS);
                break;
            default:
                break;
        }
    }

    // Neeka died or evaded during the scene: a Helgrum still standing lies down in his bed again and the scene is over; a dead
    // one comes back by his own delays
    void StopScene()
    {
        if (!_sceneActive)
            return;
        _sceneActive = false;

        _events.CancelEvent(EVENT_WDB_HELGRUM_RISES);
        _events.CancelEvent(EVENT_WDB_HELGRUM_DIES);
        _events.CancelEvent(EVENT_WDB_NEEKA_CRIES);

        if (Creature* helgrum = ObjectAccessor::GetCreature(*me, _helgrumGUID))
            if (helgrum->IsAlive())
                helgrum->SetStandState(UNIT_STAND_STATE_SLEEP);
    }

    EventMap _events;
    ObjectGuid _helgrumGUID;
    bool _sceneActive = false;
    bool _delaysSaved = false;
    uint32 _oldCorpseDelay = 0;
    uint32 _oldRespawnDelay = 0;
};

void AddSC_swamp_of_sorrows_harborage()
{
    RegisterCreatureAI(npc_neeka_bloodscar);
}
