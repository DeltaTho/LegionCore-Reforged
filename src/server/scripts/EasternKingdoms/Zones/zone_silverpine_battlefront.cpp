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

// Silverpine Forest: Ambermill, the Battlefront, Pyrewood and Cities in Dust.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "WorldSession.h"
#include "ObjectAccessor.h"
#include "GossipDef.h"
#include "Map.h"

/*######
## The Battlefront: Godfrey, Walden and Ashbury go with the player (Taking the Battlefront to On Her Majesty's Secret Service)
######*/

enum BattlefrontCompanions
{
    NPC_GODFREY_BATTLEFRONT                     = 45878,
    NPC_WALDEN_BATTLEFRONT                      = 45879,
    NPC_ASHBURY_BATTLEFRONT                     = 45880,

    SPELL_BATTLEFRONT_SUMMON_MASTER_AURA        = 85516,
    SPELL_SUMMON_GODFREY_BATTLEFRONT            = 85517,
    SPELL_SUMMON_WALDEN_BATTLEFRONT             = 85518,
    SPELL_SUMMON_ASHBURY_BATTLEFRONT            = 85519,

    BATTLEFRONT_COMPANION_COUNT                 = 3
};

static uint32 const BattlefrontCompanionSummonSpells[BATTLEFRONT_COMPANION_COUNT] =
{
    SPELL_SUMMON_GODFREY_BATTLEFRONT, SPELL_SUMMON_WALDEN_BATTLEFRONT, SPELL_SUMMON_ASHBURY_BATTLEFRONT
};

static uint32 const BattlefrontCompanionEntries[BATTLEFRONT_COMPANION_COUNT] =
{
    NPC_GODFREY_BATTLEFRONT, NPC_WALDEN_BATTLEFRONT, NPC_ASHBURY_BATTLEFRONT
};

// The player's own summons of an entry (Unit::GetSummonList holds every TempSummon whose summoner is the unit), alive
static Creature* FindOwnSummon(Unit* owner, uint32 entry, float range)
{
    for (ObjectGuid const& guid : *owner->GetSummonList(entry))
        if (Creature* summon = ObjectAccessor::GetCreature(*owner, guid))
            if (summon->IsAlive() && summon->IsWithinDistInMap(owner, range))
                return summon;
    return nullptr;
}

// Whether one of Battlefront Summon Master Aura's spell_area rows still gives it to the player where they are
static bool IsBattlefrontAuraStillGiven(Player* player)
{
    uint32 zone = 0, area = 0;
    player->GetZoneAndAreaId(zone, area);

    SpellAreaMapBounds bounds = sSpellMgr->GetSpellAreaMapBounds(SPELL_BATTLEFRONT_SUMMON_MASTER_AURA);
    for (SpellAreaMap::const_iterator itr = bounds.first; itr != bounds.second; ++itr)
        if (itr->second.IsFitToRequirements(player, zone, area))
            return true;
    return false;
}

static void DismissBattlefrontCompanions(Unit* owner)
{
    // the summon spells also leave a hidden, permanent dummy aura on the player (effect 1): it goes with the companions
    for (uint32 spellId : BattlefrontCompanionSummonSpells)
        owner->RemoveAurasDueToSpell(spellId);

    for (uint32 entry : BattlefrontCompanionEntries)
    {
        std::list<Creature*> companions;
        for (ObjectGuid const& guid : *owner->GetSummonList(entry))
            if (Creature* companion = ObjectAccessor::GetCreature(*owner, guid))
                companions.push_back(companion);

        for (Creature* companion : companions)
            companion->DespawnOrUnsummon();
    }
}

// 85516 - Battlefront Summon Master Aura
// spell_area gives it in Silverpine Forest from Taking the Battlefront until On Her Majesty's Secret Service is turned in, and to
// characters who reached On Her Majesty's Secret Service under Legion's old chain while Of No Consequence, Lessons in Fear or
// 7th Legion Battle Plans is still in their log (only Ashbury and Walden end those).
// Godfrey, Walden and Ashbury (85517-85519, guardians of SummonProperties 3045) are summoned when the aura comes and whenever one
// of them is missing (after a login, a death, a flight or a teleport) or left far behind, and leave with it. Spell::SummonGuardian
// already makes a guardian follow its owner; the three come out on one spot, so each is put on its own follow spot at once
// (Unit::SetMinion spreads their follow angles, overwriting any angle a script sets). Battlefront Broadcast (85515, the
// periodic trigger) is not needed. Player::SetQuestUpdate applies and removes spell_area auras on every quest status change, so
// no periodic quest check is needed either.
class spell_silverpine_battlefront_summon_master_aura : public AuraScript
{
    PrepareAuraScript(spell_silverpine_battlefront_summon_master_aura);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_GODFREY_BATTLEFRONT, SPELL_SUMMON_WALDEN_BATTLEFRONT, SPELL_SUMMON_ASHBURY_BATTLEFRONT });
    }

    // The first summon waits a second: the aura comes in the middle of the quest reward (SetQuestUpdate), 100 ms before the phase
    // update that drops phase 191 for Taking the Battlefront; in game (2026-11-29) the trio summoned there stayed unseen until a
    // relog. Summoned a second later, they come after the reward and the phase change.
    void OnApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            if (player->IsInWorld())
                player->AddDelayedEvent(1000, [player]() -> void
                {
                    if (player->IsInWorld() && player->HasAura(SPELL_BATTLEFRONT_SUMMON_MASTER_AURA))
                        SummonMissingCompanions(player);
                });
    }

    // SetQuestUpdate removes a spell_area aura when a row keyed on the changed quest stops fitting, without looking at the rows
    // keyed on other quests: handing in Of No Consequence with Lessons in Fear still open (old-chain characters) took the aura away
    // although another row still gives it. The companions then stay and the aura comes back.
    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        Player* player = target->ToPlayer();
        if (player && player->IsInWorld() && player->IsAlive() && !player->GetSession()->PlayerLogout() && IsBattlefrontAuraStillGiven(player))
        {
            player->AddDelayedEvent(500, [player]() -> void
            {
                if (player->HasAura(SPELL_BATTLEFRONT_SUMMON_MASTER_AURA))
                    return;

                if (player->IsInWorld() && player->IsAlive() && IsBattlefrontAuraStillGiven(player))
                    player->CastSpell(player, SPELL_BATTLEFRONT_SUMMON_MASTER_AURA, true);

                if (!player->HasAura(SPELL_BATTLEFRONT_SUMMON_MASTER_AURA))
                    DismissBattlefrontCompanions(player);
            });
            return;
        }

        DismissBattlefrontCompanions(target);
    }

    void CalcPeriodic(AuraEffect const* /*aurEff*/, bool& isPeriodic, int32& amplitude)
    {
        isPeriodic = true;
        amplitude = 5 * IN_MILLISECONDS;
    }

    void OnPeriodic(AuraEffect const* /*aurEff*/)
    {
        PreventDefaultAction();

        if (Player* player = GetTarget()->ToPlayer())
            if (player->IsInWorld())
                SummonMissingCompanions(player);
    }

    void Register() override
    {
        OnEffectApply += AuraEffectApplyFn(spell_silverpine_battlefront_summon_master_aura::OnApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_silverpine_battlefront_summon_master_aura::AfterRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_silverpine_battlefront_summon_master_aura::CalcPeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_silverpine_battlefront_summon_master_aura::OnPeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }

private:
    // One of each, the player's own: a companion that is dead or left far behind is replaced
    static void SummonMissingCompanions(Player* player)
    {
        if (!player->IsAlive() || player->isInFlight() || player->GetVehicle())
            return;

        bool summoned[BATTLEFRONT_COMPANION_COUNT] = { };
        bool anySummoned = false;
        for (uint8 i = 0; i < BATTLEFRONT_COMPANION_COUNT; ++i)
        {
            bool found = false;
            std::list<Creature*> stale;
            for (ObjectGuid const& guid : *player->GetSummonList(BattlefrontCompanionEntries[i]))
            {
                if (Creature* companion = ObjectAccessor::GetCreature(*player, guid))
                {
                    // Only one the player's client has counts (a companion the client never got is replaced at the next check,
                    // instead of standing unseen until a relog); a fresh summon is at the client within a second, checks are 5 s apart
                    if (!found && companion->IsAlive() && companion->IsWithinDistInMap(player, 100.0f) && player->HaveAtClient(companion))
                        found = true;
                    else
                        stale.push_back(companion);
                }
            }

            for (Creature* companion : stale)
                companion->DespawnOrUnsummon();

            if (found)
                continue;

            player->CastSpell(player, BattlefrontCompanionSummonSpells[i], true);
            summoned[i] = true;
            anySummoned = true;
        }

        if (!anySummoned)
            return;

        // The follow angles are final once all three are there: put each one summoned on its spot, and let every one out of combat
        // follow with its own angle
        for (uint8 i = 0; i < BATTLEFRONT_COMPANION_COUNT; ++i)
        {
            Creature* companion = FindOwnSummon(player, BattlefrontCompanionEntries[i], 100.0f);
            if (!companion)
                continue;

            // Guardian::InitStats makes them aggressive: they would charge every enemy across the Battlefront. They defend
            // themselves and the player instead (MoP: defensive on summon).
            if (summoned[i])
                companion->SetReactState(REACT_DEFENSIVE);

            if (companion->isInCombat())
                continue;

            if (summoned[i])
            {
                float x, y, z;
                player->GetClosePoint(x, y, z, companion->GetObjectSize(), companion->GetFollowDistance(), companion->GetFollowAngle());
                companion->NearTeleportTo(x, y, z, player->GetOrientation());
            }

            companion->GetMotionMaster()->Clear(false);
            companion->GetMotionMaster()->MoveFollow(player, companion->GetFollowDistance(), companion->GetFollowAngle());
        }
    }
};

