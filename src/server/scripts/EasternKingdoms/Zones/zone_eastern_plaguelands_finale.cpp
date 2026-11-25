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

// Eastern Plaguelands: the Plaguewood and the finale (Scourged Mass, The Corpsebeasts, Gidwin's Fate Revealed).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "Group.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include <mutex>

/*######
## Scourged Mass (27528)
######*/

enum ScourgedMass
{
    NPC_OVERSTUFFED_GOLEM                       = 45851,
    SPELL_BURN_CORPSE                           = 85555
};

// Burn Corpse's reach (SpellRange 141: 7 yd)
float const BurnCorpseRange = 7.0f;
// The burnt corpse is gone this long after the fire (ours, as MoP)
uint32 const BurntCorpseDespawnMs = 5 * IN_MILLISECONDS;

// 85555 - Burn Corpse (Kevin Frost's Crusader's Torch 61369)
// "Kill Overstuffed Golems, then use the torch on their corpses." Effect 0 puts the fire on the nearest Overstuffed Golem within
// 7 yd that is dead and not burning yet (conditions 13/1/85555), effect 1 is the credit (KILL_CREDIT2 45911 on the caster, which
// Legion gives to the caster's group: Spell::EffectKillCredit -> RewardPlayerAndGroupAtEvent). Legion fails the whole cast when
// effect 0 finds no such corpse at the end of the cast (Spell::SelectImplicitNearbyTargets: BAD_IMPLICIT_TARGETS, finish), so the
// credit never comes without a corpse; the torch is refused beforehand with no corpse in reach, so the cast time is not spent for
// nothing. Once per corpse: a burning corpse is not a target (the burn aura is death-persistent), and it is gone 5 s later.
class spell_epl_burn_corpse : public SpellScript
{
    PrepareSpellScript(spell_epl_burn_corpse);

    SpellCastResult CheckCorpse()
    {
        Unit* caster = GetCaster();
        std::list<Creature*> golems;
        caster->GetCreatureListWithEntryInGrid(golems, NPC_OVERSTUFFED_GOLEM, BurnCorpseRange + 10.0f);
        for (Creature* golem : golems)
            if (!golem->IsAlive() && !golem->HasAura(SPELL_BURN_CORPSE) && caster->IsWithinDistInMap(golem, BurnCorpseRange))
                return SPELL_CAST_OK;
        return SPELL_FAILED_NO_VALID_TARGETS;
    }

    // MoP did this with a SmartAI row on the golem; Legion's golem keeps its generic AI (its Mighty Blow), which SmartAI would silence
    void DespawnBurntCorpse(SpellEffIndex /*effIndex*/)
    {
        if (Creature* golem = GetHitCreature())
            if (golem->GetEntry() == NPC_OVERSTUFFED_GOLEM && !golem->IsAlive())
                golem->DespawnOrUnsummon(BurntCorpseDespawnMs);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_epl_burn_corpse::CheckCorpse);
        OnEffectHitTarget += SpellEffectFn(spell_epl_burn_corpse::DespawnBurntCorpse, EFFECT_0, SPELL_EFFECT_APPLY_AURA);
    }
};

/*######
## The Corpsebeasts (27530)
######*/

enum TheCorpsebeasts
{
    NPC_ARGENT_LIGHTWELL                        = 45921,

    SPELL_LIGHT_BARRAGE                         = 85593,    // each lightwell's glow (85591) casts it every second on the hulks within 15 yd
    SPELL_HOLY_OVERLOAD                         = 85594,    // credits the players within 30 yd, ends the lightwells within 15 yd

    LIGHTWELLS_TO_OVERLOAD                      = 3
};

// A lightwell's barrage counts as long as its last hit is this recent: each lightwell hits once a second (85591's period), and the
// barrage's own aura lasts 1.5 s
uint32 const LightBarrageWindowMs = 1500;
// "Must be 10 yards apart" (the quest objectives)
float const LightwellSpacing = 10.0f;

// 45886 Giant, 45893 Dog, 45895 Blob - Into the Corpsebeast (the lifeless hulks, stunned and feigning death by their addon auras)
// "Place three or more Argent Lightwells around the corpsebeast ... to destroy it." A lightwell close enough sparks into the hulk
// (its Light Barrage); the hulk counts the distinct lightwells whose barrage hit it within the last 1.5 s, and at three it
// overloads (Holy Overload: the credit to the players near it and the end of the lightwells, by its conditions) and is gone 2 s
// later, to respawn as any spawn. One or two lightwells only spark. Reset (spawn, respawn) forgets the hits.
struct npc_epl_corpsebeast : public ScriptedAI
{
    explicit npc_epl_corpsebeast(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _barrages.clear();
        _overloaded = false;
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    void UpdateAI(uint32 /*diff*/) override { }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (_overloaded || !caster || spell->Id != SPELL_LIGHT_BARRAGE)
            return;

        uint32 const now = getMSTime();
        _barrages[caster->GetGUID()] = now;
        for (auto itr = _barrages.begin(); itr != _barrages.end();)
        {
            if (getMSTimeDiff(itr->second, now) > LightBarrageWindowMs)
                itr = _barrages.erase(itr);
            else
                ++itr;
        }

        if (_barrages.size() < LIGHTWELLS_TO_OVERLOAD)
            return;

        _overloaded = true;
        _barrages.clear();
        me->CastSpell(me, SPELL_HOLY_OVERLOAD, true);
        me->DespawnOrUnsummon(2 * IN_MILLISECONDS);
    }

private:
    std::map<ObjectGuid, uint32> _barrages;
    bool _overloaded = false;
};

// 85590 - Summon Argent Lightwell (Argent Lightwell Charm 61375)
// "Must be 10 yards apart": refused within 10 yd of any living lightwell, anyone's, with the game's own message ("You are within
// 10 yards of another Argent Lightwell."). Measured flat from where the new lightwell will stand: the summon's
// TARGET_DEST_CASTER_FRONT has no radius, so Spell::SelectImplicitCasterDestTargets puts it the caster's object size in front of
// the caster (GetFirstCollisionPosition), the same point taken here. Not by a condition: CONDITION_NEAR_CREATURE measures with both
// combat reaches (the lightwell's 15 made Legion's 6 yd condition about 22 yd).
class spell_epl_summon_argent_lightwell : public SpellScript
{
    PrepareSpellScript(spell_epl_summon_argent_lightwell);

