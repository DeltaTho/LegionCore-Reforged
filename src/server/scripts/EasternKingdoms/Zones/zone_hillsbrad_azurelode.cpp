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

// Hillsbrad Foothills: Azurelode Mine (Coastal Delicacies, Deep Mine Rescue).
//
// Coastal Delicacies! (28146): the Hungry Mine Creeper eats the murlocs its player killed.
// Sourced: the quest text ("Whatever you kill, it'll eat!"), Wowhead comments from 4.0.3 (the spider eats the corpses of the
// murlocs you killed, not other players' kills, and does not need the killing blow), the spell 88898 Devour Murloc (an instant
// dummy with its own visual; the same in 7.3.5) and the credit NPC 47752 Murloc Eaten Proxy.
// Ours (as on MoP, where the user played it): the 30 yd search, the pause while it eats and the give-up time when a corpse
// cannot be reached. Legion-only and ours: one spider at a time and a new one 2 s after the old one died or expired.
//
// Deep Mine Rescue (28156): Dumass follows the player out of the mine to Captain Keyton.
// Sourced: the story (warcraft.wiki.gg, 4.0.3: the player cuts Dumass free by accepting, he follows the player out, attacks every
// webbed human he comes near, which frees it, and the player kills the freed ones; at Captain Keyton he and Keyton talk and the
// quest completes), every line (BroadcastText 48057-48075), the webbed humans (Hillsbrad Miner 2269, Sentry 2270 and Foreman
// 2503 carry the Paralytic Poisons 87969/87972/87973 in their template addon in Legion, a stun that breaks on damage).
// Ours (as on MoP): no source scripts this quest. Dumass is a summon so that the webbed quest giver stays for other players; the
// 8 yd at which he goes for a webbed human, which lines he says when (48059 "I'M LEAVING! BYE!" is not placed by any source; it
// is his line when the escort fails), the chatter timer, the 12 yd arrival range at Keyton, the scene timings, the 60 yd leash and
// failing the quest when he dies, the player dies or the player leaves him behind.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "Player.h"
#include "PetDefines.h"
#include "GossipDef.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "SpellScript.h"
#include "SpellMgr.h"
#include "WorldSession.h"
#include "Group.h"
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

/*######
## Deep Mine Rescue (28156)
######*/

enum DeepMineRescue
{
    QUEST_DEEP_MINE_RESCUE          = 28156,
    NPC_DUMASS                      = 47681,
    NPC_CAPTAIN_KEYTON              = 47554,
    NPC_HILLSBRAD_MINER             = 2269,
    NPC_HILLSBRAD_SENTRY            = 2270,
    NPC_HILLSBRAD_FOREMAN           = 2503,
    SPELL_PARALYTIC_POISON          = 87969,    // the web on the quest giver (creature_addon of his spawn)

    // Dumass (creature_text 47681)
    TALK_DUMASS_THANKS              = 0,        // 48057, on accept
    TALK_DUMASS_ESCORT_EMOTE        = 1,        // 48058, boss whisper to the player
    TALK_DUMASS_CHATTER             = 2,        // 48064, 48066, 48069, 48071-48075 while following
    TALK_DUMASS_WEBBED_HUMAN        = 3,        // 48063, 48065, 48067, 48070 when he goes for a webbed human
    TALK_DUMASS_BACK                = 4,        // 48060, at Keyton
    TALK_DUMASS_TARREN_MILL         = 5,        // 48062, leaving Keyton
    TALK_DUMASS_LEAVING             = 6,        // 48059, the escort failed

    // Captain Keyton (creature_text 47554)
    TALK_KEYTON_SCURRY_ALONG        = 0,        // 48061

    EVENT_DUMASS_CHECK              = 1,
    EVENT_DUMASS_CHATTER,
    EVENT_DUMASS_KEYTON,
    EVENT_DUMASS_TARREN_MILL,
    EVENT_DUMASS_LEAVE,
    EVENT_DUMASS_DESPAWN,