/*######
## Cities in Dust (27601)
######*/

enum CitiesInDust
{
    QUEST_CITIES_IN_DUST                        = 27601,

    NPC_CITIES_IN_DUST_QUEST_CREDIT             = 46019,
    NPC_SYLVANAS_CITIES_IN_DUST                 = 46026,
    NPC_LORNA_CITIES_IN_DUST                    = 46027,
    NPC_GODFREY_CITIES_IN_DUST                  = 46028,
    NPC_WALDEN_CITIES_IN_DUST                   = 46029,
    NPC_ASHBURY_CITIES_IN_DUST                  = 46030,
    NPC_CROMUSH_CITIES_IN_DUST                  = 46031,
    NPC_ARTHURA_CITIES_IN_DUST                  = 46032,
    NPC_DASCHLA_CITIES_IN_DUST                  = 46033,
    NPC_AGATHA_CITIES_IN_DUST                   = 46034,
    NPC_BLOODFANG_CITIES_IN_DUST                = 46035,
    NPC_CROWLEY_CITIES_IN_DUST                  = 46036,

    SPELL_SUMMON_SYLVANAS_CITIES_IN_DUST        = 85864,
    SPELL_SUMMON_CROMUSH_CITIES_IN_DUST         = 85868,
    SPELL_SUMMON_ARTHURA_CITIES_IN_DUST         = 85869,
    SPELL_SUMMON_AGATHA_CITIES_IN_DUST          = 85870,
    SPELL_SUMMON_DASCHLA_CITIES_IN_DUST         = 85871,
    SPELL_SONG_OF_SYLVANAS                      = 85874,
    SPELL_SHIELD_OF_THE_VALKYR                  = 85934,
    SPELL_EXECUTION                             = 85944,
    SPELL_RAISE_FORSAKEN_CITIES_IN_DUST         = 85950,
    SPELL_PERMANENT_FEIGN_DEATH                 = 29266,

    GOSSIP_MENU_SYLVANAS_FORSAKEN_FRONT         = 11823,

    EVENT_CITIES_START                          = 1,
    // The scene at the Greymane Wall: its steps follow each other from here up to EVENT_CITIES_CREDIT
    EVENT_CITIES_SCENE                          = 2,
    EVENT_CITIES_CROWLEY_ARRIVED                = 3,
    EVENT_CITIES_BRING_HER                      = 14,
    EVENT_CITIES_GODFREY_ARRIVED                = 15,
    EVENT_CITIES_EXECUTION                      = 25,
    EVENT_CITIES_FIGHT                          = 29,
    EVENT_CITIES_FALL_BACK                      = 33,
    EVENT_CITIES_RAISE                          = 40,
    EVENT_CITIES_SACRIFICE                      = 41,
    EVENT_CITIES_CREDIT                         = 46,       // the last step: credit and end

    // Point ids of the march are this plus the step in the route
    POINT_CITIES_ROUTE                          = 100,
    POINT_CITIES_SPOT                           = 1,

    SEAT_GODFREY_LORNA                          = 0
};

// Lady Sylvanas Windrunner (46026)
enum CitiesInDustSylvanasTexts
{
    TALK_CID_SYLVANAS_ONWARD                    = 0,  // 46139
    TALK_CID_SYLVANAS_CITIES_IN_DUST            = 1,  // 46141
    TALK_CID_SYLVANAS_SURRENDER                 = 2,  // 46142
    TALK_CID_SYLVANAS_SCURRY                    = 3,  // 46143
    TALK_CID_SYLVANAS_GREYMANE_WALL             = 4,  // 46144
    TALK_CID_SYLVANAS_YOU_HAVE_LOST             = 5,  // 46188
    TALK_CID_SYLVANAS_FRIVOLOUSLY               = 6,  // 46190
    TALK_CID_SYLVANAS_GILNEAS_WORTH             = 7,  // 46191
    TALK_CID_SYLVANAS_YOUR_DAUGHTER             = 8,  // 46194
    TALK_CID_SYLVANAS_NOTHING_YET               = 9,  // 46196
    TALK_CID_SYLVANAS_A_CHOICE                  = 10, // 46197
    TALK_CID_SYLVANAS_LIFE_OF_LORNA             = 11, // 46198
    TALK_CID_SYLVANAS_CHOOSE_WISELY             = 12, // 46199
    TALK_CID_SYLVANAS_BRING_HER                 = 13, // 46200
    TALK_CID_SYLVANAS_RELEASE_HER               = 14, // 46206
    TALK_CID_SYLVANAS_LEAVE_HERE                = 15, // 46208
    TALK_CID_SYLVANAS_LORDAERON_BELONGS         = 16, // 46209
    TALK_CID_SYLVANAS_VICTORIOUS                = 17, // 46211
    TALK_CID_SYLVANAS_DIES                      = 18, // 46212
    TALK_CID_SYLVANAS_ONLY_DARKNESS             = 19, // 46224
    TALK_CID_SYLVANAS_BRILLIANT_LIGHT           = 20, // 46225
    TALK_CID_SYLVANAS_VALKYR_FUTURE             = 21, // 46226
    TALK_CID_SYLVANAS_NEVER_STOP                = 22  // 46227
};