    SpellCastResult CheckSpacing()
    {
        Unit* caster = GetCaster();
        Position const spot = caster->GetFirstCollisionPosition(caster->GetObjectSize(), 0.0f);
        std::list<Creature*> lightwells;
        caster->GetCreatureListWithEntryInGrid(lightwells, NPC_ARGENT_LIGHTWELL, LightwellSpacing + 10.0f);
        for (Creature* lightwell : lightwells)
        {
            if (lightwell->IsAlive() && lightwell->GetExactDist2d(&spot) < LightwellSpacing)
            {
                SetCustomCastResultMessage(SPELL_CUSTOM_ERROR_TOO_CLOSE_ARGENT_LIGHTWELL);
                return SPELL_FAILED_CUSTOM_ERROR;
            }
        }
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_epl_summon_argent_lightwell::CheckSpacing);
    }
};

/*######
## Gidwin's Fate Revealed (27526)
######*/

enum GidwinsFateRevealed
{
    QUEST_GIDWINS_FATE_REVEALED                 = 27526,

    // Who joined the caravan (the criteria of Full Caravan, achievement 5442), and Beezil's flag quest, which his caravan gossip
    // rewards when he joins (scope A's staging uses the same marker)
    // Pamela Redpath: The Battle of Darrowshire alone, as MoP's tested rule. A 2011-10-01 [+5] reply adds Hidden Treasures
    // 27391, but Full Caravan names Pamela by 27390 alone (Achievement_Criteria 15628), and the caravan's Pamela's Doll buff
    // (27558, scope A) is gated on 27390 too: one marker for her everywhere (MoP decision R8)
    QUEST_BATTLE_OF_DARROWSHIRE                 = 27390,
    QUEST_HONOR_AND_STRENGTH                    = 27449,    // Vex'tul joins
    QUEST_INTO_THE_FLAMES                       = 27482,    // Vex'tul dies in the fire; he comes back as a ghost
    QUEST_AN_OPPORTUNE_ALLIANCE                 = 27457,    // Rimblat Earthshatter
    QUEST_BEEZILS_FLAG                          = 27563,    // Beezil Linkspanner

    NPC_GFR_GIDWIN                              = 45955,
    NPC_GFR_ANASTARI                            = 45956,
    NPC_GFR_TARENAR                             = 45957,
    NPC_GFR_ARGUS                               = 45958,
    NPC_GFR_FIONA                               = 45959,
    NPC_GFR_RIMBLAT                             = 45960,
    NPC_GFR_PAMELA                              = 45961,
    NPC_GFR_VEXTUL_DEAD                         = 45962,
    NPC_GFR_VEXTUL_LIVE                         = 45963,
    NPC_GFR_GEORGE                              = 45964,
    NPC_GFR_CAMERA                              = 45965,
    NPC_GFR_DOPPELGANGER                        = 45978,
    NPC_GFR_BEEZIL                              = 46043,
    NPC_GFR_CREDIT                              = 45940,    // GFR Credit: "Find Gidwin Goldbraids"

    // All of them summon at their spell_target_position spot. 85663 (the camera) is SummonProperties 3035 (a vehicle, the
    // caster's minion: Legion seats the caster with the hard-coded ride); the rest are 2993 (wild, flag 0x10: personal,
    // Map::SummonCreature puts the summoner in the actor's personal visibility list)
    SPELL_GFR_SUMMON_GIDWIN                     = 85649,
    SPELL_GFR_SUMMON_ANASTARI                   = 85650,
    SPELL_GFR_SUMMON_TARENAR                    = 85651,
    SPELL_GFR_SUMMON_FIONA                      = 85652,
    SPELL_GFR_SUMMON_RIMBLAT                    = 85653,
    SPELL_GFR_SUMMON_ARGUS                      = 85655,
    SPELL_GFR_SUMMON_VEXTUL_LIVE                = 85656,
    SPELL_GFR_SUMMON_GEORGE                     = 85657,
    SPELL_GFR_SUMMON_VEXTUL_DEAD                = 85658,
    SPELL_GFR_SUMMON_PAMELA                     = 85659,
    SPELL_GFR_SUMMON_CAMERA                     = 85663,
    SPELL_GFR_SUMMON_DOPPELGANGER               = 85680,
    SPELL_GFR_MIRROR_IMAGE                      = 85682,
    SPELL_GFR_SUMMON_BEEZIL                     = 85833,

    // GFR Event Camera 45965 (Vehicle 1156): one seat, 8645 (hides its passenger; no CAN_ENTER_OR_EXIT, so the client offers no
    // way off; usable by override, FlagsB 0x02000000), CameraMode 70 "Eastern Plaguelands 4.x - GFR Event Camera": on the 5.4.8
    // client the eye is at the camera and locked on the world point (3004.8, -3438.89, 152.0), looking from the slaughterhouse's
    // entry into the chamber (table, Baroness, George and the ghosts in the picture). Not re-read for 7.3.5 (the CameraMode DB2
    // is not cached): the test sheet. No channel aims it.
    GFR_CAMERA_SEAT                             = 0,

    // Gidwin Goldbraids 45955
    TALK_GFR_GIDWIN_WITCH                       = 0,    // You'll never get away with this, you ugly, stinkin' witch!
    // Baroness Anastari 45956
    TALK_GFR_ANASTARI_NOBODY                    = 0,    // Oh really?  What exactly will you do, dwarf?  There's nobody to save you here.
    TALK_GFR_ANASTARI_TWO_OF_YOU                = 1,    // Just the two of you?  You'll never stand a chance.
    // Tarenar Sunstrike 45957
    TALK_GFR_TARENAR_WRONG                      = 0,    // You're wrong, banshee.  We've come to take Gidwin back.
    TALK_GFR_TARENAR_CHARGE                     = 1,    // Charge! (yell)
    // Argus Highbeacon 45958
    TALK_GFR_ARGUS_DIFFER                       = 0,    // I beg to differ.

    EVENT_GFR_WAIT_FOR_RIDER                    = 1,
    EVENT_GFR_GIDWIN_TAUNTS,
    EVENT_GFR_ANASTARI_SCOFFS,
    EVENT_GFR_TARENAR_ENTERS,
    EVENT_GFR_TARENAR_ANSWERS,
    EVENT_GFR_ANASTARI_LAUGHS,
    EVENT_GFR_PARTY_ENTERS,
    EVENT_GFR_ARGUS_DIFFERS,
    EVENT_GFR_CHARGE,
    EVENT_GFR_ANASTARI_FALLS,
    EVENT_GFR_END,