    POINT_DUMASS_LEAVE              = 1,

    DATA_ESCORT_OVER                = 1         // GetData: 1 once the escort has arrived, failed or left
};

uint32 const ParalyticPoisons[] = { 87969, 87972, 87973 };
uint32 const WebbedHumans[] = { NPC_HILLSBRAD_MINER, NPC_HILLSBRAD_SENTRY, NPC_HILLSBRAD_FOREMAN };
float const WebbedHumanRange = 8.0f;
float const KeytonArrivalRange = 12.0f;
float const DumassLeashRange = 60.0f;

// Whether the player already has a Dumass escorting them (one whose escort is over, about to despawn, does not count)
bool HasOwnDumass(Player* player)
{
    std::list<Creature*> creatures;
    player->GetCreatureListWithEntryInGrid(creatures, NPC_DUMASS, 250.0f);
    for (Creature* creature : creatures)
        if (creature->IsAlive() && creature->isSummon() && creature->ToTempSummon()->GetSummonerGUID() == player->GetGUID()
            && creature->IsAIEnabled && !creature->AI()->GetData(DATA_ESCORT_OVER))
            return true;
    return false;
}

// Fails the quest for the escorting player and for the group members near this Dumass who have it open (shared to them)
// without a Dumass of their own: one failed escort must not end the others'
void FailDeepMineRescue(Player* player, Creature* dumass)
{
    if (player->GetQuestStatus(QUEST_DEEP_MINE_RESCUE) == QUEST_STATUS_INCOMPLETE)
        player->FailQuest(QUEST_DEEP_MINE_RESCUE);

    if (Group* group = player->GetGroup())
        for (GroupReference* ref = group->GetFirstMember(); ref != nullptr; ref = ref->next())
            if (Player* member = ref->getSource())
                if (member != player && member->IsInMap(dumass) && member->IsAtGroupRewardDistance(dumass)
                    && member->GetQuestStatus(QUEST_DEEP_MINE_RESCUE) == QUEST_STATUS_INCOMPLETE && !HasOwnDumass(member))
                    member->FailQuest(QUEST_DEEP_MINE_RESCUE);
}

// The webbed Dumass, deep in the mine (the quest giver): accepting cuts him free, which summons a Dumass of the same entry next
// to him who follows the player (npc_hillsbrad_dumass_escort), while this one stays webbed so that other players can still take
// the quest. A public summon, not a personal one: the freed humans must be able to fight him back.
void SummonDumassEscort(Player* player, Creature* webbed)
{
    if (HasOwnDumass(player))
        return;

    Position pos = webbed->GetNearPosition(2.0f, webbed->GetRelativeAngle(player));
    pos.SetOrientation(webbed->GetAngle(player));
    player->SummonCreature(NPC_DUMASS, pos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000);
}

struct npc_hillsbrad_dumass_webbed : public ScriptedAI
{
    explicit npc_hillsbrad_dumass_webbed(Creature* creature) : ScriptedAI(creature) { }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void UpdateAI(uint32 /*diff*/) override { }
};