enum CitiesInDustActorTexts
{
    TALK_CID_CROWLEY_NOT_OVER                   = 0,  // 46189
    TALK_CID_CROWLEY_DIE_TRYING                 = 1,  // 46193
    TALK_CID_CROWLEY_LORNA                      = 2,  // 46195
    TALK_CID_CROWLEY_MAGGOT                     = 3,  // 46203
    TALK_CID_CROWLEY_RETREAT                    = 4,  // 46204
    TALK_CID_CROWLEY_FORGIVE_ME                 = 5,  // 46210
    TALK_CID_BLOODFANG_CANT_BE_SERIOUS          = 0,  // 46205
    TALK_CID_GODFREY_OLD_FRIEND                 = 0,  // 46202
    TALK_CID_GODFREY_OF_COURSE                  = 1,  // 46207
    TALK_CID_GODFREY_LONG_AGO                   = 2,  // 46214
    TALK_CID_GODFREY_BELONGS_TO_ME              = 3,  // 46215
    TALK_CID_GODFREY_JOIN_YOUR_MISTRESS         = 4,  // 46216
    TALK_CID_GODFREY_FALL_BACK                  = 5,  // 46217
    TALK_CID_GODFREY_QUIVER                     = 6,  // 46218
    TALK_CID_CROMUSH_WHAT_HAVE_YOU_DONE         = 0,  // 46213
    TALK_CID_CROMUSH_FIX_HER                    = 1,  // 46219
    TALK_CID_AGATHA_BOUND_TO_HER                = 0,  // 46220
    TALK_CID_ARTHURA_DESTROY_US                 = 0,  // 46221
    TALK_CID_ARTHURA_LET_IT_BE_DONE             = 1,  // 46223
    TALK_CID_DASCHLA_SACRED_DUTY                = 0   // 46222
};

enum CitiesInDustActorIndex
{
    CID_CROMUSH,
    CID_ARTHURA,
    CID_AGATHA,
    CID_DASCHLA,
    CID_CROWLEY,
    CID_BLOODFANG,
    CID_GODFREY,
    CID_WALDEN,
    CID_ASHBURY,
    CID_LORNA,
    CID_ACTOR_COUNT
};

static uint32 const CitiesInDustActorEntries[CID_ACTOR_COUNT] =
{
    NPC_CROMUSH_CITIES_IN_DUST, NPC_ARTHURA_CITIES_IN_DUST, NPC_AGATHA_CITIES_IN_DUST, NPC_DASCHLA_CITIES_IN_DUST,
    NPC_CROWLEY_CITIES_IN_DUST, NPC_BLOODFANG_CITIES_IN_DUST, NPC_GODFREY_CITIES_IN_DUST, NPC_WALDEN_CITIES_IN_DUST,
    NPC_ASHBURY_CITIES_IN_DUST, NPC_LORNA_CITIES_IN_DUST
};

// The march from the Forsaken Front across the Battlefront to the Greymane Wall. Nothing was sniffed: the nodes keep to the open
// ground between the catapults and Pyrewood, and the ground height under them is taken when the march starts. It ends where
// Sylvanas (46124) and Cromush (46125) stand after the quest.
// The nodes stay on the plateau (z 28-43, no slope over ~17 degrees between steps, every step clear of objects): the old line from
// (-500, 1385) by (-580, 1440) to (-640, 1500) ran along the escarpment above the Pyrewood basin, its steps alternately at the foot
// (z 21-23) and on top (z 29) of 60-degree faces. Legion's navmesh takes slopes up to 70 degrees as walkable and its coarse detail
// mesh lies up to 4 yd under those ridges, so the path went straight up and down them and she walked through the rock. The first
// node also passes north of the ditch at (-198, 1280).
static Position const CitiesInDustRoute[] =
{
    { -190.0f, 1300.0f, 43.0f },
    { -270.0f, 1298.0f, 42.0f },
    { -350.0f, 1300.0f, 41.0f },
    { -420.0f, 1340.0f, 38.0f },
    { -505.0f, 1380.0f, 32.0f },
    { -585.0f, 1415.0f, 29.0f },
    { -640.0f, 1470.0f, 28.0f },
    { -690.0f, 1540.0f, 28.0f },
    { -698.4f, 1546.6f, 28.1f }
};
static uint32 const CitiesInDustRouteSize = sizeof(CitiesInDustRoute) / sizeof(CitiesInDustRoute[0]);

static float const CitiesInDustMaxStep         = 25.0f;
static float const CitiesInDustStepLead        = 5.0f;
// The march waits for a player this far behind, and goes on once they are this close again
static float const CitiesInDustWaitDistance    = 35.0f;
static float const CitiesInDustResumeDistance  = 15.0f;
static float const CitiesInDustAbortDistance   = 150.0f;

// Spots at the Greymane Wall: the val'kyr hover around Sylvanas, Crowley and Bloodfang face her from the wall, Godfrey's men stand
// between them (Ashbury on his sniffed spot) and later run for Shadowfang Keep.
// Cromush keeps the spot of the Battlefront's Cromush (46125), who takes his place after the credit. The val'kyr hover 9-11 yd out,
// on her flanks and behind her to the north-east (ours): on spots 3-6 yd from her, the old ones, the move from the march formation
// (3 yd behind her) was a step or two, and Cromush and Daschla stood in a line behind her on the side the player comes from, so in
// game (2026-11-29) Sylvanas, Cromush and the val'kyr looked like they stood on one point. All are open, flat navmesh ground.
static Position const CitiesSylvanasFacingWall = { -698.4f, 1546.6f, 28.1f, float(M_PI) };
static Position const CitiesCromushSpot        = { -694.8f, 1545.6f, 28.1f };
static Position const CitiesArthuraSpot        = { -699.5f, 1556.0f, 28.1f };
static Position const CitiesAgathaSpot         = { -699.5f, 1537.0f, 28.1f };
static Position const CitiesDaschlaSpot        = { -690.0f, 1553.0f, 28.1f };
static Position const CitiesCrowleySpot        = { -722.0f, 1548.5f, 28.1f };
static Position const CitiesBloodfangSpot      = { -724.0f, 1542.0f, 28.1f };
static Position const CitiesGodfreySpot        = { -707.5f, 1550.5f, 28.1f };
static Position const CitiesWaldenSpot         = { -707.0f, 1541.5f, 28.1f };
static Position const CitiesAshburySpot        = { -708.249f, 1546.1f, 28.0089f };
static Position const CitiesLornaSpot          = { -718.0f, 1546.0f, 28.1f };
static Position const CitiesGilneasRetreat     = { -800.0f, 1546.0f, 28.0f };
static Position const CitiesShadowfangFlight   = { -640.0f, 1600.0f, 28.0f };
static float const CitiesValkyrHoverHeight     = 4.0f;

// Where Summon Crowley (85877), Summon Bloodfang (85878), Summon Godfrey (85925), Summon Walden (85926) and Summon Ashbury (85927)
// put them on MoP (its spell_target_position, beyond the Greymane Wall). Legion's SpellScript has no destination hook to keep such a
// summon on the ground, so they are summoned here directly, on the ground under these spots. From each of them the navmesh path to
// the actor's spot goes straight through the gate of the wall (checked with navpath against the server's mmaps, 2026-11-29).
static Position const CitiesCrowleyArrival     = { -760.0f, 1550.0f, 28.5f, 0.0f };
static Position const CitiesBloodfangArrival   = { -762.0f, 1541.0f, 28.5f, 0.0f };
static Position const CitiesGodfreyArrival     = { -809.41f, 1544.53f, 28.0109f, 6.19401f };
static Position const CitiesWaldenArrival      = { -775.669f, 1529.1f, 28.8968f, 1.77121f };
static Position const CitiesAshburyArrival     = { -805.0f, 1537.0f, 28.2f, 0.0f };

static Position CitiesGroundPos(Map* map, Position const& pos, float above = 0.0f)
{
    Position ground = pos;
    float z = map->GetHeight(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ() + 10.0f, false);
    if (z > INVALID_HEIGHT)
        ground.m_positionZ = z;
    ground.m_positionZ += above;
    return ground;
}