    DATA_GFR_WATCHER                            = 1,    // Gidwin: a group member who came through the door during the scene
    DATA_GFR_FOE                                = 2,    // an actor: whom it fights at the charge

    ACTION_GFR_FIGHT                            = 1,
    ACTION_GFR_STAND_DOWN                       = 2,

    POINT_GFR_STOP                              = 1
};

uint32 const GfrActorEntries[] =
{
    NPC_GFR_GIDWIN, NPC_GFR_ANASTARI, NPC_GFR_TARENAR, NPC_GFR_ARGUS, NPC_GFR_FIONA, NPC_GFR_RIMBLAT, NPC_GFR_PAMELA,
    NPC_GFR_VEXTUL_DEAD, NPC_GFR_VEXTUL_LIVE, NPC_GFR_GEORGE, NPC_GFR_DOPPELGANGER, NPC_GFR_BEEZIL
};

// Where Anastari stands (85650's spot, on the chamber floor) and Gidwin's table (85649)
Position const GfrAnastariSpot = { 3006.69f, -3429.41f, 149.709f };
Position const GfrTableSpot = { 3008.63f, -3434.42f, 151.157f };
// The middle of the slaughterhouse's chamber, between the camera and the Baroness
Position const GfrChamberMiddle = { 3005.0f, -3436.0f, 151.0f };
// The camera's spot (85663), where a seated player is saved
Position const GfrSeatSpot = { 3003.78f, -3443.88f, 152.644f };

// Where those who walk in stop, on the chamber floor before the Baroness (ours, as MoP: no source places them). Tarenar and the
// double ("runs up to her") stop 4-5 yd short of her, the party behind and beside them
struct GfrStop
{
    uint32 entry;
    Position pos;
};

GfrStop const GfrStops[] =
{
    { NPC_GFR_TARENAR,      { 3004.3f, -3433.8f, 149.81f } },
    { NPC_GFR_DOPPELGANGER, { 3002.6f, -3433.4f, 149.81f } },
    { NPC_GFR_FIONA,        { 3001.6f, -3430.6f, 149.81f } },
    { NPC_GFR_RIMBLAT,      { 2999.8f, -3431.5f, 149.81f } },
    { NPC_GFR_ARGUS,        { 3005.9f, -3436.3f, 149.81f } },
    { NPC_GFR_VEXTUL_LIVE,  { 3008.6f, -3431.0f, 149.81f } },
    { NPC_GFR_BEEZIL,       { 3001.5f, -3435.0f, 149.81f } }
};

// Who fights the Baroness: the TDB factions (2244 against her 2245, hostile both ways). Beezil (474), George and the ghosts (35)
// fight nobody
static bool IsGfrFighter(uint32 entry)
{
    switch (entry)
    {
        case NPC_GFR_TARENAR:
        case NPC_GFR_ARGUS:
        case NPC_GFR_FIONA:
        case NPC_GFR_RIMBLAT:
        case NPC_GFR_VEXTUL_LIVE:
        case NPC_GFR_DOPPELGANGER:
            return true;
        default:
            return false;
    }
}

