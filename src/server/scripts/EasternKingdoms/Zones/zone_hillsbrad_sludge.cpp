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

// Hillsbrad Foothills: the Sludge Fields (camera tour, companions).
//
// No One Here Gets Out Alive (28192)   the camera tour of the Sludge Fields
// Freedom for Lydon (28209)            Lydon and Johnny Awesome go with the player, up to Stillwater's head
//
// Sourced: the spells (7.3.5 DB2 = 5.4.8: the camera summon, its ride aura with phase 326, the end spell with QUEST_COMPLETE; the
// controller aura and the two summon spells), the camera start (spell_target_position of 89144 in TDB 4.4.2), the line
// (BroadcastText 48139), who goes with the player and until when (warcraft.wiki.gg, Wowhead comments).
// Ours (as on MoP, where the user played them): the camera path and timings, the replay when the tour was interrupted, the
// companions' quest bounds, their 5 s check and their follow spots. Legion's own SmartAI keeps everything else of the Sludge
// Fields (Burnside, Stillwater's sentence and fight, the companions' spells and scene parts, Johnny at Twinkles' grave).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "SpellMgr.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "WorldSession.h"
#include "PetDefines.h"
#include "zone_hillsbrad_scene.h"

/*######
## No One Here Gets Out Alive (28192)
######*/

enum NoOneHereGetsOutAlive
{
    QUEST_NO_ONE_HERE_GETS_OUT_ALIVE            = 28192,

    NPC_SLUDGE_FIELDS_CAMERA                    = 47928,

    SPELL_SUMMON_SLUDGE_FIELDS_CAMERA           = 89144,
    SPELL_TELEPORT_TO_SLUDGE_FIELDS_LAB         = 89148,

    TALK_SLUDGE_CAMERA_TROUBLE                  = 0,    // 48139, boss whisper to the rider

    POINT_SLUDGE_RISE                           = 1,
    POINT_SLUDGE_TOUR                           = 2,

    EVENT_SLUDGE_TOUR                           = EVENT_SCENE_FIRST,
    EVENT_SLUDGE_END
};

// 47781 - Warden Stillwater (the camp's, phase 5001)
// Accepting No One Here Gets Out Alive starts the camera tour (Summon Sludge Fields Camera, cast on the player); talking to him
// with the quest still open and no camera replays it.
struct npc_hillsbrad_warden_stillwater_sludge : public ScriptedAI
{
    explicit npc_hillsbrad_warden_stillwater_sludge(Creature* creature) : ScriptedAI(creature) { }

    void sQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_NO_ONE_HERE_GETS_OUT_ALIVE)
            StartScene(player, QUEST_NO_ONE_HERE_GETS_OUT_ALIVE, NPC_SLUDGE_FIELDS_CAMERA, SPELL_SUMMON_SLUDGE_FIELDS_CAMERA);
    }
};

class npc_hillsbrad_warden_stillwater_sludge_script : public CreatureScript
{
public:
    npc_hillsbrad_warden_stillwater_sludge_script() : CreatureScript("npc_hillsbrad_warden_stillwater_sludge") { }

    bool OnGossipHello(Player* player, Creature* /*creature*/) override
    {
        return ReplayScene(player, QUEST_NO_ONE_HERE_GETS_OUT_ALIVE, NPC_SLUDGE_FIELDS_CAMERA, SPELL_SUMMON_SLUDGE_FIELDS_CAMERA);
    }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_hillsbrad_warden_stillwater_sludge(creature);
    }
};

// 47928 - Sludge Fields Camera
// Summoned in front of Stillwater (spell_target_position of 89144) with the player in it and phase 326 (Sludge Field Camera).
// "There's trouble at the Sludge Fields...", then the camera flies once around the fields, over the infected laborers and the
// guards' barricades, and comes back to Stillwater; Teleport to Sludge Fields Lab sets the player down in front of him and
// completes the quest. The path is MoP's: the camera rises at once (the summon spot is on the ground, a little below the ground
// around it, so the view started under it), then flies one curve round the fields and back, 9 yd or more above the ground and
// the silos (checked against the extracted maps and vmaps on MoP; the terrain is the same), arriving facing Stillwater.
struct npc_hillsbrad_sludge_fields_camera : public npc_hillsbrad_scene_camera
{
    explicit npc_hillsbrad_sludge_fields_camera(Creature* creature) :
        npc_hillsbrad_scene_camera(creature, QUEST_NO_ONE_HERE_GETS_OUT_ALIVE, SPELL_TELEPORT_TO_SLUDGE_FIELDS_LAB, 1.5f) { }