// Takes a creature out of Permanent Feign Death so it can be seen getting up: removing the aura (spell_creature_permanent_feign_death)
// clears the dead look and sets the react state again; it kneels, and the caller stands it up a moment later, which the client shows
// as rising.
static void BeginRisingFromFeignDeath(Creature* creature)
{
    creature->RemoveAurasDueToSpell(SPELL_PERMANENT_FEIGN_DEATH);
    creature->RemoveAurasByType(SPELL_AURA_FEIGN_DEATH);
    creature->RemoveFlag(OBJECT_FIELD_DYNAMIC_FLAGS, UNIT_DYNFLAG_DEAD);
    creature->RemoveFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_FEIGN_DEATH);
    creature->RemoveFlag(UNIT_FIELD_FLAGS_3, UNIT_FLAG3_FEIGN_DEATH);
    creature->ClearUnitState(UNIT_STATE_DIED);
    creature->SetReactState(REACT_PASSIVE);
    creature->SetStandState(UNIT_STAND_STATE_KNEEL);
}

// 85874 - Song of Sylvanas
// Her song carries her party across the Battlefront (health, speed and crit, a 150 yd friendly area aura). While the player walks in
// it, the Battlefront's fighting leaves them alone (ours): the march is a scripted walk that waits for the player, and every 7th
// Legion scout that pulled them broke it up. The aura stays with Sylvanas, so it ends by itself if the player falls behind or she
// goes. Only her own player and the actors of that player's scene get it, not other players passing by.
class spell_silverpine_song_of_sylvanas : public AuraScript
{
    PrepareAuraScript(spell_silverpine_song_of_sylvanas);

    bool CheckAreaTarget(Unit* target)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return false;

        if (target == caster)
            return true;

        TempSummon* summon = caster->ToTempSummon();
        if (!summon)
            return false;

        ObjectGuid const owner = summon->GetSummonerGUID();
        if (owner.IsEmpty())
            return false;

        if (target->GetGUID() == owner)
            return true;

        TempSummon* targetSummon = target->ToTempSummon();
        return targetSummon && targetSummon->GetSummonerGUID() == owner;
    }

    void OnApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
        {
            player->CombatStop();
            player->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
        }
    }

    void OnRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            player->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
    }

    // The song speeds her party, not herself (ours): on her own copy the +75% went onto her template run speed 1.14286 (Unit::UpdateSpeed
    // overrides the march's SetSpeed), so she marched at 14 yd/s, faster than her player under the same song (12.25). In game
    // (2026-11-29) her pace was too fast. Without it she marches at a player's run speed (the script sets it again once the song is
    // on) and her player, with the song, keeps up easily.
    void CalcSpeed(AuraEffect const* /*aurEff*/, float& amount, bool& /*canBeRecalculated*/)
    {
        if (Unit* owner = GetUnitOwner())
            if (owner->GetEntry() == NPC_SYLVANAS_CITIES_IN_DUST)
                amount = 0.0f;
    }

    void Register() override
    {
        DoEffectCalcAmount += AuraEffectCalcAmountFn(spell_silverpine_song_of_sylvanas::CalcSpeed, EFFECT_1, SPELL_AURA_MOD_INCREASE_SPEED);
        DoCheckAreaTarget += AuraCheckAreaTargetFn(spell_silverpine_song_of_sylvanas::CheckAreaTarget);
        OnEffectApply += AuraEffectApplyFn(spell_silverpine_song_of_sylvanas::OnApply, EFFECT_0, SPELL_AURA_MOD_INCREASE_HEALTH, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_silverpine_song_of_sylvanas::OnRemove, EFFECT_0, SPELL_AURA_MOD_INCREASE_HEALTH, AURA_EFFECT_HANDLE_REAL);
    }
};

// 85944 - Execution
// Godfrey's shot only fells Sylvanas: she lies dead until her val'kyr raise her, and plays on
class spell_silverpine_execution : public SpellScript
{
    PrepareSpellScript(spell_silverpine_execution);

    void HandleHit(SpellEffIndex effIndex)
    {
        Unit* target = GetHitUnit();
        if (!target || target->GetEntry() != NPC_SYLVANAS_CITIES_IN_DUST)
            return;

        PreventHitDefaultEffect(effIndex);
        target->CastSpell(target, SPELL_PERMANENT_FEIGN_DEATH, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_silverpine_execution::HandleHit, EFFECT_0, SPELL_EFFECT_INSTAKILL);
    }
};

// 85950 - Raise Forsaken (Cities in Dust)
// The val'kyr raise their own player's Sylvanas. The spell has no radius (Legion then searches the caster's whole visibility range)
// and no target conditions, so the target is picked here: the Sylvanas summoned by the same player, as group members' scenes play on
// the same spots.
class spell_silverpine_raise_forsaken_cities_in_dust : public SpellScript
{
    PrepareSpellScript(spell_silverpine_raise_forsaken_cities_in_dust);

    void SelectTargets(std::list<WorldObject*>& targets)
    {
        targets.clear();

        Unit* caster = GetCaster();
        TempSummon* summon = caster ? caster->ToTempSummon() : nullptr;
        Unit* owner = summon ? summon->GetSummoner() : nullptr;
        if (!owner)
            return;

        if (Creature* sylvanas = FindOwnSummon(owner, NPC_SYLVANAS_CITIES_IN_DUST, 200.0f))
            if (sylvanas->IsWithinDistInMap(caster, 30.0f))
                targets.push_back(sylvanas);
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_silverpine_raise_forsaken_cities_in_dust::SelectTargets, EFFECT_0, TARGET_UNIT_SRC_AREA_ENTRY);
    }
};

// 46026 - Lady Sylvanas Windrunner (Cities in Dust)
// Summoned by Summon Sylvanas (85864, a personal guardian of the player) when the player tells Sylvanas at the Forsaken Front that they
// are ready. Brings her Cromush and the three val'kyr (Silverpine Finale Master Summon Script, done directly), sings Song of Sylvanas
// and marches them with the player across the Battlefront to the Greymane Wall, and plays the finale of broadcast_text 46139-46227
// with the speakers of warcraft.wiki.gg: Crowley and Bloodfang come to parley, Godfrey brings Lorna and the worgen retreat, Godfrey
// shoots Sylvanas, fights Cromush and the val'kyr and flees for Shadowfang, and the val'kyr give their lives to raise her. The player
// is credited at the end. The actors are all the player's personal summons; the crowd of the Battlefront leaves the player alone
// meanwhile. The route, the spots, the timings and the played fight are ours (MoP's): nothing was sniffed.
struct npc_silverpine_sylvanas_cities_in_dust : public ScriptedAI
{
    npc_silverpine_sylvanas_cities_in_dust(Creature* creature) : ScriptedAI(creature), _routePoint(0), _startTries(0),
        _marching(false), _waiting(false), _credited(false), _ended(false) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (Player* player = summoner->ToPlayer())
            _playerGUID = player->GetGUID();

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetWalk(false);

        // Silverpine Finale Master Summon Script, done directly: the player summons Cromush and the val'kyr (personal guardians of
        // SummonProperties 3050). Summon Cromush works in 7.3.5 (area group 2715 = Silverpine and the Ruins of Gilneas; on MoP it was
        // an Icecrown group and the script summoned him itself): if it still gives no Cromush, he is summoned as the spell would.
        if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
        {
            for (uint32 spellId : { SPELL_SUMMON_ARTHURA_CITIES_IN_DUST, SPELL_SUMMON_AGATHA_CITIES_IN_DUST, SPELL_SUMMON_DASCHLA_CITIES_IN_DUST })
                player->CastSpell(player, spellId, true);

            if (!FindOwnSummon(player, NPC_CROMUSH_CITIES_IN_DUST, 200.0f))
                player->CastSpell(player, SPELL_SUMMON_CROMUSH_CITIES_IN_DUST, true);

            if (!FindOwnSummon(player, NPC_CROMUSH_CITIES_IN_DUST, 200.0f))
                player->SummonCreature(NPC_CROMUSH_CITIES_IN_DUST, player->GetNearPosition(2.0f, float(M_PI / 2)), TEMPSUMMON_MANUAL_DESPAWN, 0, 0,
                    player->GetGUID());
        }