// The player's own living summon of an entry nearby: the scene's actors are personal summons, and a grid search also finds
// those of other players' scenes at the same spots (grid searchers ignore personal visibility)
static Creature* FindGfrActorOf(Player* player, uint32 entry, float range = 100.0f)
{
    std::list<Creature*> creatures;
    player->GetCreatureListWithEntryInGrid(creatures, entry, range);
    for (Creature* creature : creatures)
        if (creature->IsAlive() && creature->isSummon() && creature->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            return creature;
    return nullptr;
}

// Removes every actor of the player's scenes, alive or not (a run cut short, a dead Baroness), and the camera if asked
static void DespawnGfrActorsOf(Player* player, bool includingCamera)
{
    std::list<Creature*> creatures;
    for (uint32 entry : GfrActorEntries)
        player->GetCreatureListWithEntryInGridAppend(creatures, entry, 150.0f);
    if (includingCamera)
        player->GetCreatureListWithEntryInGridAppend(creatures, NPC_GFR_CAMERA, 150.0f);

    for (Creature* creature : creatures)
        if (creature->isSummon() && creature->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
            creature->DespawnOrUnsummon();
}

// The scene is shown to the player's group (one scene per group: the others watch it). The summon spells make the actors
// personal to the player; WorldObject::CanSeeOrDetect also shows a personal object to a player whose group's GUID is in its
// list (Object.cpp, MustBeVisibleOnlyForSomePlayers), so the group's GUID is added. The camera stays the player's own
static void ShareGfrActorWithGroup(Player* player, Creature* actor)
{
    if (!actor)
        return;

    if (Group* group = player->GetGroup())
    {
        actor->AddPlayerInPersonnalVisibilityList(group->GetGUID());
        actor->UpdateObjectVisibility();
    }
}

// Players whose scene ended while they were not on its map (a logout, a far teleport): credited when they are next in a map
// (player_epl_gfr_credit). In the worldserver's memory only; a server stop between the two is covered by the login's seat check.
// An entry goes when the player is credited or abandons the quest, so a stale one (a quick relog: Gidwin can remember the player
// again after the login took it) never credits a later run of the quest without its scene
static std::mutex GfrPendingLock;
static GuidSet GfrPendingCredits;

static void RememberGfrCredit(ObjectGuid const& guid)
{
    std::lock_guard<std::mutex> guard(GfrPendingLock);
    GfrPendingCredits.insert(guid);
}

static bool TakeGfrCredit(ObjectGuid const& guid)
{
    std::lock_guard<std::mutex> guard(GfrPendingLock);
    return GfrPendingCredits.erase(guid) != 0;
}

// "Find Gidwin Goldbraids": a scene that froze "ended after about 15 seconds of waiting, and the quest still completed"
// (2010-11-29 [+45]). Given once (only while the quest is in progress), also to a dead player
static void CreditGfr(Player* player)
{
    if (player->IsInWorld() && player->GetQuestStatus(QUEST_GIDWINS_FATE_REVEALED) == QUEST_STATUS_INCOMPLETE)
    {
        player->KilledMonsterCredit(NPC_GFR_CREDIT);
        TakeGfrCredit(player->GetGUID());
    }
}

// The director of a scene running for this group member near the player, or nullptr
static Creature* FindGroupGfrScene(Player* player)
{
    Group* group = player->GetGroup();
    if (!group)
        return nullptr;

    for (GroupReference* ref = group->GetFirstMember(); ref; ref = ref->next())
    {
        Player* member = ref->getSource();
        if (member && member != player && member->IsInMap(player) && member->IsWithinDistInMap(player, 150.0f))
            if (Creature* director = FindGfrActorOf(member, NPC_GFR_GIDWIN, 150.0f))
                return director;
    }
    return nullptr;
}

// 6300 - the slaughterhouse door (AreaTrigger DB2: 2999.26, -3465.67, 158.4, a box of 7 x 5.3 x 10 yd, no phase)
// "As soon as you enter the doorway you are thrown into a cutscene" - only with Gidwin's Fate Revealed in the log and not done;
// mounted or transformed both work (comments; the client sends no area trigger on a taxi). After an abandon, retaking the quest
// and going through the door replays it. The double is made first: it copies the player's looks, a transform included, before
// the camera's seat dismounts the player. One scene per group near the chamber (retail froze with two at once; ours): a group
// member who comes in while another's scene runs watches it in person (the actors are shown to the group) and is credited when
// it ends, as is any group member holding the quest who is inside the chamber then, alive or dead. Legion has no playerbots:
// MoP's bot branch is not ported. Replaces Legion's SmartTrigger row, which credited whoever walked in, with no scene.
class at_epl_gfr_slaughterhouse : public AreaTriggerScript
{
public:
    at_epl_gfr_slaughterhouse() : AreaTriggerScript("at_epl_gfr_slaughterhouse") { }

    bool OnTrigger(Player* player, AreaTriggerEntry const* /*trigger*/, bool enter) override
    {
        if (!enter || !player->IsAlive() || player->GetQuestStatus(QUEST_GIDWINS_FATE_REVEALED) != QUEST_STATUS_INCOMPLETE)
            return false;

        // Already watching, or carried by something else (a passenger's seat)
        if (player->GetVehicle() || player->isInFlight() || FindGfrActorOf(player, NPC_GFR_GIDWIN, 150.0f)
            || FindGfrActorOf(player, NPC_GFR_CAMERA, 150.0f))
            return false;

        // A watcher of the group's scene: credited by that scene's director at its end
        if (Creature* director = FindGroupGfrScene(player))
        {
            director->AI()->SetGUID(player->GetGUID(), DATA_GFR_WATCHER);
            return true;
        }

        // What is left of an earlier run of this player's
        DespawnGfrActorsOf(player, false);

        // The seated player cannot be reached, but mobs that followed would wait at the door: they let go (ours)
        player->CombatStop();

        player->CastSpell(player, SPELL_GFR_SUMMON_DOPPELGANGER, true);
        player->CastSpell(player, SPELL_GFR_MIRROR_IMAGE, true);
        player->CastSpell(player, SPELL_GFR_SUMMON_GIDWIN, true);
        player->CastSpell(player, SPELL_GFR_SUMMON_ANASTARI, true);
        for (uint32 entry : { NPC_GFR_DOPPELGANGER, NPC_GFR_GIDWIN, NPC_GFR_ANASTARI })
            ShareGfrActorWithGroup(player, FindGfrActorOf(player, entry));

        // Gidwin runs the scene (npc_epl_gfr_gidwin). Without him there is no scene: the quest completes at once, so that the
        // chain never stops here (its ender shows only once it is complete)
        if (!FindGfrActorOf(player, NPC_GFR_GIDWIN))
        {
            TC_LOG_ERROR("scripts", "at_epl_gfr_slaughterhouse: %s got no GFR Gidwin from spell %u; Gidwin's Fate Revealed is completed without its scene",
                player->GetName(), uint32(SPELL_GFR_SUMMON_GIDWIN));
            DespawnGfrActorsOf(player, true);
            CreditGfr(player);
            return true;
        }

        // The camera's summon (a vehicle) casts the hard-coded ride on it without a seat; its only seat is usable by override.
        // Should that not have seated the player, the seat is named (the director names it again while waiting)
        player->CastSpell(player, SPELL_GFR_SUMMON_CAMERA, true);
        if (Creature* camera = FindGfrActorOf(player, NPC_GFR_CAMERA))
            if (!player->GetVehicle())
                player->EnterVehicle(camera, GFR_CAMERA_SEAT);
        return true;
    }
};

// 45965 - GFR Event Camera
// Only the eye and the seat: it holds still where it was summoned (0.4 yd above the entry floor) and lets its rider out on the
// ground beneath it. Gidwin runs the scene (the camera, the player's minion, is unsummoned with any exit: Unit::_ExitVehicle).
struct npc_epl_gfr_camera : public ScriptedAI
{
    explicit npc_epl_gfr_camera(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC | UNIT_FLAG_NOT_SELECTABLE);
        // A flight movement of its own, or Creature::UpdateMovementFlags would put gravity back on its next update
        me->SetFlightMovement(CreatureFlightMovementType::DisableGravity);
        me->SetCanFly(true);
        me->SetDisableGravity(true);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    void UpdateAI(uint32 /*diff*/) override { }

    void CalcExitVehiclePos(Position& pos) override
    {
        float x = me->GetPositionX(), y = me->GetPositionY(), z = me->GetPositionZ();
        me->UpdateGroundPositionZ(x, y, z);
        pos.Relocate(x, y, z, me->GetOrientation());
    }
};

// 45956 Baroness Anastari, 45957 Tarenar, 45958 Argus, 45959 Fiona, 45960 Rimblat, 45961 Pamela, 45962 / 45963 Vex'tul,
// 45964 Lord Raymond George, 45978 Your Doppelganger, 46043 Beezil (Gidwin's Fate Revealed); Gidwin 45955 derives from it.
// Actors of one player's scene: Gidwin moves and voices them. Until the charge they are passive and immune; then the fighters and
// the Baroness fight each other and nobody else. No damage kills an actor and players do none to them. Without their player or
// the scene's Gidwin they leave.
struct npc_epl_gfr_actor : public ScriptedAI
{
    explicit npc_epl_gfr_actor(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _playerGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
    }

    void AttackStart(Unit* who) override
    {
        if (!_fighting || !who || !IsOpponent(who))
            return;

        ScriptedAI::AttackStart(who);
    }

    void MoveInLineOfSight(Unit* /*who*/) override { }

    // No way home: the fight is over or has no target left, so the actor stands where it is
    void EnterEvadeMode() override
    {
        StandDown();
    }

    // Players and what they control do no damage to an actor (a group member sees the scene and could hit the Baroness once she
    // is attackable); nothing kills an actor: the Baroness falls by the script
    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (attacker && attacker->GetCharmerOrOwnerPlayerOrPlayerItself())
        {
            damage = 0;
            return;
        }

        if (damage >= me->GetHealth())
            damage = me->GetHealth() > 1 ? me->GetHealth() - 1 : 0;
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_GFR_STOP && !_fighting)
            me->SetFacingTo(me->GetAngle(GfrAnastariSpot.GetPositionX(), GfrAnastariSpot.GetPositionY()));
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == DATA_GFR_FOE)
            _foeGUID = guid;
    }

    void DoAction(int32 const action) override
    {
        switch (action)
        {
            case ACTION_GFR_FIGHT:
                // Both flags go: a creature refuses an IMMUNE_TO_PC victim too (Unit::isTargetableForAttack), and IMMUNE_TO_NPC
                // is checked between creatures
                _fighting = true;
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                me->SetReactState(REACT_AGGRESSIVE);
                if (Unit* foe = ObjectAccessor::GetUnit(*me, _foeGUID))
                    AttackStart(foe);
                break;
            case ACTION_GFR_STAND_DOWN:
                StandDown();
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer <= diff)
        {
            _checkTimer = 1 * IN_MILLISECONDS;
            if (!HasScene())
            {
                me->DespawnOrUnsummon();
                return;
            }
        }
        else
            _checkTimer -= diff;

        if (!_fighting)
            return;

        // The fight is between the scene's own actors: whoever else got on the threat list (a player's swing that did nothing)
        // is not followed
        Unit* foe = ObjectAccessor::GetUnit(*me, _foeGUID);
        if (!foe || !foe->IsAlive())
            return;
        if (me->getVictim() != foe)
            ScriptedAI::AttackStart(foe);

        DoMeleeAttackIfReady();
    }

