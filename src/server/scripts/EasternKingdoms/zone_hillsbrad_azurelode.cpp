/*
 * Copyright (C) 2008-2012 TrinityCore <http://www.trinitycore.org/>
 * Copyright (C) 2006-2009 ScriptDev2 <https://scriptdev2.svn.sourceforge.net/>
 *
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

// Hillsbrad Foothills: Azurelode Mine (Coastal Delicacies).
//
// Coastal Delicacies! (28146): the Hungry Mine Creeper eats the murlocs its player killed.
// Sourced: the quest text ("Whatever you kill, it'll eat!"), Wowhead comments from 4.0.3 (the spider eats the corpses of the
// murlocs you killed, not other players' kills, and does not need the killing blow), the spell 88898 Devour Murloc (an instant
// dummy with its own visual; the same in 7.3.5) and the credit NPC 47752 Murloc Eaten Proxy.
// Ours (as on MoP, where the user played it): the 30 yd search, the pause while it eats and the give-up time when a corpse
// cannot be reached. Legion-only and ours: one spider at a time and a new one 2 s after the old one died or expired.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "Player.h"
#include "PetDefines.h"
#include "ObjectAccessor.h"
#include "SpellScript.h"
#include "SpellMgr.h"
#include "WorldSession.h"
#include <set>

namespace
{

/*######
## Coastal Delicacies! (28146)
######*/

enum CoastalDelicacies
{
    QUEST_COASTAL_DELICACIES        = 28146,
    NPC_MURLOC_EATEN_PROXY          = 47752,
    NPC_HUNGRY_MINE_CREEPER         = 47662,
    SPELL_DEVOUR_MURLOC             = 88898,
    SPELL_HUNGRY_MINE_CREEPER       = 88762,    // the spell_area aura that summons it

    POINT_MURLOC_CORPSE             = 1
};

// The Torn Fin murlocs of the Western Strand: Muckdweller, Coastrunner, Oracle, Tidehunter
uint32 const TornFinMurlocs[] = { 2374, 2375, 2376, 2377 };
float const CorpseSearchRange = 30.0f;
float const EatRange = 5.0f;

// Whether the spell_area row of Hungry Mine Creeper still gives it to the player where they are (zone 267, the quest open)
bool IsHungryMineCreeperStillGiven(Player* player)
{
    uint32 zone = 0, area = 0;
    player->GetZoneAndAreaId(zone, area);

    SpellAreaMapBounds bounds = sSpellMgr->GetSpellAreaMapBounds(SPELL_HUNGRY_MINE_CREEPER);
    for (SpellAreaMap::const_iterator itr = bounds.first; itr != bounds.second; ++itr)
        if (itr->second.IsFitToRequirements(player, zone, area))
            return true;
    return false;
}

void DismissHungryMineCreepers(Unit* owner, Creature* except = nullptr)
{
    std::list<Creature*> spiders;
    for (ObjectGuid const& guid : *owner->GetSummonList(NPC_HUNGRY_MINE_CREEPER))
        if (Creature* spider = ObjectAccessor::GetCreature(*owner, guid))
            if (spider != except)
                spiders.push_back(spider);

    for (Creature* spider : spiders)
        spider->DespawnOrUnsummon();
}

// 47662 - Hungry Mine Creeper, the player's guardian, summoned by the spell_area aura 88762 (SummonProperties 3072: Spell::
// SummonGuardian, so it follows its player and gets the player's faction) while Coastal Delicacies! is in the log.
// A corpse to eat comes before fighting: it stops attacking, walks over and eats, then follows its player and fights again.
// The state lives outside Reset(): CreatureAI::EnterEvadeMode resets an owned creature on every evade.
struct npc_hillsbrad_hungry_mine_creeper : public ScriptedAI
{
    explicit npc_hillsbrad_hungry_mine_creeper(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        // Guardian::InitStats makes a guardian aggressive: it would run at every murloc on the strand
        me->SetReactState(REACT_DEFENSIVE);

        // One spider: Legion's TempSummon::InitStats evicts the older summon of the slot (SummonProperties 3072, slot 6) only
        // for slots it may unsummon, so an older spider still following its player (88762 cast again after the aura went) stays.
        // The newest one is kept: two would each eat every corpse and credit it.
        DismissHungryMineCreepers(summoner, me);
    }

    // A new spider comes 2 s later (spell_hillsbrad_hungry_mine_creeper: taking the aura away re-casts it while it is given)
    void JustDied(Unit* /*killer*/) override
    {
        if (Player* player = me->GetCharmerOrOwnerPlayerOrPlayerItself())
            player->RemoveAurasDueToSpell(SPELL_HUNGRY_MINE_CREEPER);
    }

    void Reset() override
    {
        me->SetReactState(REACT_DEFENSIVE);
    }

    void AttackStart(Unit* who) override
    {
        if (_state == STATE_IDLE)
            ScriptedAI::AttackStart(who);
    }