        BuildRoute();
        _events.ScheduleEvent(EVENT_CITIES_START, 1500);
    }

    // A guardian evades back to its owner; she has nothing to fight, and stays on her march
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_ended)
            return;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld() || !player->IsAlive() || !me->IsWithinDistInMap(player, CitiesInDustAbortDistance)
            || (!_credited && player->GetQuestStatus(QUEST_CITIES_IN_DUST) != QUEST_STATUS_INCOMPLETE))
        {
            // Sylvanas at the Forsaken Front starts it again
            EndEvent(player);
            return;
        }

        _events.Update(diff);

        if (_marching)
            UpdateMarch(player);

        while (uint32 eventId = _events.ExecuteEvent())
        {
            if (eventId == EVENT_CITIES_START)
            {
                StartMarch(player);
                continue;
            }

            Creature* cromush = Actor(CID_CROMUSH);
            Creature* godfrey = Actor(CID_GODFREY);
            WorldObject* godfreyOrMe = godfrey ? static_cast<WorldObject*>(godfrey) : static_cast<WorldObject*>(me);
            ObjectGuid const playerGuid = player->GetGUID();

            uint32 next = 0;

            switch (eventId)
            {
                case EVENT_CITIES_SCENE:
                    // At the wall: Crowley and Bloodfang come out to parley
                    me->SetFacingTo(CitiesSylvanasFacingWall.GetOrientation());
                    SummonActor(player, CID_CROWLEY, CitiesCrowleyArrival);
                    SummonActor(player, CID_BLOODFANG, CitiesBloodfangArrival);
                    MoveActor(CID_CROWLEY, CitiesCrowleySpot);
                    MoveActor(CID_BLOODFANG, CitiesBloodfangSpot);
                    next = 8000;
                    break;
                case EVENT_CITIES_CROWLEY_ARRIVED:
                    EnsureArrived(CID_CROWLEY, CitiesCrowleySpot, me);
                    EnsureArrived(CID_BLOODFANG, CitiesBloodfangSpot, me);
                    // Her party is on its spots by now (ArriveAtWall sent them there 10 s ago)
                    EnsureArrived(CID_CROMUSH, CitiesCromushSpot);
                    EnsureArrived(CID_ARTHURA, CitiesArthuraSpot, nullptr, CitiesValkyrHoverHeight);
                    EnsureArrived(CID_AGATHA, CitiesAgathaSpot, nullptr, CitiesValkyrHoverHeight);
                    EnsureArrived(CID_DASCHLA, CitiesDaschlaSpot, nullptr, CitiesValkyrHoverHeight);
                    Talk(TALK_CID_SYLVANAS_YOU_HAVE_LOST, playerGuid);
                    next = 5000;
                    break;
                case 4:
                    ActorTalk(CID_CROWLEY, TALK_CID_CROWLEY_NOT_OVER, playerGuid);
                    next = 4000;
                    break;
                case 5:
                    Talk(TALK_CID_SYLVANAS_FRIVOLOUSLY, playerGuid);
                    next = 7000;
                    break;
                case 6:
                    Talk(TALK_CID_SYLVANAS_GILNEAS_WORTH, playerGuid);
                    next = 6000;
                    break;
                case 7:
                    ActorTalk(CID_CROWLEY, TALK_CID_CROWLEY_DIE_TRYING, playerGuid);
                    next = 4000;
                    break;
                case 8:
                    Talk(TALK_CID_SYLVANAS_YOUR_DAUGHTER, playerGuid);
                    next = 7000;
                    break;
                case 9:
                    ActorTalk(CID_CROWLEY, TALK_CID_CROWLEY_LORNA, playerGuid);
                    next = 4000;
                    break;
                case 10:
                    Talk(TALK_CID_SYLVANAS_NOTHING_YET, playerGuid);
                    next = 3000;
                    break;
                case 11:
                    Talk(TALK_CID_SYLVANAS_A_CHOICE, playerGuid);
                    next = 5000;
                    break;
                case 12:
                    Talk(TALK_CID_SYLVANAS_LIFE_OF_LORNA, playerGuid);
                    next = 5000;
                    break;
                case 13:
                    Talk(TALK_CID_SYLVANAS_CHOOSE_WISELY, playerGuid);
                    next = 6000;
                    break;
                case EVENT_CITIES_BRING_HER:
                {
                    // AICast Godfrey+ Summon and its Silverpine Finale Master Summon Script (Godfrey+), done directly. Godfrey carries
                    // Lorna, who has no summon spell, on his one seat (vehicle 1170).
                    Talk(TALK_CID_SYLVANAS_BRING_HER, playerGuid);
                    SummonActor(player, CID_GODFREY, CitiesGodfreyArrival);
                    SummonActor(player, CID_WALDEN, CitiesWaldenArrival);
                    SummonActor(player, CID_ASHBURY, CitiesAshburyArrival);
                    if (Creature* summonedGodfrey = Actor(CID_GODFREY))
                        if (TempSummon* lorna = player->SummonCreature(NPC_LORNA_CITIES_IN_DUST, summonedGodfrey->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN, 0, 0, playerGuid))
                        {
                            _actorGUIDs[CID_LORNA] = lorna->GetGUID();
                            lorna->EnterVehicle(summonedGodfrey, SEAT_GODFREY_LORNA);
                        }
                    MoveActor(CID_GODFREY, CitiesGodfreySpot);
                    MoveActor(CID_WALDEN, CitiesWaldenSpot);
                    MoveActor(CID_ASHBURY, CitiesAshburySpot);
                    next = 14000;
                    break;
                }
                case EVENT_CITIES_GODFREY_ARRIVED:
                {
                    Creature* crowley = Actor(CID_CROWLEY);
                    EnsureArrived(CID_GODFREY, CitiesGodfreySpot, crowley);
                    EnsureArrived(CID_WALDEN, CitiesWaldenSpot, crowley);
                    EnsureArrived(CID_ASHBURY, CitiesAshburySpot, crowley);
                    ActorTalk(CID_GODFREY, TALK_CID_GODFREY_OLD_FRIEND, playerGuid);
                    next = 3000;
                    break;
                }
                case 16:
                    ActorTalk(CID_CROWLEY, TALK_CID_CROWLEY_MAGGOT, playerGuid);
                    next = 4000;
                    break;
                case 17:
                    ActorTalk(CID_CROWLEY, TALK_CID_CROWLEY_RETREAT, playerGuid);
                    next = 6000;
                    break;
                case 18:
                    // Bloodfang will not have it and runs back to Gilneas
                    ActorTalk(CID_BLOODFANG, TALK_CID_BLOODFANG_CANT_BE_SERIOUS, playerGuid);
                    MoveActor(CID_BLOODFANG, CitiesGilneasRetreat);
                    DespawnActor(CID_BLOODFANG, 10000);
                    next = 4000;
                    break;
                case 19:
                    Talk(TALK_CID_SYLVANAS_RELEASE_HER, playerGuid);
                    next = 3000;
                    break;
                case 20:
                    ActorTalk(CID_GODFREY, TALK_CID_GODFREY_OF_COURSE, playerGuid);
                    if (Creature* lorna = Actor(CID_LORNA))
                    {
                        lorna->ExitVehicle();
                        MoveActor(CID_LORNA, CitiesLornaSpot);
                    }
                    next = 4000;
                    break;
                case 21:
                    Talk(TALK_CID_SYLVANAS_LEAVE_HERE, playerGuid);
                    next = 4000;
                    break;
                case 22:
                    Talk(TALK_CID_SYLVANAS_LORDAERON_BELONGS, playerGuid);
                    next = 4000;
                    break;
                case 23:
                    // Crowley takes his daughter home
                    ActorTalk(CID_CROWLEY, TALK_CID_CROWLEY_FORGIVE_ME, playerGuid);
                    MoveActor(CID_CROWLEY, CitiesGilneasRetreat);
                    MoveActor(CID_LORNA, CitiesGilneasRetreat);
                    DespawnActor(CID_CROWLEY, 12000);
                    DespawnActor(CID_LORNA, 12000);
                    next = 6000;
                    break;
                case 24:
                    // She turns to her army; behind her back Godfrey raises his rifle
                    me->SetFacingTo(0.0f);
                    Talk(TALK_CID_SYLVANAS_VICTORIOUS, playerGuid);
                    EnsureArrived(CID_GODFREY, CitiesGodfreySpot, me);
                    if (godfrey)
                        godfrey->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_READY_RIFLE);
                    next = 3000;
                    break;
                case EVENT_CITIES_EXECUTION:
                {
                    // The shot must not depend on his walk-in: a Godfrey who is gone is brought back on his spot, one who is not on it is
                    // put there, facing her. Execution has no spell visual in 7.3.5 (no SpellXSpellVisual row), so what the player sees of
                    // the shot is his rifle animation, with the rifle drawn (SummonActor).
                    if (!godfrey)
                    {
                        SummonActor(player, CID_GODFREY, CitiesGodfreySpot);
                        godfrey = Actor(CID_GODFREY);
                    }
                    EnsureArrived(CID_GODFREY, CitiesGodfreySpot, me);
                    if (godfrey)
                    {
                        godfrey->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_RIFLE);
                        godfrey->CastSpell(me, SPELL_EXECUTION, true);
                    }
                    // She falls even if the shot could not hit her
                    if (!me->HasAura(SPELL_PERMANENT_FEIGN_DEATH))
                        me->CastSpell(me, SPELL_PERMANENT_FEIGN_DEATH, true);
                    Talk(TALK_CID_SYLVANAS_DIES, playerGuid);
                    next = 3000;
                    break;
                }
                case 26:
                    if (cromush)
                        cromush->SetFacingToObject(godfreyOrMe);
                    ActorTalk(CID_CROMUSH, TALK_CID_CROMUSH_WHAT_HAVE_YOU_DONE, playerGuid);
                    next = 3000;
                    break;
                case 27:
                    ActorTalk(CID_GODFREY, TALK_CID_GODFREY_LONG_AGO, playerGuid);
                    next = 5000;
                    break;
                case 28:
                    ActorTalk(CID_GODFREY, TALK_CID_GODFREY_BELONGS_TO_ME, playerGuid);
                    next = 4000;
                    break;
                case EVENT_CITIES_FIGHT:
                    // The fight is played, not fought: the actors can't be hurt and the player stays out of it
                    ActorTalk(CID_GODFREY, TALK_CID_GODFREY_JOIN_YOUR_MISTRESS, playerGuid);
                    if (cromush)
                    {
                        cromush->SetFacingToObject(godfreyOrMe);
                        cromush->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_READY1H);
                    }
                    for (uint8 i : { CID_GODFREY, CID_WALDEN, CID_ASHBURY })
                        if (Creature* traitor = Actor(i))
                        {
                            if (cromush)
                                traitor->SetFacingToObject(cromush);
                            traitor->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, i == CID_GODFREY ? EMOTE_STATE_READY_RIFLE : EMOTE_STATE_READY1H);
                        }
                    for (uint8 i : { CID_ARTHURA, CID_AGATHA, CID_DASCHLA })
                        if (Creature* valkyr = Actor(i))
                            valkyr->CastSpell(valkyr, SPELL_SHIELD_OF_THE_VALKYR, true);
                    next = 2000;
                    break;
                case 30:
                case 31:
                case 32:
                    if (cromush)
                        cromush->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                    if (godfrey)
                        godfrey->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_RIFLE);
                    for (uint8 i : { CID_WALDEN, CID_ASHBURY })
                        if (Creature* traitor = Actor(i))
                            traitor->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                    next = 2000;
                    break;
                case EVENT_CITIES_FALL_BACK:
                    ActorTalk(CID_GODFREY, TALK_CID_GODFREY_FALL_BACK, playerGuid);
                    if (cromush)
                        cromush->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);
                    for (uint8 i : { CID_GODFREY, CID_WALDEN, CID_ASHBURY })
                    {
                        if (Creature* traitor = Actor(i))
                            traitor->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);
                        MoveActor(i, CitiesShadowfangFlight);
                    }
                    next = 3000;
                    break;
                case 34:
                    ActorTalk(CID_GODFREY, TALK_CID_GODFREY_QUIVER, playerGuid);
                    for (uint8 i : { CID_GODFREY, CID_WALDEN, CID_ASHBURY })
                        DespawnActor(i, 8000);
                    next = 4000;
                    break;
                case 35:
                    // Cromush kneels at her side
                    if (cromush)
                    {
                        cromush->SetFacingToObject(me);
                        cromush->SetStandState(UNIT_STAND_STATE_KNEEL);
                    }
                    ActorTalk(CID_CROMUSH, TALK_CID_CROMUSH_FIX_HER, playerGuid);
                    next = 4000;
                    break;
                case 36:
                    ActorTalk(CID_AGATHA, TALK_CID_AGATHA_BOUND_TO_HER, playerGuid);
                    next = 4000;
                    break;
                case 37:
                    ActorTalk(CID_ARTHURA, TALK_CID_ARTHURA_DESTROY_US, playerGuid);
                    next = 4000;
                    break;
                case 38:
                    ActorTalk(CID_DASCHLA, TALK_CID_DASCHLA_SACRED_DUTY, playerGuid);
                    next = 5000;
                    break;
                case 39:
                    ActorTalk(CID_ARTHURA, TALK_CID_ARTHURA_LET_IT_BE_DONE, playerGuid);
                    next = 2000;
                    break;
                case EVENT_CITIES_RAISE:
                    for (uint8 i : { CID_ARTHURA, CID_AGATHA, CID_DASCHLA })
                        if (Creature* valkyr = Actor(i))
                        {
                            valkyr->SetFacingToObject(me);
                            valkyr->CastSpell(valkyr, SPELL_RAISE_FORSAKEN_CITIES_IN_DUST, false);
                        }
                    next = 8000;
                    break;
                case EVENT_CITIES_SACRIFICE:
                    // The val'kyr give their lives for hers
                    for (uint8 i : { CID_ARTHURA, CID_AGATHA, CID_DASCHLA })
                        if (Creature* valkyr = Actor(i))
                        {
                            valkyr->Kill(valkyr, false);
                            valkyr->DespawnOrUnsummon(6000);
                        }
                    BeginRisingFromFeignDeath(me);
                    if (cromush)
                        cromush->SetStandState(UNIT_STAND_STATE_STAND);
                    next = 3000;
                    break;
                case 42:
                    me->SetStandState(UNIT_STAND_STATE_STAND);
                    me->SetFacingToObject(player);
                    Talk(TALK_CID_SYLVANAS_ONLY_DARKNESS, playerGuid);
                    next = 4000;
                    break;
                case 43:
                    Talk(TALK_CID_SYLVANAS_BRILLIANT_LIGHT, playerGuid);
                    next = 8000;
                    break;
                case 44:
                    Talk(TALK_CID_SYLVANAS_VALKYR_FUTURE, playerGuid);
                    next = 6000;
                    break;
                case 45:
                    Talk(TALK_CID_SYLVANAS_NEVER_STOP, playerGuid);
                    next = 4000;
                    break;
                case EVENT_CITIES_CREDIT:
                    // Cities in Dust (85952) targets her master, the player; the credit is given directly so it does not depend on the
                    // spell reaching them. Sylvanas and Cromush of the Battlefront (46124, 46125) take the actors'
                    // place (phase 198, ~100 ms after the credit); the actors leave at once, so they and the Battlefront's two are
                    // not seen on the same spots.
                    _credited = true;
                    player->KilledMonsterCredit(NPC_CITIES_IN_DUST_QUEST_CREDIT);
                    EndEvent(player);
                    return;
                default:
                    break;
            }

            if (next)
                _events.ScheduleEvent(eventId + 1, next);
        }
    }