protected:
    // The player is here and the scene's Gidwin (its director) still runs
    virtual bool HasScene()
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        return player && player->IsInWorld() && FindGfrActorOf(player, NPC_GFR_GIDWIN, 150.0f);
    }

    void StandDown()
    {
        if (!_fighting)
            return;

        _fighting = false;
        me->CombatStop(true);
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        if (me->IsAlive())
            me->SetFacingTo(me->GetAngle(GfrTableSpot.GetPositionX(), GfrTableSpot.GetPositionY()));
    }

    ObjectGuid _playerGUID;
    ObjectGuid _foeGUID;
    uint32 _checkTimer = 1 * IN_MILLISECONDS;
    bool _fighting = false;

private:
    // The Baroness fights the fighters of the same scene, the fighters fight her
    bool IsOpponent(Unit* who) const
    {
        Creature* creature = who->ToCreature();
        if (!creature || !creature->isSummon() || creature->ToTempSummon()->GetSummonerGUID() != _playerGUID)
            return false;

        if (me->GetEntry() == NPC_GFR_ANASTARI)
            return IsGfrFighter(creature->GetEntry());
        return creature->GetEntry() == NPC_GFR_ANASTARI;
    }
};

// 45955 - Gidwin Goldbraids (Gidwin's Fate Revealed): tied on the table, and the scene's director.
// Legion's camera is the player's minion and is unsummoned with the rider's exit, the rider's death or logout, with no hook of
// its own (CreatureAI has no Unsummoned): so Gidwin, who stays on the table for the whole scene, runs it and watches its player
// and camera every update, as The Reckoning's Sylvanas does in Western Plaguelands. The lines and their order are sourced (the
// wiki's notes, comments; broadcast texts 46064-46069); the timings are ours (as MoP), except that the quest completes about 15 s
// after the double reaches the Baroness (a scene that froze "ended after about 15 seconds of waiting, and the quest still
// completed"):
//  t+1 Gidwin taunts her; t+5 she answers. t+8 Tarenar comes in and runs up to her with the player's double; t+12 Tarenar, t+14
//  the Baroness. t+16 the rest of the party comes in, by who joined the caravan, and George and the ghosts appear behind her;
//  t+19 Argus. t+21 Tarenar yells "Charge!" and the fighters attack; she fights back. t+26 she dies, Gidwin gets up and dances.
//  t+28 every actor goes, the quest completes (the party's static copies in the slaughterhouse show from then: scope A's
//  staging) and the player is let out on the floor beneath the camera, inside the slaughterhouse.
// Every way out ends it once and completes the quest: the scene's end, the player's death, a seat lost or never taken, the
// camera gone. A logout or a far teleport (the player is no longer on this map) is credited at the player's next login or map
// entry (player_epl_gfr_credit). An abandon ends it with no credit. The group members who watched (came through the door during
// the scene, or are inside the chamber at its end, alive or dead) are credited when the scene plays to its end, and only then.
// Lines are plain Talk: says
// reach every player in range in phase (bystanders heard "Charge!"), as on retail.
struct npc_epl_gfr_gidwin : public npc_epl_gfr_actor
{
    explicit npc_epl_gfr_gidwin(Creature* creature) : npc_epl_gfr_actor(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        npc_epl_gfr_actor::IsSummonedBy(summoner);
        if (Player* player = summoner->ToPlayer())
            if (Group* group = player->GetGroup())
                _groupGUID = group->GetGUID();

        // "Gidwin tied to a table" (the wiki's notes): the pose is ours, lying on it
        me->SetStandState(UNIT_STAND_STATE_SLEEP);

        _events.ScheduleEvent(EVENT_GFR_WAIT_FOR_RIDER, 500);
    }