    void EnterEvadeMode() override
    {
        if (_state == STATE_IDLE)
            ScriptedAI::EnterEvadeMode();
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_MURLOC_CORPSE && _state == STATE_WALKING)
            _timer = 200;
    }

    void UpdateAI(uint32 diff) override
    {
        // Goes when the quest is turned in or abandoned: spell_area takes the aura away (Player::SetQuestUpdate), which does
        // not unsummon it
        Player* player = me->GetCharmerOrOwnerPlayerOrPlayerItself();
        QuestStatus status = player ? player->GetQuestStatus(QUEST_COASTAL_DELICACIES) : QUEST_STATUS_NONE;
        if (status != QUEST_STATUS_INCOMPLETE && status != QUEST_STATUS_COMPLETE)
        {
            if (player)
                player->RemoveAurasDueToSpell(SPELL_HUNGRY_MINE_CREEPER);
            me->DespawnOrUnsummon();
            return;
        }

        switch (_state)
        {
            case STATE_IDLE:
                if (_timer <= diff)
                {
                    _timer = 1000;
                    if (GoToCorpse())
                        return;
                }
                else
                    _timer -= diff;
                break;
            case STATE_WALKING:
                if (_timer <= diff)
                    Eat();
                else
                    _timer -= diff;
                return;
            case STATE_EATING:
                if (_timer <= diff)
                {
                    _state = STATE_IDLE;
                    _timer = 500;
                    // Back to its player: nothing else resumes the follow after a point movement
                    me->GetMotionMaster()->Clear(false);
                    me->GetMotionMaster()->MoveFollow(player, me->GetFollowDistance(), me->GetFollowAngle());
                }
                else
                    _timer -= diff;
                return;
        }

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    enum State
    {
        STATE_IDLE,
        STATE_WALKING,
        STATE_EATING
    };

    Player* GetEatingOwner() const
    {
        Player* owner = me->GetCharmerOrOwnerPlayerOrPlayerItself();
        return owner && owner->GetQuestStatus(QUEST_COASTAL_DELICACIES) == QUEST_STATUS_INCOMPLETE ? owner : nullptr;
    }

    // Walks to the nearest corpse of a murloc the owner (or the owner's group) tapped that it has not eaten yet
    bool GoToCorpse()
    {
        Player* owner = GetEatingOwner();
        if (!owner)
            return false;

        std::list<Creature*> murlocs;
        for (uint32 entry : TornFinMurlocs)
            me->GetCreatureListWithEntryInGridAppend(murlocs, entry, CorpseSearchRange);

        Creature* corpse = nullptr;
        for (Creature* murloc : murlocs)
        {
            // A respawned murloc keeps its guid: forget that it was eaten
            if (murloc->IsAlive())
            {
                _eaten.erase(murloc->GetGUID());
                continue;
            }

            if (_eaten.count(murloc->GetGUID()) || !murloc->isTappedBy(owner))
                continue;

            if (!corpse || me->GetExactDist2dSq(murloc) < me->GetExactDist2dSq(corpse))
                corpse = murloc;
        }

        if (!corpse)
            return false;

        _corpseGUID = corpse->GetGUID();
        _state = STATE_WALKING;
        _timer = 10000;  // gives up if the corpse cannot be reached

        me->AttackStop();
        float x, y, z;
        corpse->GetContactPoint(me, x, y, z);
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MovePoint(POINT_MURLOC_CORPSE, x, y, z);
        return true;
    }

    void Eat()
    {
        Creature* corpse = ObjectAccessor::GetCreature(*me, _corpseGUID);
        _corpseGUID.Clear();
        _state = STATE_EATING;

        Player* owner = GetEatingOwner();
        if (!owner || !corpse || corpse->IsAlive() || !me->IsWithinDist(corpse, EatRange))
        {
            // Unreachable or gone: don't try that one again
            if (corpse)
                _eaten.insert(corpse->GetGUID());
            _timer = 0;
            return;
        }

        _eaten.insert(corpse->GetGUID());
        me->StopMoving();
        me->SetFacingToObject(corpse);
        me->CastSpell(corpse, SPELL_DEVOUR_MURLOC, true);
        owner->KilledMonsterCredit(NPC_MURLOC_EATEN_PROXY);
        _timer = 2500;
    }

    State _state = STATE_IDLE;
    uint32 _timer = 1000;
    ObjectGuid _corpseGUID;
    std::set<ObjectGuid> _eaten;
};

// 88762 - Hungry Mine Creeper (the spell_area aura and the spider's summon, 30 min)
// spell_area gives it in Hillsbrad while Coastal Delicacies! is in the log, but casts it only on a zone entry, a login, a
// resurrection or a quest status change (Player::UpdateZoneDependentAuras, SetQuestUpdate), not when the aura runs out or the
// spider dies. When the aura goes and the row still gives it, it is cast again 2 s later (a new spider; the spider's death takes
// the aura away for that). When it goes for good (the quest closed, Hillsbrad left, logout, death), the spider goes with it.
class spell_hillsbrad_hungry_mine_creeper : public AuraScript
{
    PrepareAuraScript(spell_hillsbrad_hungry_mine_creeper);

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        Player* player = target->ToPlayer();
        if (player && player->IsInWorld() && player->IsAlive() && !player->GetSession()->PlayerLogout()
            && IsHungryMineCreeperStillGiven(player))
        {
            player->AddDelayedEvent(2000, [player]() -> void
            {
                if (player->HasAura(SPELL_HUNGRY_MINE_CREEPER))
                    return;

                if (player->IsInWorld() && player->IsAlive() && IsHungryMineCreeperStillGiven(player))
                    player->CastSpell(player, SPELL_HUNGRY_MINE_CREEPER, true);

                if (!player->HasAura(SPELL_HUNGRY_MINE_CREEPER))
                    DismissHungryMineCreepers(player);
            });
            return;
        }

        DismissHungryMineCreepers(target);
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_hillsbrad_hungry_mine_creeper::AfterRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

} // namespace

void AddSC_hillsbrad_azurelode()
{
    RegisterCreatureAI(npc_hillsbrad_hungry_mine_creeper);
    RegisterAuraScript(spell_hillsbrad_hungry_mine_creeper);
}