private:
    Creature* Actor(uint8 index) const
    {
        return ObjectAccessor::GetCreature(*me, _actorGUIDs[index]);
    }

    void FindActor(Player* player, uint8 index)
    {
        if (Creature* actor = FindOwnSummon(player, CitiesInDustActorEntries[index], 200.0f))
            _actorGUIDs[index] = actor->GetGUID();
    }

    // Crowley, Bloodfang and Godfrey's men come from beyond the wall, personal to the player
    void SummonActor(Player* player, uint8 index, Position const& arrival)
    {
        if (Creature* old = Actor(index))
            old->DespawnOrUnsummon();

        Position const ground = CitiesGroundPos(me->GetMap(), arrival);
        if (TempSummon* actor = player->SummonCreature(CitiesInDustActorEntries[index], ground, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, player->GetGUID()))
        {
            _actorGUIDs[index] = actor->GetGUID();

            // Godfrey holds Lorna at gunpoint and shoots Sylvanas: his rifle (creature_equip_template 46028, item 52052 in the ranged
            // slot) is drawn. With the melee sheath every creature gets (Creature::Create), his rifle animations played empty-handed.
            if (index == CID_GODFREY)
                actor->SetSheath(SHEATH_STATE_RANGED);
        }
    }

    void ActorTalk(uint8 index, uint8 textId, ObjectGuid const& playerGuid)
    {
        if (Creature* actor = Actor(index))
            if (actor->IsAIEnabled)
                actor->AI()->Talk(textId, playerGuid);
    }

    void MoveActor(uint8 index, Position const& pos)
    {
        if (Creature* actor = Actor(index))
        {
            actor->SetWalk(false);
            actor->GetMotionMaster()->Clear(false);
            actor->GetMotionMaster()->MovePoint(POINT_CITIES_SPOT, CitiesGroundPos(me->GetMap(), pos), true);
        }
    }

    // Whoever is not on their spot when the scene needs them is put there (a passenger, Lorna on Godfrey, goes along with the
    // vehicle), facing faceTo if given. The walk-ins are complete navmesh paths through the gate (Godfrey's is 102 yd, ~13 s); this is
    // the fallback.
    // A teleport across a cell boundary only moves the creature at the end of the map update (Map::CreatureRelocation queues it), so
    // nothing may launch a spline on it in the same tick: SetFacingTo starts one at its old spot, and the spline puts the creature
    // back there. Godfrey and Ashbury, frozen beyond the wall (see the actor), were teleported here and turned to Crowley in the same
    // tick, so they went straight back behind the wall and Godfrey shot from there, unseen. The facing now goes into the teleport.
    // StopMoving ends the spline the client is playing (DisableSpline only stops it on the server).
    void EnsureArrived(uint8 index, Position const& spot, WorldObject* faceTo = nullptr, float above = 0.0f)
    {
        Creature* actor = Actor(index);
        if (!actor)
            return;

        Position const ground = CitiesGroundPos(me->GetMap(), spot, above);
        if (actor->GetExactDist2d(ground.GetPositionX(), ground.GetPositionY()) <= 4.0f)
        {
            if (faceTo)
                actor->SetFacingToObject(faceTo);
            return;
        }

        float const facing = faceTo ? ground.GetAngle(faceTo->GetPositionX(), faceTo->GetPositionY()) : actor->GetOrientation();
        actor->GetMotionMaster()->Clear(false);
        actor->StopMoving();
        actor->NearTeleportTo(ground.GetPositionX(), ground.GetPositionY(), ground.GetPositionZ(), facing);
    }

    void DespawnActor(uint8 index, uint32 delay)
    {
        if (Creature* actor = Actor(index))
            actor->DespawnOrUnsummon(delay);
    }

    // Splits the route into short steps, so that each one finds a ground path, at the ground height under it
    void BuildRoute()
    {
        _route.clear();
        _routeNodes.clear();

        Position from = me->GetPosition();
        for (uint8 node = 0; node < CitiesInDustRouteSize; ++node)
        {
            Position const& to = CitiesInDustRoute[node];
            float dist = from.GetExactDist2d(to.GetPositionX(), to.GetPositionY());
            uint32 steps = std::max<uint32>(1, uint32(std::ceil(dist / CitiesInDustMaxStep)));
            for (uint32 i = 1; i <= steps; ++i)
            {
                float t = float(i) / float(steps);
                Position step(from.GetPositionX() + (to.GetPositionX() - from.GetPositionX()) * t,
                    from.GetPositionY() + (to.GetPositionY() - from.GetPositionY()) * t,
                    from.GetPositionZ() + (to.GetPositionZ() - from.GetPositionZ()) * t);
                _route.push_back(CitiesGroundPos(me->GetMap(), step));
                _routeNodes.push_back(node);
            }
            from = to;
        }
    }

    void StartMarch(Player* player)
    {
        for (uint8 i : { CID_CROMUSH, CID_ARTHURA, CID_AGATHA, CID_DASCHLA })
            FindActor(player, i);

        if (!Actor(CID_CROMUSH) || !Actor(CID_ARTHURA) || !Actor(CID_AGATHA) || !Actor(CID_DASCHLA))
        {
            if (++_startTries < 5)
                _events.ScheduleEvent(EVENT_CITIES_START, 1000);
            else
            {
                TC_LOG_ERROR("scripts", "npc_silverpine_sylvanas_cities_in_dust: player %u has no Cromush or val'kyr, Cities in Dust ends",
                    player->GetGUIDLow());
                EndEvent(player);
            }
            return;
        }

        // Her army marches with her (her followers are not her guardians: they run when she runs, ab2601de)
        float const angles[] = { float(M_PI * 3 / 4), float(M_PI / 2), float(M_PI * 3 / 2), float(M_PI) };
        uint8 const followers[] = { CID_CROMUSH, CID_ARTHURA, CID_AGATHA, CID_DASCHLA };
        for (uint8 i = 0; i < 4; ++i)
            if (Creature* follower = Actor(followers[i]))
            {
                follower->GetMotionMaster()->Clear(false);
                follower->GetMotionMaster()->MoveFollow(me, 3.0f, angles[i]);
            }

        // She marches at a player's run speed (her template's 1.14286 outran a player on foot, so the march stopped and started
        // every 15-20 s). Song of Sylvanas speeds her party only (spell_silverpine_song_of_sylvanas); the rate is set after the
        // cast, as applying the aura recalculates her speed from her template (Unit::UpdateSpeed)
        DoCast(me, SPELL_SONG_OF_SYLVANAS, true);
        me->SetSpeed(MOVE_RUN, 1.0f);
        Talk(TALK_CID_SYLVANAS_ONWARD, player->GetGUID());

        _marching = true;
        MoveTo(0);
    }

    // Each step is a pathed move, started before the previous one ends; the march waits for a player left behind
    void UpdateMarch(Player* player)
    {
        float const playerDist = me->GetExactDist2d(player);
        if (_waiting)
        {
            if (playerDist < CitiesInDustResumeDistance)
            {
                _waiting = false;
                MoveTo(_routePoint);
            }
            return;
        }

        if (playerDist > CitiesInDustWaitDistance)
        {
            _waiting = true;
            me->GetMotionMaster()->Clear(false);
            me->StopMoving();
            return;
        }

        bool const lastPoint = _routePoint + 1 >= _route.size();
        float const dist = me->GetExactDist2d(_route[_routePoint].GetPositionX(), _route[_routePoint].GetPositionY());
        bool const moving = me->GetMotionMaster()->GetCurrentMovementGeneratorType() == POINT_MOTION_TYPE;

        if (lastPoint)
        {
            if (!moving)
                ArriveAtWall();
        }
        else if (dist < CitiesInDustStepLead || !moving)
            MoveTo(_routePoint + 1);
    }

    void MoveTo(uint32 routePoint)
    {
        if (routePoint > 0 && routePoint != _routePoint && _routeNodes[routePoint] != _routeNodes[routePoint - 1])
            NodeReached(_routeNodes[routePoint - 1]);

        _routePoint = routePoint;
        me->GetMotionMaster()->MovePoint(POINT_CITIES_ROUTE + _routePoint, _route[_routePoint], true);
    }

    // Her demands across the Battlefront
    void NodeReached(uint8 node)
    {
        switch (node)
        {
            case 2: Talk(TALK_CID_SYLVANAS_CITIES_IN_DUST, _playerGUID); break;
            case 3: Talk(TALK_CID_SYLVANAS_SURRENDER, _playerGUID); break;
            case 4: Talk(TALK_CID_SYLVANAS_SCURRY, _playerGUID); break;
            case 5: Talk(TALK_CID_SYLVANAS_GREYMANE_WALL, _playerGUID); break;
            default: break;
        }
    }

    void ArriveAtWall()
    {
        _marching = false;
        me->RemoveAurasDueToSpell(SPELL_SONG_OF_SYLVANAS);

        // Her party leaves its march formation for its spots around her, facing the wall with her
        MoveToSpot(CID_CROMUSH, CitiesCromushSpot, 0.0f, true);
        MoveToSpot(CID_ARTHURA, CitiesArthuraSpot, CitiesValkyrHoverHeight, false);
        MoveToSpot(CID_AGATHA, CitiesAgathaSpot, CitiesValkyrHoverHeight, false);
        MoveToSpot(CID_DASCHLA, CitiesDaschlaSpot, CitiesValkyrHoverHeight, false);

        _events.ScheduleEvent(EVENT_CITIES_SCENE, 2000);
    }

    // Ends the follow first (Clear), so nothing of the march is left on the motion master
    void MoveToSpot(uint8 index, Position const& spot, float above, bool generatePath)
    {
        Creature* actor = Actor(index);
        if (!actor)
            return;

        Position const pos = CitiesGroundPos(me->GetMap(), spot, above);
        actor->SetWalk(false);
        actor->GetMotionMaster()->Clear(false);
        actor->GetMotionMaster()->MovePointWithRot(POINT_CITIES_SPOT, pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(),
            CitiesSylvanasFacingWall.GetOrientation(), generatePath);
    }

    void EndEvent(Player* player)
    {
        _ended = true;
        _marching = false;
        _events.Reset();

        if (player)
        {
            for (uint32 spellId : { SPELL_SUMMON_SYLVANAS_CITIES_IN_DUST, SPELL_SUMMON_CROMUSH_CITIES_IN_DUST, SPELL_SUMMON_ARTHURA_CITIES_IN_DUST,
                SPELL_SUMMON_AGATHA_CITIES_IN_DUST, SPELL_SUMMON_DASCHLA_CITIES_IN_DUST })
                player->RemoveAurasDueToSpell(spellId);
        }

        for (ObjectGuid const& guid : _actorGUIDs)
            if (Creature* actor = ObjectAccessor::GetCreature(*me, guid))
                actor->DespawnOrUnsummon();
        me->DespawnOrUnsummon();
    }

    EventMap _events;
    ObjectGuid _playerGUID;
    ObjectGuid _actorGUIDs[CID_ACTOR_COUNT];
    std::vector<Position> _route;
    std::vector<uint8> _routeNodes;
    uint32 _routePoint;
    uint32 _startTries;
    bool _marching;
    bool _waiting;
    bool _credited;
    bool _ended;
};