    void IsSummonedBy(Unit* summoner) override
    {
        npc_hillsbrad_scene_camera::IsSummonedBy(summoner);

        // 7 yd up, leaning towards the fields, as the player is seated
        FlyPath(POINT_SLUDGE_RISE, { { -500.35f, 82.8f, 63.0f } });
    }

    void Start(Player* /*player*/) override
    {
        SceneTalk(me, TALK_SLUDGE_CAMERA_TROUBLE);
        _events.ScheduleEvent(EVENT_SLUDGE_TOUR, 3s);
    }

    void SceneEvent(uint32 eventId, Player* /*player*/) override
    {
        switch (eventId)
        {
            case EVENT_SLUDGE_TOUR:
                // Corners the curve rounds off; it ends on Stillwater's spot
                FlyCurve(POINT_SLUDGE_TOUR,
                {
                    { -495.0f,   60.0f,  72.0f },
                    { -475.0f,   10.0f,  89.0f },
                    { -462.0f,  -50.0f,  94.0f },
                    { -444.0f, -112.0f, 101.0f },
                    { -503.0f, -152.0f,  97.0f },
                    { -568.0f,  -84.0f,  93.0f },
                    { -564.0f,   22.0f,  82.0f },
                    { -530.0f,   30.0f,  76.0f },
                    { -508.0f,   45.0f,  69.0f },
                    { -503.0f,   68.0f,  64.0f }
                }, 6.0f);
                break;
            case EVENT_SLUDGE_END:
                Finish();
                break;
            default:
                break;
        }
    }

    void Arrived(uint32 pointId, Player* /*player*/) override
    {
        if (pointId != POINT_SLUDGE_TOUR)
            return;

        // Stillwater's spot: the curve arrives within a few degrees of facing him
        FaceTo(-500.719f, 90.8021f);
        _events.ScheduleEvent(EVENT_SLUDGE_END, 3s);
    }
};

/*######
## Lydon and Johnny Awesome go with the player (Freedom for Lydon to A Blight Upon the Land)
######*/

enum SludgeFieldsCompanions
{
    QUEST_FREEDOM_FOR_LYDON                     = 28209,
    QUEST_PROTOCOL                              = 28230,
    QUEST_DO_IT_FOR_TWINKLES                    = 28231,
    QUEST_A_BLIGHT_UPON_THE_LAND                = 28237,

    NPC_MASTER_APOTHECARY_LYDON                 = 48020,
    NPC_JOHNNY_AWESOME                          = 48021,

    SPELL_SLUDGE_FIELD_SUMMON_CONTROLLER        = 89292,
    SPELL_SUMMON_LYDON                          = 89295,
    SPELL_SUMMON_JOHNNY                         = 89296,

    // Johnny Awesome 48021
    TALK_JOHNNY_TAKE_ME_WITH_YOU                = 0,    // 48285

    SLUDGE_FIELDS_COMPANION_COUNT               = 2
};

static uint32 const SludgeFieldsCompanionEntries[SLUDGE_FIELDS_COMPANION_COUNT] = { NPC_MASTER_APOTHECARY_LYDON, NPC_JOHNNY_AWESOME };
static uint32 const SludgeFieldsCompanionSummonSpells[SLUDGE_FIELDS_COMPANION_COUNT] = { SPELL_SUMMON_LYDON, SPELL_SUMMON_JOHNNY };