    // A group member who came through the door during the scene: watches it in person. The actors carry the group's GUID only
    // if the player was grouped when they were summoned (a group formed or changed since, or a member who joined it later, would
    // otherwise see nothing), so the watcher is added to every actor's personal list by name, and to those summoned later
    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != DATA_GFR_WATCHER || _done)
            return;

        _watchers.insert(guid);
        ShowTo(me, guid);
        for (auto const& actor : _actors)
            if (Creature* creature = ObjectAccessor::GetCreature(*me, actor.second))
                ShowTo(creature, guid);
        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
            for (uint32 entry : { NPC_GFR_DOPPELGANGER, NPC_GFR_ANASTARI })
                if (Creature* creature = FindGfrActorOf(player, entry))
                    ShowTo(creature, guid);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_done)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld())
        {
            Finish(nullptr);
            return;
        }

        // Abandoned (or completed elsewhere): the scene stops, nothing is credited
        if (player->GetQuestStatus(QUEST_GIDWINS_FATE_REVEALED) != QUEST_STATUS_INCOMPLETE)
        {
            Finish(player);
            return;
        }

        if (_started && (!player->IsAlive() || !OnOwnCamera(player)))
        {
            Finish(player);
            return;
        }

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_GFR_WAIT_FOR_RIDER:
                    if (OnOwnCamera(player))
                        Start(player);
                    else if (++_boardTries < 10 && player->IsAlive())
                    {
                        // The boarding is asynchronous in Legion; the seat is named again once, should the ride not have held
                        if (_boardTries == 4 && !player->GetVehicle())
                            if (Creature* camera = FindGfrActorOf(player, NPC_GFR_CAMERA))
                                player->EnterVehicle(camera, GFR_CAMERA_SEAT);
                        _events.ScheduleEvent(EVENT_GFR_WAIT_FOR_RIDER, 500);
                    }
                    else
                    {
                        // Last resort, not expected: the quest still completes (its ender shows only then)
                        TC_LOG_ERROR("scripts", "npc_epl_gfr_gidwin: %s could not be seated in the GFR Event Camera (camera: %u, on a vehicle: %u, alive: %u); "
                            "Gidwin's Fate Revealed is completed without its scene", player->GetName(),
                            FindGfrActorOf(player, NPC_GFR_CAMERA) ? 1 : 0, player->GetVehicle() ? 1 : 0, player->IsAlive() ? 1 : 0);
                        Finish(player);
                        return;
                    }
                    break;
                case EVENT_GFR_GIDWIN_TAUNTS:
                    Talk(TALK_GFR_GIDWIN_WITCH);
                    break;
                case EVENT_GFR_ANASTARI_SCOFFS:
                    if (Creature* anastari = Actor(NPC_GFR_ANASTARI))
                        anastari->AI()->Talk(TALK_GFR_ANASTARI_NOBODY);
                    break;
                case EVENT_GFR_TARENAR_ENTERS:
                    Summon(player, SPELL_GFR_SUMMON_TARENAR, NPC_GFR_TARENAR);
                    RunToGfrStop(Actor(NPC_GFR_TARENAR));
                    RunToGfrStop(Actor(NPC_GFR_DOPPELGANGER));
                    break;
                case EVENT_GFR_TARENAR_ANSWERS:
                    if (Creature* tarenar = Actor(NPC_GFR_TARENAR))
                        tarenar->AI()->Talk(TALK_GFR_TARENAR_WRONG);
                    break;
                case EVENT_GFR_ANASTARI_LAUGHS:
                    if (Creature* anastari = Actor(NPC_GFR_ANASTARI))
                        anastari->AI()->Talk(TALK_GFR_ANASTARI_TWO_OF_YOU);
                    break;
                case EVENT_GFR_PARTY_ENTERS:
                    PartyEnters(player);
                    break;
                case EVENT_GFR_ARGUS_DIFFERS:
                    if (Creature* argus = Actor(NPC_GFR_ARGUS))
                        argus->AI()->Talk(TALK_GFR_ARGUS_DIFFER);
                    break;
                case EVENT_GFR_CHARGE:
                    Charge();
                    break;
                case EVENT_GFR_ANASTARI_FALLS:
                    AnastariFalls();
                    break;
                case EVENT_GFR_END:
                    Finish(player, true);
                    return;
                default:
                    break;
            }

            if (_done)
                return;
        }
    }