// 47681 - Dumass, summoned by his player on accepting Deep Mine Rescue
// Follows the player and goes for every webbed human that comes within 8 yd; the first hit breaks the human's Paralytic Poison
// and it fights back. Within 12 yd of Captain Keyton the quest completes for the player (and the group), then the two talk and he
// leaves for "the Barrens". He fails the quest when he dies, the player dies or the player is 60 yd away; he leaves quietly when
// the player is gone (logout) or the quest is no longer open (abandoned, or completed by a group member's Dumass).
struct npc_hillsbrad_dumass_escort : public ScriptedAI
{
    explicit npc_hillsbrad_dumass_escort(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
        {
            me->DespawnOrUnsummon();
            return;
        }

        _playerGUID = player->GetGUID();

        // The quest giver's web, stun and quest giver flags are not his (the web is on the spawn's addon only; this is in case)
        me->RemoveAurasDueToSpell(SPELL_PARALYTIC_POISON);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_STUNNED);
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS + 1, 0);
        me->SetReactState(REACT_DEFENSIVE);

        Talk(TALK_DUMASS_THANKS, player->GetGUID());
        Talk(TALK_DUMASS_ESCORT_EMOTE, player->GetGUID());
        Follow(player);

        _events.ScheduleEvent(EVENT_DUMASS_CHECK, 1s);
        _events.ScheduleEvent(EVENT_DUMASS_CHATTER, 15s, 25s);
    }

    void EnterEvadeMode() override
    {
        if (!_EnterEvadeMode())
            return;

        Reset();
        if (_done)
            return;

        // Back to his player, never to the spot he was summoned on
        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
            Follow(player);
    }

    void Reset() override
    {
        me->SetReactState(REACT_DEFENSIVE);
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        if (_done)
            return;

        _done = true;
        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
            FailDeepMineRescue(player, me);
    }

    uint32 GetData(uint32 type) const override
    {
        return type == DATA_ESCORT_OVER && _done ? 1 : 0;
    }

    // He never takes a human below half its health: the kill, its credit and its loot must be the player's
    void DamageDealt(Unit* victim, uint32& damage, DamageEffectType /*damageType*/) override
    {
        if (!IsWebbedHumanEntry(victim->GetEntry()))
            return;

        uint64 floor = victim->GetMaxHealth() / 2 + 1;
        uint64 health = victim->GetHealth();
        damage = health > floor ? uint32(std::min<uint64>(damage, health - floor)) : 0;
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        if (type == POINT_MOTION_TYPE && pointId == POINT_DUMASS_LEAVE)
            me->DespawnOrUnsummon();
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_DUMASS_CHECK:
                    Check();
                    break;
                case EVENT_DUMASS_CHATTER:
                    if (!me->isInCombat())
                        Talk(TALK_DUMASS_CHATTER, _playerGUID);
                    _events.ScheduleEvent(EVENT_DUMASS_CHATTER, 20s, 35s);
                    break;
                case EVENT_DUMASS_KEYTON:
                    if (Creature* keyton = ObjectAccessor::GetCreature(*me, _keytonGUID))
                        if (keyton->IsAIEnabled)
                            keyton->AI()->Talk(TALK_KEYTON_SCURRY_ALONG, _playerGUID);
                    _events.ScheduleEvent(EVENT_DUMASS_TARREN_MILL, 10s);
                    break;
                case EVENT_DUMASS_TARREN_MILL:
                    Talk(TALK_DUMASS_TARREN_MILL, _playerGUID);
                    _events.ScheduleEvent(EVENT_DUMASS_LEAVE, 4s);
                    break;
                case EVENT_DUMASS_LEAVE:
                {
                    // Runs off, away from Keyton, and is gone
                    Position pos = me->GetPosition();
                    if (Creature* keyton = ObjectAccessor::GetCreature(*me, _keytonGUID))
                        me->MovePositionToFirstCollision(pos, 20.0f, me->GetRelativeAngle(keyton) + float(M_PI));
                    me->SetWalk(false);
                    me->GetMotionMaster()->MovePoint(POINT_DUMASS_LEAVE, pos);
                    _events.ScheduleEvent(EVENT_DUMASS_DESPAWN, 8s);
                    break;
                }
                case EVENT_DUMASS_DESPAWN:
                    me->DespawnOrUnsummon();
                    return;
                default:
                    break;
            }
        }

        if (_done)
            return;

        if (UpdateVictim())
            DoMeleeAttackIfReady();
    }

