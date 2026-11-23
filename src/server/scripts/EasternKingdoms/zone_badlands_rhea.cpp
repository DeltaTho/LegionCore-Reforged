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

// Badlands: Rhea and the Red Dragonflight (Rheastrasza, Blam, the Gift and the Final Note).
//
// Quest support: 27771 Third Sample: Implanted Eggs (Nyxondra beaten into submission).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SmartAI.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "zone_hillsbrad_scene.h"
#include <algorithm>

/*######
## Nyxondra (46658): Lifting the Veil 27770's vision and Third Sample: Implanted Eggs 27771
######*/

enum Nyxondra
{
    // creature_text 46658 (Legion's own rows, emotes): "%s slumps down in exhaustion." (BT 46759), "%s appears to be waking up!" (46760)
    TALK_NYXONDRA_SLUMPS                        = 0,
    TALK_NYXONDRA_WAKES                         = 1,

    FACTION_NYXONDRA_SUBDUED                    = 35
};

int32 const NyxondraSubmitPct = 36;                         // ours (MoP): "beat her into submission", at about a third
uint32 const NyxondraSubmissionMs = 15 * IN_MILLISECONDS;   // ours (MoP): she lies down about 15 s
float const NyxondraTextRange = 50.0f;

// 46658 - Nyxondra
// Derived from SmartAI: her Legion rows keep running (the summoned vision's prison bubble 87169 and its credit for Lifting the
// Veil, Flame Breath 8873 in combat).
// - A summoned copy (Rhea's 15 s vision for Lifting the Veil, under Nyxondra's Prison) is a vision only: friendly, passive and
//   unhurt (ours: Legion summoned her with her hostile template faction, so she could be pulled in her 15 s).
// - The captive at her spot (250311) cannot die: at about a third of her health she stops fighting, turns friendly and lies down
//   ("slumps down in exhaustion"), and 15 s later gets up ("appears to be waking up!"), hostile again, and walks home at full
//   health (the evade). Her implanted eggs lie at her spot and are taken while she lies down (Wowhead 2010-11-27 [+15],
//   2011-01-29 [+3] "only reduces her health to 1"; wiki 27771 notes). Legion's SmartAI has no COMBAT_STOP and no MOVE_OFFSET
//   action (MoP 203 / 114 are SET_KD / RISE_UP here), so this is C++.
// Each line goes to the players near her who see her (she is quest-invisible to everyone without 87007).
struct npc_badlands_nyxondra : public SmartAI
{
    explicit npc_badlands_nyxondra(Creature* creature) : SmartAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _vision = true;
        me->setFaction(FACTION_NYXONDRA_SUBDUED);
        me->SetReactState(REACT_PASSIVE);
        SmartAI::IsSummonedBy(summoner);
    }

    void JustRespawned() override
    {
        _subdued = false;
        _wakeTimer = 0;
        SmartAI::JustRespawned();
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void AttackStart(Unit* who) override
    {
        if (_vision || _subdued)
            return;
        SmartAI::AttackStart(who);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (_vision || _subdued)
            return;
        SmartAI::MoveInLineOfSight(who);
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
    {
        SmartAI::DamageTaken(attacker, damage, dmgType);

        if (_vision || _subdued)
        {
            damage = 0;
            return;
        }

        // Never killed: at most down to 1 hp
        if (damage >= me->GetHealth())
            damage = me->GetHealth() > 1 ? uint32(me->GetHealth() - 1) : 0;

        if (me->HealthBelowPctDamaged(NyxondraSubmitPct, damage))
            Submit(attacker);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_subdued)
        {
            // Lying down, friendly and passive: no SmartAI update, whose victim update would evade her at once. The blow that
            // beat her down may have put its attacker back on her threat list after DamageTaken: out of combat again
            if (me->isInCombat())
            {
                me->CombatStop(true);
                me->DeleteThreatList();
            }

            if (_wakeTimer <= diff)
                Wake();
            else
                _wakeTimer -= diff;
            return;
        }

        SmartAI::UpdateAI(diff);
    }

private:
    void Submit(Unit* attacker)
    {
        _subdued = true;
        _wakeTimer = NyxondraSubmissionMs;

        me->InterruptNonMeleeSpells(false);
        me->CombatStop(true);
        me->DeleteThreatList();
        me->setFaction(FACTION_NYXONDRA_SUBDUED);    // an invalid target: players and their pets stop
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->StopMoving();
        me->SetStandState(UNIT_STAND_STATE_SLEEP);
        TalkToWatchers(TALK_NYXONDRA_SLUMPS, attacker);
    }

    void Wake()
    {
        _subdued = false;
        _wakeTimer = 0;

        TalkToWatchers(TALK_NYXONDRA_WAKES, nullptr);
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->RestoreFaction();
        me->SetReactState(REACT_AGGRESSIVE);
        me->SetFullHealth();
        // Home to her spot (the evade also gives her addon aura, the quest invisibility, back after its aura wipe)
        EnterEvadeMode();
    }

    // The emote to every player near her who sees her, and to the one who beat her down
    void TalkToWatchers(uint8 group, Unit* attacker)
    {
        Player* beater = attacker ? attacker->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, NyxondraTextRange);
        for (Player* player : players)
            if (player == beater || player->canSeeOrDetect(me))
                TalkToPlayer(me, group, player);

        if (beater && std::find(players.begin(), players.end(), beater) == players.end())
            TalkToPlayer(me, group, beater);
    }

    bool _vision = false;
    bool _subdued = false;
    uint32 _wakeTimer = 0;
};

void AddSC_badlands_rhea()
{
    RegisterCreatureAI(npc_badlands_nyxondra);
}