private:
    // Gidwin is the director: he is here as long as he runs
    bool HasScene() override { return true; }

    bool OnOwnCamera(Player* player) const
    {
        Unit* base = player->GetVehicleBase();
        return base && base->GetEntry() == NPC_GFR_CAMERA && base->isSummon()
            && base->ToTempSummon()->GetSummonerGUID() == player->GetGUID();
    }

    void Start(Player* player)
    {
        _started = true;

        _actors[NPC_GFR_GIDWIN] = me->GetGUID();
        for (uint32 entry : { NPC_GFR_DOPPELGANGER, NPC_GFR_ANASTARI })
            Track(player, entry);

        _events.ScheduleEvent(EVENT_GFR_GIDWIN_TAUNTS, 1000);
        _events.ScheduleEvent(EVENT_GFR_ANASTARI_SCOFFS, 5000);
        _events.ScheduleEvent(EVENT_GFR_TARENAR_ENTERS, 8000);
        _events.ScheduleEvent(EVENT_GFR_TARENAR_ANSWERS, 12000);
        _events.ScheduleEvent(EVENT_GFR_ANASTARI_LAUGHS, 14000);
        _events.ScheduleEvent(EVENT_GFR_PARTY_ENTERS, 16000);
        _events.ScheduleEvent(EVENT_GFR_ARGUS_DIFFERS, 19000);
        _events.ScheduleEvent(EVENT_GFR_CHARGE, 21000);
        _events.ScheduleEvent(EVENT_GFR_ANASTARI_FALLS, 26000);
        _events.ScheduleEvent(EVENT_GFR_END, 28000);
    }

    static void RunToGfrStop(Creature* actor)
    {
        if (!actor)
            return;

        for (GfrStop const& stop : GfrStops)
        {
            if (stop.entry != actor->GetEntry())
                continue;

            actor->SetWalk(false);
            actor->GetMotionMaster()->MovePoint(POINT_GFR_STOP, stop.pos);
            return;
        }
    }

    // "Fiona, Argus and anyone else you've recruited", Lord Raymond George, Vex'tul "as a ghost" and Pamela's ghost "by the
    // baroness" (comments). Fiona, Argus (his recruitment, The Trek Continues, is on the main chain) and George always come
    void PartyEnters(Player* player)
    {
        Summon(player, SPELL_GFR_SUMMON_FIONA, NPC_GFR_FIONA);
        Summon(player, SPELL_GFR_SUMMON_ARGUS, NPC_GFR_ARGUS);
        if (player->GetQuestRewardStatus(QUEST_AN_OPPORTUNE_ALLIANCE))
            Summon(player, SPELL_GFR_SUMMON_RIMBLAT, NPC_GFR_RIMBLAT);
        if (player->GetQuestRewardStatus(QUEST_BEEZILS_FLAG))
            Summon(player, SPELL_GFR_SUMMON_BEEZIL, NPC_GFR_BEEZIL);
        if (player->GetQuestRewardStatus(QUEST_INTO_THE_FLAMES))
            Summon(player, SPELL_GFR_SUMMON_VEXTUL_DEAD, NPC_GFR_VEXTUL_DEAD);
        else if (player->GetQuestRewardStatus(QUEST_HONOR_AND_STRENGTH))
            Summon(player, SPELL_GFR_SUMMON_VEXTUL_LIVE, NPC_GFR_VEXTUL_LIVE);
        if (player->GetQuestRewardStatus(QUEST_BATTLE_OF_DARROWSHIRE))
            Summon(player, SPELL_GFR_SUMMON_PAMELA, NPC_GFR_PAMELA);
        Summon(player, SPELL_GFR_SUMMON_GEORGE, NPC_GFR_GEORGE);

        for (uint32 entry : { NPC_GFR_FIONA, NPC_GFR_ARGUS, NPC_GFR_RIMBLAT, NPC_GFR_BEEZIL, NPC_GFR_VEXTUL_LIVE })
            RunToGfrStop(Actor(entry));
    }

    // Tarenar yells; the fighters attack the Baroness and she fights back (Tarenar)
    void Charge()
    {
        if (Creature* tarenar = Actor(NPC_GFR_TARENAR))
            tarenar->AI()->Talk(TALK_GFR_TARENAR_CHARGE);

        Creature* anastari = Actor(NPC_GFR_ANASTARI);
        if (!anastari)
            return;

        for (auto const& actor : _actors)
        {
            if (!IsGfrFighter(actor.first))
                continue;
            if (Creature* fighter = ObjectAccessor::GetCreature(*me, actor.second))
            {
                if (!fighter->IsAlive())
                    continue;
                fighter->AI()->SetGUID(anastari->GetGUID(), DATA_GFR_FOE);
                fighter->AI()->DoAction(ACTION_GFR_FIGHT);
                if (!_firstFighter)
                    _firstFighter = fighter->GetGUID();
            }
        }

        ObjectGuid const herFoe = _actors.count(NPC_GFR_TARENAR) ? _actors[NPC_GFR_TARENAR] : _firstFighter;
        anastari->AI()->SetGUID(herFoe, DATA_GFR_FOE);
        anastari->AI()->DoAction(ACTION_GFR_FIGHT);
    }

    // "Everyone attacks Anastari, and eventually she dies. Gidwin gets up from the table and starts to dance."
    void AnastariFalls()
    {
        if (Creature* anastari = Actor(NPC_GFR_ANASTARI))
        {
            Creature* tarenar = Actor(NPC_GFR_TARENAR);
            Unit* killer = tarenar ? tarenar : me;
            // Nobody's kill: no loot, and no experience (flags_extra NO_XP_AT_KILL on every actor)
            anastari->SetLootRecipient(nullptr);
            killer->Kill(anastari);
        }

        for (auto const& actor : _actors)
            if (IsGfrFighter(actor.first))
                if (Creature* fighter = ObjectAccessor::GetCreature(*me, actor.second))
                    if (fighter->IsAlive())
                        fighter->AI()->DoAction(ACTION_GFR_STAND_DOWN);

        // Gidwin's pose on the table is ours (no source shows it): lying tied, then up and dancing
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_DANCE);
    }

    void Summon(Player* player, uint32 spellId, uint32 entry)
    {
        player->CastSpell(player, spellId, true);
        Track(player, entry);
        Creature* actor = Actor(entry);
        ShareGfrActorWithGroup(player, actor);
        if (actor)
            for (ObjectGuid const& watcher : _watchers)
                ShowTo(actor, watcher);
    }

    static void ShowTo(Creature* actor, ObjectGuid const& viewer)
    {
        if (actor->IsInPersonnalVisibilityList(viewer))
            return;
        actor->AddPlayerInPersonnalVisibilityList(viewer);
        actor->UpdateObjectVisibility();
    }

    void Track(Player* player, uint32 entry)
    {
        if (Creature* actor = FindGfrActorOf(player, entry))
            _actors[entry] = actor->GetGUID();
    }

    Creature* Actor(uint32 entry)
    {
        auto itr = _actors.find(entry);
        if (itr == _actors.end())
            return nullptr;

        Creature* actor = ObjectAccessor::GetCreature(*me, itr->second);
        return actor && actor->IsAlive() ? actor : nullptr;
    }

    // The group members holding the quest who watched: those who came through the door during the scene, and those inside the
    // chamber when it ends (within 20 yd of its middle, the camera's spot included, the door not), alive or dead. Only a scene
    // played to its end credits them (MoP's rule: the watchers are credited at the scene's end); a scene cut short by its own
    // player (abandon, logout, teleport, death, a lost seat) leaves them with the quest in progress and the door free: going
    // through it again plays their own scene
    void CreditWatchers(Player* player)
    {
        // The player's group now (it may have been formed during the scene), else the one at the start
        ObjectGuid groupGUID = _groupGUID;
        if (Group* group = player->GetGroup())
            groupGUID = group->GetGUID();
        if (groupGUID.IsEmpty())
            return;

        Map::PlayerList const& players = me->GetMap()->GetPlayers();
        for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
        {
            Player* member = itr->getSource();
            if (!member || member->GetGUID() == _playerGUID || !member->IsInWorld() || !member->GetGroup()
                || member->GetGroup()->GetGUID() != groupGUID)
                continue;

            bool const insideChamber = member->GetExactDist2d(GfrChamberMiddle.GetPositionX(), GfrChamberMiddle.GetPositionY()) <= 20.0f
                && std::fabs(member->GetPositionZ() - GfrChamberMiddle.GetPositionZ()) <= 8.0f;
            if (insideChamber || (_watchers.count(member->GetGUID()) && member->IsWithinDistInMap(me, 150.0f)))
                CreditGfr(member);
        }
    }

    // The actors go before the credit: the credit shows the party's static copies in the slaughterhouse (scope A's staging,
    // spell_area in area 2277 from 27526 complete), so nobody stands there twice. Then the player gets off where the camera stands
    // (npc_epl_gfr_camera::CalcExitVehiclePos); no teleport follows, so the exit is not cut off. A player no longer on this map is
    // credited at the next login or map entry. Gidwin goes last.
    void Finish(Player* player, bool sceneEnded = false)
    {
        if (_done)
            return;
        _done = true;
        _events.Reset();

        for (auto const& actor : _actors)
            if (actor.second != me->GetGUID())
                if (Creature* creature = ObjectAccessor::GetCreature(*me, actor.second))
                    creature->DespawnOrUnsummon();
        _actors.clear();

        if (sceneEnded && player)
            CreditWatchers(player);

        if (!player)
        {
            // Logged out (OnLogout remembered a seated player too) or teleported away: credited where the player shows up next
            RememberGfrCredit(_playerGUID);
            me->DespawnOrUnsummon();
            return;
        }

        DespawnGfrActorsOf(player, false);
        CreditGfr(player);

        if (Creature* camera = FindGfrActorOf(player, NPC_GFR_CAMERA, 150.0f))
        {
            if (player->GetVehicleBase() == camera)
                player->ExitVehicle();
            else
                camera->RemoveAurasByType(SPELL_AURA_CONTROL_VEHICLE, player->GetGUID());
            camera->DespawnOrUnsummon(500);
        }

        // Unit::_ExitVehicle does not reset the fall information: the step down is 0.4 yd, but a fall counted from where the player
        // boarded is not (port-traps, Hinterlands)
        player->AddDelayedEvent(300, [player]()
        {
            if (player->IsInWorld() && !player->GetVehicle())
                player->SetFallInformation(0, player->GetPositionZ());
        });

        me->DespawnOrUnsummon();
    }

    EventMap _events;
    ObjectGuid _groupGUID;
    ObjectGuid _firstFighter;
    GuidSet _watchers;
    std::map<uint32, ObjectGuid> _actors;
    uint8 _boardTries = 0;
    bool _started = false;
    bool _done = false;
};