private:
    static bool IsWebbedHumanEntry(uint32 entry)
    {
        for (uint32 human : WebbedHumans)
            if (entry == human)
                return true;
        return false;
    }

    void Follow(Player* player)
    {
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MoveFollow(player, PET_FOLLOW_DIST, float(PET_FOLLOW_ANGLE));
    }

    void Check()
    {
        if (_done)
            return;

        _events.ScheduleEvent(EVENT_DUMASS_CHECK, 1s);

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInMap(me) || player->GetQuestStatus(QUEST_DEEP_MINE_RESCUE) != QUEST_STATUS_INCOMPLETE)
        {
            _done = true;
            me->DespawnOrUnsummon();
            return;
        }

        if (!player->IsAlive() || !me->IsWithinDistInMap(player, DumassLeashRange))
        {
            _done = true;
            _events.Reset();
            me->CombatStop(true);
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveIdle();
            Talk(TALK_DUMASS_LEAVING, _playerGUID);
            FailDeepMineRescue(player, me);
            me->DespawnOrUnsummon(3000);
            return;
        }

        if (me->isInCombat())
            return;

        // An evade out here must not walk him back into the mine, and a chase must not leash to the summon spot
        me->SetHomePosition(me->GetPosition());

        if (Creature* keyton = me->FindNearestCreature(NPC_CAPTAIN_KEYTON, KeytonArrivalRange))
        {
            Arrive(player, keyton);
            return;
        }

        if (Creature* human = FindWebbedHuman())
        {
            Talk(TALK_DUMASS_WEBBED_HUMAN, _playerGUID);
            AttackStart(human);
            return;
        }

        if (me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE)
            Follow(player);
    }

    Creature* FindWebbedHuman() const
    {
        std::list<Creature*> humans;
        for (uint32 entry : WebbedHumans)
            me->GetCreatureListWithEntryInGridAppend(humans, entry, WebbedHumanRange);

        Creature* nearest = nullptr;
        for (Creature* human : humans)
        {
            if (!human->IsAlive() || human->isInCombat() || !me->IsWithinLOSInMap(human))
                continue;

            bool webbed = false;
            for (uint32 spellId : ParalyticPoisons)
                if (human->HasAura(spellId))
                    webbed = true;

            if (webbed && (!nearest || me->GetExactDist2dSq(human) < me->GetExactDist2dSq(nearest)))
                nearest = human;
        }
        return nearest;
    }

    void Arrive(Player* player, Creature* keyton)
    {
        _done = true;
        _keytonGUID = keyton->GetGUID();
        _events.Reset();

        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MoveIdle();
        me->StopMoving();
        me->SetFacingToObject(keyton);

        // Completed on arrival, so that a player who walks on during the talk keeps the credit
        player->GroupEventHappens(QUEST_DEEP_MINE_RESCUE, me);

        Talk(TALK_DUMASS_BACK, _playerGUID);
        _events.ScheduleEvent(EVENT_DUMASS_KEYTON, 4s);
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _keytonGUID;
    bool _done = false;     // arrived at Keyton, failed or left: the escort logic is over
};

// 47681 - Dumass: the webbed spawn is the quest giver, a summoned one is the escort
class npc_hillsbrad_dumass : public CreatureScript
{
public:
    npc_hillsbrad_dumass() : CreatureScript("npc_hillsbrad_dumass") { }

    bool OnQuestAccept(Player* player, Creature* creature, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_DEEP_MINE_RESCUE && !creature->isSummon())
            SummonDumassEscort(player, creature);
        return false;
    }

    // A player whose escort was lost while the quest stayed open (logout, server restart) gets a new one by talking to him again
    bool OnGossipHello(Player* player, Creature* creature) override
    {
        if (creature->isSummon() || player->GetQuestStatus(QUEST_DEEP_MINE_RESCUE) != QUEST_STATUS_INCOMPLETE || HasOwnDumass(player))
            return false;

        player->PlayerTalkClass->SendCloseGossip();
        SummonDumassEscort(player, creature);
        return true;
    }

    CreatureAI* GetAI(Creature* creature) const override
    {
        if (creature->isSummon())
            return new npc_hillsbrad_dumass_escort(creature);
        return new npc_hillsbrad_dumass_webbed(creature);
    }
};

/*######
## Glorious Harvest (28114), Past Their Prime (28115)
######*/

enum InfestedBear
{
    SPELL_SUNDERING_SWIPE           = 84867,