// Their follow spots, behind the player on the left (Lydon) and on the right (Johnny), 2.5 yd out (ours). Unit::SetMinion would
// spread a player's guardians, but it returns before that for a minion with a summoner GUID (Unit.cpp: GetSummonedByGUID), which
// these spell summons have, so both kept the default angle and distance and stood on one spot.
static float const SludgeFieldsCompanionFollowAngles[SLUDGE_FIELDS_COMPANION_COUNT] = { float(M_PI * 3 / 4), float(M_PI * 5 / 4) };
float const SludgeFieldsCompanionFollowDistance = 2.5f;

// How far a companion may be left behind before it is replaced by one at the player's side (ours, as Silverpine's Battlefront)
float const SludgeFieldsCompanionRange = 100.0f;

// A companion standing on a spot of its own (Stillwater's sentence walks both to a spot before him) follows the player again once
// the player is this far away and it is out of combat (ours)
float const SludgeFieldsCompanionRefollowRange = 30.0f;

// Both go with the player from Freedom for Lydon until A Blight Upon the Land is turned in. Lydon leaves once Stillwater's head
// is taken (the quest complete): then the lab Lydon 47900 (phase 5003) waits by Stillwater's spot to take it (Wowhead comment on
// 47900: "The other follows you around and does the fighting. Then this one reappears again after Stillwater is killed"). Do it
// for Twinkles runs beside that chain and only the companion Johnny ends it (both TDBs, Wowhead), and the farm's Johnny 47869
// still offers it after A Blight Upon the Land: Johnny also stays while it is in the log, whichever order the two are done in
// (ours, as MoP).
static bool WantsSludgeFieldsCompanion(Player* player, uint32 entry)
{
    if (player->GetQuestStatus(QUEST_FREEDOM_FOR_LYDON) == QUEST_STATUS_REWARDED)
    {
        QuestStatus blight = player->GetQuestStatus(QUEST_A_BLIGHT_UPON_THE_LAND);
        if (blight != QUEST_STATUS_REWARDED && (entry != NPC_MASTER_APOTHECARY_LYDON || blight != QUEST_STATUS_COMPLETE))
            return true;
    }

    if (entry != NPC_JOHNNY_AWESOME)
        return false;

    QuestStatus twinkles = player->GetQuestStatus(QUEST_DO_IT_FOR_TWINKLES);
    return twinkles == QUEST_STATUS_INCOMPLETE || twinkles == QUEST_STATUS_COMPLETE;
}

// Whether one of the controller's spell_area rows still gives it to the player where they are
static bool IsSludgeFieldsControllerStillGiven(Player* player)
{
    uint32 zone = 0, area = 0;
    player->GetZoneAndAreaId(zone, area);

    SpellAreaMapBounds bounds = sSpellMgr->GetSpellAreaMapBounds(SPELL_SLUDGE_FIELD_SUMMON_CONTROLLER);
    for (SpellAreaMap::const_iterator itr = bounds.first; itr != bounds.second; ++itr)
        if (itr->second.IsFitToRequirements(player, zone, area))
            return true;
    return false;
}

// The player's living companion of an entry within range (Unit::GetSummonList holds every TempSummon of the player, whatever
// the map removes later)
static Creature* GetSludgeFieldsCompanion(Player* player, uint32 entry)
{
    for (ObjectGuid const& guid : *player->GetSummonList(entry))
        if (Creature* companion = ObjectAccessor::GetCreature(*player, guid))
            if (companion->IsAlive() && companion->IsWithinDistInMap(player, SludgeFieldsCompanionRange))
                return companion;
    return nullptr;
}

static void DismissSludgeFieldsCompanion(Unit* owner, uint8 index)
{
    // the summon spells also leave a hidden, permanent dummy aura on the player (effect 1): it goes with the companion
    owner->RemoveAurasDueToSpell(SludgeFieldsCompanionSummonSpells[index]);

    std::list<Creature*> companions;
    for (ObjectGuid const& guid : *owner->GetSummonList(SludgeFieldsCompanionEntries[index]))
        if (Creature* companion = ObjectAccessor::GetCreature(*owner, guid))
            companions.push_back(companion);

    for (Creature* companion : companions)
        companion->DespawnOrUnsummon();
}