// A player whose scene ended away from its map is credited on the next login or map entry. A player who logged out seated in the
// camera is remembered at logout too (PlayerScript::OnLogout runs on the map thread after the save and before the vehicle exit).
// After a server stop the memory is gone: a player who logs in alive on the camera's spot with the quest in progress is credited.
// The seat's attachment offset is 0 and the camera never moves, so a seated player is saved at the camera's own position, 0.4 yd
// above the entry floor; a player let out (or standing) on the floor beneath it is 0.4 yd lower and is not taken for a seated one
// (within 1 yd flat and 0.15 yd of the seat's height; MoP's 2.5 yd / 3 yd box also took the floor).
class player_epl_gfr_credit : public PlayerScript
{
public:
    player_epl_gfr_credit() : PlayerScript("player_epl_gfr_credit") { }

    void OnLogout(Player* player) override
    {
        Unit* base = player->GetVehicleBase();
        if (base && base->GetEntry() == NPC_GFR_CAMERA && player->GetQuestStatus(QUEST_GIDWINS_FATE_REVEALED) == QUEST_STATUS_INCOMPLETE)
            RememberGfrCredit(player->GetGUID());
    }

    void OnLogin(Player* player) override
    {
        if (TakeGfrCredit(player->GetGUID()))
        {
            CreditGfr(player);
            return;
        }

        if (player->GetMapId() != 0 || !player->IsAlive() || player->GetQuestStatus(QUEST_GIDWINS_FATE_REVEALED) != QUEST_STATUS_INCOMPLETE)
            return;

        if (player->GetExactDist2d(GfrSeatSpot.GetPositionX(), GfrSeatSpot.GetPositionY()) > 1.0f
            || std::fabs(player->GetPositionZ() - GfrSeatSpot.GetPositionZ()) > 0.15f)
            return;

        CreditGfr(player);
    }

    // An abandon forgets a remembered credit: a retaken quest is credited by its own scene only
    void OnQuestAbandon(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_GIDWINS_FATE_REVEALED)
            TakeGfrCredit(player->GetGUID());
    }

    // A far teleport out of the scene; at login OnLogin above does it (the session is still loading here then)
    void OnMapChanged(Player* player) override
    {
        if (player->GetSession()->PlayerLoading())
            return;

        if (TakeGfrCredit(player->GetGUID()))
            CreditGfr(player);
    }
};

// 85682 - GFR: Mirror Image Aura
// The player's own doppelganger takes the player's looks (effect 0, CLONE_CASTER; Legion's handler ignores its misc value, which
// 7.3.5 changed from 0 to 3, as for The Reckoning's 84259) and weapons: effects 1 and 2 are script effects whose values are Copy
// Weapon 41055 and Copy Off-hand Weapon 45206, which the player casts on the double (spell_generic_clone_weapon). The condition
// names only the entry; a group member's doppelganger stands on the same spot, so the target is the caster's own. (85683, the
// double's "Script Effect Player Cast Mirror Image", is not used: the player casts this spell itself.)
class spell_epl_gfr_mirror_image : public SpellScript
{
    PrepareSpellScript(spell_epl_gfr_mirror_image);

    void SelectOwnDouble(WorldObject*& target)
    {
        if (Player* player = GetCaster()->ToPlayer())
            if (Creature* own = FindGfrActorOf(player, NPC_GFR_DOPPELGANGER, 40.0f))
                target = own;
    }

    void HandleCopyWeapon(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        if (Unit* target = GetHitUnit())
            GetCaster()->CastSpell(target, uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_epl_gfr_mirror_image::SelectOwnDouble, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_epl_gfr_mirror_image::SelectOwnDouble, EFFECT_1, TARGET_UNIT_NEARBY_ENTRY);
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_epl_gfr_mirror_image::SelectOwnDouble, EFFECT_2, TARGET_UNIT_NEARBY_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_epl_gfr_mirror_image::HandleCopyWeapon, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
        OnEffectHitTarget += SpellEffectFn(spell_epl_gfr_mirror_image::HandleCopyWeapon, EFFECT_2, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

void AddSC_eastern_plaguelands_finale()
{
    RegisterSpellScript(spell_epl_burn_corpse);
    RegisterCreatureAI(npc_epl_corpsebeast);
    RegisterSpellScript(spell_epl_summon_argent_lightwell);
    new at_epl_gfr_slaughterhouse();
    RegisterCreatureAI(npc_epl_gfr_camera);
    RegisterCreatureAI(npc_epl_gfr_actor);
    RegisterCreatureAI(npc_epl_gfr_gidwin);
    RegisterSpellScript(spell_epl_gfr_mirror_image);
    new player_epl_gfr_credit();
}