// 46027 - Commander Lorna Crowley, 46028 - Lord Godfrey, 46029 - Lord Walden, 46030 - Baron Ashbury, 46031 - High Warlord Cromush,
// 46032 - Arthura, 46033 - Daschla, 46034 - Agatha, 46035 - Packleader Ivar Bloodfang, 46036 - Lord Darius Crowley
// The other actors of Cities in Dust, played by Sylvanas; they leave with her (or when their player is gone)
struct npc_silverpine_cities_in_dust_actor : public ScriptedAI
{
    npc_silverpine_cities_in_dust_actor(Creature* creature) : ScriptedAI(creature), _checkTimer(3000) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _summonerGUID = summoner->GetGUID();

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);

        // A map updates only the cells within a player's visibility range (90 yd on continents, Map::VisitNearbyCellsOf with
        // GetGridActivationRange). Godfrey with Lorna (-809) and Ashbury (-805) come out 107-111 yd behind the wall from Sylvanas,
        // beyond the cells a player at the scene keeps going: they stood frozen there, Lorna never boarded Godfrey, and they only came
        // in when EnsureArrived teleported them (on MoP too: "two of the three traitors never arrived"; their paths are fine). Each
        // actor keeps its own cells going while it plays; it leaves with the scene.
        me->setActive(true);

        if (me->GetEntry() == NPC_ARTHURA_CITIES_IN_DUST || me->GetEntry() == NPC_DASCHLA_CITIES_IN_DUST || me->GetEntry() == NPC_AGATHA_CITIES_IN_DUST)
        {
            me->SetCanFly(true);
            me->SetDisableGravity(true);
        }
    }

    // Sylvanas moves them; a guardian's evade would send it back to the player
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 1000;

        Player* player = ObjectAccessor::GetPlayer(*me, _summonerGUID);
        if (!player || !FindOwnSummon(player, NPC_SYLVANAS_CITIES_IN_DUST, 200.0f))
            me->DespawnOrUnsummon();
    }