static void DismissSludgeFieldsCompanions(Unit* owner)
{
    for (uint8 i = 0; i < SLUDGE_FIELDS_COMPANION_COUNT; ++i)
        DismissSludgeFieldsCompanion(owner, i);
}

// One of each that the player's quests call for, the player's own: a companion that is dead or was left far behind is
// replaced (after a login, a death, a flight or a teleport the player has none), one that is no longer called for leaves, one
// left standing on a spot follows again. greeted: the controller's first effect, whose amount records that Johnny has begged to
// be taken along (once per aura, said only before Protocol is taken: right after Freedom for Lydon is turned in)
static void SummonSludgeFieldsCompanions(Player* player, AuraEffect* greeted)
{
    if (!player->IsInWorld() || !player->IsAlive() || player->isInFlight() || player->GetVehicle())
        return;

    for (uint8 i = 0; i < SLUDGE_FIELDS_COMPANION_COUNT; ++i)
    {
        if (!WantsSludgeFieldsCompanion(player, SludgeFieldsCompanionEntries[i]))
        {
            DismissSludgeFieldsCompanion(player, i);
            continue;
        }

        bool found = false;
        std::list<Creature*> stale;
        for (ObjectGuid const& guid : *player->GetSummonList(SludgeFieldsCompanionEntries[i]))
        {
            if (Creature* companion = ObjectAccessor::GetCreature(*player, guid))
            {
                if (!found && companion->IsAlive() && companion->IsWithinDistInMap(player, SludgeFieldsCompanionRange))
                {
                    found = true;

                    // Legion's SmartAI walks them to Stillwater for his sentence (48020/48021 id 5) and nothing but an evade
                    // brings them back: one left there out of combat follows again once the player has walked away
                    if (!companion->isInCombat() && companion->GetMotionMaster()->GetCurrentMovementGeneratorType() == IDLE_MOTION_TYPE
                        && !companion->IsWithinDistInMap(player, SludgeFieldsCompanionRefollowRange))
                        companion->GetMotionMaster()->MoveFollow(player, companion->GetFollowDistance(), companion->GetFollowAngle());
                }
                else
                    stale.push_back(companion);
            }
        }

        for (Creature* companion : stale)
            companion->DespawnOrUnsummon();

        if (found)
            continue;

        player->CastSpell(player, SludgeFieldsCompanionSummonSpells[i], true);

        Creature* companion = GetSludgeFieldsCompanion(player, SludgeFieldsCompanionEntries[i]);
        if (!companion)
        {
            TC_LOG_ERROR("scripts", "spell_hillsbrad_sludge_field_summon_controller: %s got no companion %u from spell %u",
                player->GetName(), SludgeFieldsCompanionEntries[i], SludgeFieldsCompanionSummonSpells[i]);
            continue;
        }

        // Guardian::InitStats makes them aggressive: they would charge every risen laborer in the fields. They defend
        // themselves and the player instead (MoP: defensive on summon). Their SmartAI does not change it.
        companion->SetReactState(REACT_DEFENSIVE);

        companion->SetFollowAngle(SludgeFieldsCompanionFollowAngles[i]);
        companion->SetFollowDistance(SludgeFieldsCompanionFollowDistance);

        // The two summon spells share one destination: put the new one on its follow spot
        if (!companion->isInCombat())
        {
            float x, y, z;
            player->GetClosePoint(x, y, z, companion->GetObjectSize(), companion->GetFollowDistance(), companion->GetFollowAngle());
            companion->NearTeleportTo(x, y, z, player->GetOrientation());
            companion->GetMotionMaster()->Clear(false);
            companion->GetMotionMaster()->MoveFollow(player, companion->GetFollowDistance(), companion->GetFollowAngle());
        }

        // "You're not leaving me to rot in this place! Take me with you!" (warcraft.wiki.gg, Freedom for Lydon), to the player
        // alone and once (Legion's 48021 id 0 said it to everyone around on every new Johnny)
        if (SludgeFieldsCompanionEntries[i] == NPC_JOHNNY_AWESOME && greeted && !greeted->GetAmount()
            && player->GetQuestStatus(QUEST_PROTOCOL) == QUEST_STATUS_NONE)
        {
            greeted->SetAmount(1);
            TalkToPlayer(companion, TALK_JOHNNY_TAKE_ME_WITH_YOU, player);
        }
    }
}