    EVENT_SUNDERING_SWIPE           = 1
};

// The facing of the Creeper Egg 47203 in each seat of vehicle 1251, relative to the bear. Every seat but the middle one pitches
// its egg by 22-50 degrees (VehicleSeat 8930-8940, 7.3.5 DB2, the same on MoP), and the client tilts the top of the egg toward
// the egg's facing: boarded facing 0 (the core's default), all seven leaned toward the bear's head (the user's test before
// 6f3a64ab); with the retail sniff's facings as they are (front eggs pi, back eggs 0, the right egg pi/2, the left egg 3pi/2:
// each egg facing the middle one) they lean into the middle, and the user found them still wrong (6f3a64ab; the headless
// capture showed those facings reach the client as each egg's transport offset orientation). So each egg faces away from the
// middle: the retail sniff's per-seat pattern (TDB 1210.26091, the same on all 35 bears) turned by pi, which fans the eggs out
// from the upright middle one. They cannot all stand straight up: the pitch is the client's own seat data.
float const CreeperEggSeatFacing[] =
{
    0.0f,                       // seat 0, VehicleSeat 8929 (the middle, no pitch)
    0.0f,                       // seat 1, 8930 (front left)
    0.0f,                       // seat 2, 8937 (front right)
    6.109f,                     // seat 3, 8932 (front; the sniff's 2.967 + pi)
    float(M_PI),                // seat 4, 8938 (back left)
    float(M_PI),                // seat 5, 8939 (back right)
    float(M_PI) * 1.5f,         // seat 6, 8935 (right)
    float(M_PI) / 2.0f          // seat 7, 8940 (left)
};

// 47204 - Infested Bear, carries eight Creeper Eggs 47203 (vehicle_template_accessory) for Glorious Harvest; Past Their Prime
// kills it.
// A creature with a vehicle and neither AIName nor ScriptName gets VehicleAI, which never fights back: hence this script. It
// fights like any beast and casts Sundering Swipe on its victim (the retail sniff's SmartAI: first at 7-8 s, then every 20-22 s).
// It also gives each egg its seat's facing through the vehicle AI hook (core 041e9e5b); every other vehicle boards facing 0,
// which leaned all eight eggs toward the bear's head. The egg's world orientation follows at once: the boarding spline sets it
// only when it is updated, and eggs that board before anyone is near were sent with world orientation 0 (headless capture).
struct npc_hillsbrad_infested_bear : public ScriptedAI
{
    explicit npc_hillsbrad_infested_bear(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.Reset();
    }

    void EnterCombat(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_SUNDERING_SWIPE, 7s, 8s);
    }

    void GetPassengerEnterPosition(Unit* /*passenger*/, int8 seatId, Position& pos) override
    {
        if (seatId >= 0 && seatId < int8(std::size(CreeperEggSeatFacing)))
            pos.SetOrientation(CreeperEggSeatFacing[seatId]);
    }

    void PassengerBoarded(Unit* passenger, int8 seatId, bool apply) override
    {
        if (apply && seatId >= 0 && seatId < int8(std::size(CreeperEggSeatFacing)))
            passenger->SetOrientation(me->ToAbsoluteAngle(CreeperEggSeatFacing[seatId]));
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_SUNDERING_SWIPE:
                    DoCastVictim(SPELL_SUNDERING_SWIPE);
                    _events.ScheduleEvent(EVENT_SUNDERING_SWIPE, 20s, 22s);
                    break;
                default:
                    break;
            }
        }

        DoMeleeAttackIfReady();
    }

private:
    EventMap _events;
};

} // namespace

void AddSC_hillsbrad_azurelode()
{
    RegisterCreatureAI(npc_hillsbrad_infested_bear);
    RegisterCreatureAI(npc_hillsbrad_hungry_mine_creeper);
    RegisterAuraScript(spell_hillsbrad_hungry_mine_creeper);
    new npc_hillsbrad_dumass();
}