private:
    ObjectGuid _summonerGUID;
    uint32 _checkTimer;
};

// 45617 - Lady Sylvanas Windrunner (the Forsaken Front, after Rise, Godfrey)
// Gives Taking the Battlefront and Cities in Dust; told that the player is ready (gossip menu 11823, while Cities in Dust is in
// progress), she summons her march across the Battlefront (Summon Sylvanas). Choosing it again after the march was cut short starts
// it again.
struct npc_silverpine_sylvanas_forsaken_front_finale : public ScriptedAI
{
    npc_silverpine_sylvanas_forsaken_front_finale(Creature* creature) : ScriptedAI(creature) { }

    void sGossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
    {
        if (menuId != GOSSIP_MENU_SYLVANAS_FORSAKEN_FRONT)
            return;

        player->PlayerTalkClass->SendCloseGossip();

        if (player->GetQuestStatus(QUEST_CITIES_IN_DUST) != QUEST_STATUS_INCOMPLETE || !player->IsAlive() || player->GetVehicle())
            return;

        if (!FindOwnSummon(player, NPC_SYLVANAS_CITIES_IN_DUST, 200.0f))
            player->CastSpell(player, SPELL_SUMMON_SYLVANAS_CITIES_IN_DUST, true);
    }
};

void AddSC_silverpine_battlefront()
{
    RegisterAuraScript(spell_silverpine_battlefront_summon_master_aura);
    RegisterAuraScript(spell_silverpine_song_of_sylvanas);
    RegisterSpellScript(spell_silverpine_execution);
    RegisterSpellScript(spell_silverpine_raise_forsaken_cities_in_dust);
    RegisterCreatureAI(npc_silverpine_sylvanas_cities_in_dust);
    RegisterCreatureAI(npc_silverpine_cities_in_dust_actor);
    RegisterCreatureAI(npc_silverpine_sylvanas_forsaken_front_finale);
}