// 89292 - Sludge Field Summon Controller
// spell_area gives it in the Sludge Fields (its own area group 2831 = area 286) from Freedom for Lydon until A Blight Upon the
// Land is turned in, and while Do it for Twinkles is in the log. Summon Lydon and Summon Johnny (89295, 89296: guardians of
// SummonProperties 3045, without the personal-spawn flag, so other players see them too) are cast when the aura comes and
// whenever one of them is missing (after a login, a death, a flight or a teleport) or left far behind; each leaves when the
// player's quests no longer call for it, and both leave with the aura. Lydon/Johnny Broadcast (89293, the periodic trigger every
// 60 s) has no known effect: the aura checks every 5 s instead (ours, as Silverpine's Battlefront Summon Master Aura). Spell_area
// auras are not saved (Aura::CanBeSaved), so a login or a re-entry gives a new aura and the check finds the old companions gone or
// still there.
class spell_hillsbrad_sludge_field_summon_controller : public AuraScript
{
    PrepareAuraScript(spell_hillsbrad_sludge_field_summon_controller);

    bool Validate(SpellInfo const* /*spellInfo*/) override
    {
        return ValidateSpellInfo({ SPELL_SUMMON_LYDON, SPELL_SUMMON_JOHNNY });
    }

    void OnApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Player* player = GetTarget()->ToPlayer())
            SummonSludgeFieldsCompanions(player, GetEffect(EFFECT_0));
    }

    // Player::SetQuestUpdate removes a spell_area aura when a row keyed on the changed quest stops fitting, without looking at the
    // rows keyed on other quests: turning in A Blight Upon the Land with Do it for Twinkles still open (or Do it for Twinkles
    // during the chain) took the aura away although the other row still gives it. The companions then stay and the aura comes
    // back.
    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Unit* target = GetTarget();
        Player* player = target->ToPlayer();
        if (player && player->IsInWorld() && player->IsAlive() && !player->GetSession()->PlayerLogout()
            && IsSludgeFieldsControllerStillGiven(player))
        {
            player->AddDelayedEvent(500, [player]() -> void
            {
                if (player->HasAura(SPELL_SLUDGE_FIELD_SUMMON_CONTROLLER))
                    return;

                if (player->IsInWorld() && player->IsAlive() && IsSludgeFieldsControllerStillGiven(player))
                    player->CastSpell(player, SPELL_SLUDGE_FIELD_SUMMON_CONTROLLER, true);

                if (!player->HasAura(SPELL_SLUDGE_FIELD_SUMMON_CONTROLLER))
                    DismissSludgeFieldsCompanions(player);
            });
            return;
        }

        DismissSludgeFieldsCompanions(target);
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
            SummonSludgeFieldsCompanions(player, GetEffect(EFFECT_0));
    }

    void Register() override
    {
        OnEffectApply += AuraEffectApplyFn(spell_hillsbrad_sludge_field_summon_controller::OnApply, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_hillsbrad_sludge_field_summon_controller::AfterRemove, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
        DoEffectCalcPeriodic += AuraEffectCalcPeriodicFn(spell_hillsbrad_sludge_field_summon_controller::CalcPeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
        OnEffectPeriodic += AuraEffectPeriodicFn(spell_hillsbrad_sludge_field_summon_controller::OnPeriodic, EFFECT_1, SPELL_AURA_PERIODIC_TRIGGER_SPELL);
    }
};

void AddSC_hillsbrad_sludge()
{
    new npc_hillsbrad_warden_stillwater_sludge_script();
    RegisterCreatureAI(npc_hillsbrad_sludge_fields_camera);
    RegisterAuraScript(spell_hillsbrad_sludge_field_summon_controller);
}
