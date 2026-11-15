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

// Gilneas: Duskhaven, the Allens' farm, the pillory, the Crowley orchard, Stormglen and the Duskhaven horse ride.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "Vehicle.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "TaskScheduler.h"
#include "ChatTextBuilder.h"
#include "GridNotifiers.h"
#include "GridNotifiersImpl.h"
#include "SmartScriptMgr.h"
#include "World.h"
#include "GameTime.h"
#include "ScriptedEscortAI.h"

// ============================================================================================================
// 14375 "Last Chance at Humanity": the pillory scene in Duskhaven.
// Player sees (Wowpedia "Last Chance at Humanity", via the MoP fork #504): he wakes locked in the pillory before
// Krennan Aranas, Lord Godfrey and King Genn Greymane, who argue (four lines); after the quest the three are gone and he
// is free. DB2: 68630 Curse of the Worgen = teleport to the pillory + linked aura 68631 (stun, invisibility type 9) +
// 69123 (summon Krennan 36331, SummonProperties 3054 = personal spawn). The 14375 reward 68639 = forcecast 68643 +
// SCRIPT_EFFECT (value 68630) + teleport to the release point.
// Ported from MoP zone_gilneas.cpp (fork #504/#999): spell_area casts 68630 in area 4786; Krennan plays the scene with a
// personal Godfrey and leaves with him once the curse is gone. Legion: no personal text range in CreatureTextMgr, so the
// lines are sent to the cursed player only through a BroadcastText packet.
// ============================================================================================================
namespace GilneasLastChanceAtHumanity
{
    enum
    {
        NPC_LORD_GODFREY_PILLORY        = 36330,
        NPC_KING_GENN_GREYMANE_PILLORY  = 36332,
        SPELL_CURSE_OF_THE_WORGEN       = 68630,
        // The curse's 68631 makes the player invisible (type 9, 100); an invisible player sees only units that detect
        // type 9 (WorldObject::CanDetectInvisibilityOf). 60922 = detect type 9, 100.
        SPELL_SEE_QUEST_INVIS_3         = 60922,

        BT_KRENNAN_NOT_GIVING_UP        = 36344,
        BT_GODFREY_PROTOCOL             = 36336,
        BT_GENN_PROTOCOL                = 36340,
        BT_GENN_DOUBLE_DOSAGE           = 36341,

        POINT_KRENNAN_WAIT              = 1,
        POINT_KRENNAN_PILLORY           = 2,
        POINT_GODFREY_PILLORY           = 1,
    };

    Position const KrennanWaitPos    = { -1819.72f, 2289.23f, 42.28f, 0.0f };
    float const    KrennanWaitFacing = 1.75f;
    Position const KrennanPilloryPos = { -1819.80f, 2290.40f, 42.22f, 0.0f };
    Position const GodfreySpawnPos   = { -1844.29f, 2290.67f, 42.30f, 0.32f };
    Position const GodfreyPilloryPos = { -1822.14f, 2295.40f, 42.10f, 0.0f };
}

struct npc_krennan_aranas_pillory : public ScriptedAI
{
    npc_krennan_aranas_pillory(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        using namespace GilneasLastChanceAtHumanity;

        Player* player = summoner->ToPlayer();
        if (!player)
            return;

        _playerGuid = player->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        me->AddAura(SPELL_SEE_QUEST_INVIS_3, me);

        if (TempSummon* godfrey = me->SummonCreature(NPC_LORD_GODFREY_PILLORY, GodfreySpawnPos, TEMPSUMMON_MANUAL_DESPAWN, 0, 0, _playerGuid))
        {
            godfrey->SetReactState(REACT_PASSIVE);
            godfrey->AddAura(SPELL_SEE_QUEST_INVIS_3, godfrey);
            _godfreyGuid = godfrey->GetGUID();
        }

        me->GetMotionMaster()->MovePoint(POINT_KRENNAN_WAIT, KrennanWaitPos);

        // The scene lasts as long as the curse: the 14375 reward removes 68630 (spell script below, and spell_area's
        // quest_end), then Krennan and Godfrey go. Also ends on logout or when the player leaves the area.
        _scheduler.Schedule(2s, [this](TaskContext context)
        {
            Player* cursed = ObjectAccessor::GetPlayer(*me, _playerGuid);
            if (!cursed || !cursed->HasAura(GilneasLastChanceAtHumanity::SPELL_CURSE_OF_THE_WORGEN))
            {
                Leave();
                return;
            }
            context.Repeat(1s);
        });

        _scheduler.Schedule(12500ms, [this](TaskContext /*context*/)
        {
            me->GetMotionMaster()->MovePoint(GilneasLastChanceAtHumanity::POINT_KRENNAN_PILLORY, GilneasLastChanceAtHumanity::KrennanPilloryPos);
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        using namespace GilneasLastChanceAtHumanity;

        if (type != POINT_MOTION_TYPE)
            return;

        if (pointId == POINT_KRENNAN_WAIT)
            me->SetFacingTo(KrennanWaitFacing);
        else if (pointId == POINT_KRENNAN_PILLORY && !_sceneStarted)
        {
            _sceneStarted = true;
            StartScene();
        }
    }

    void StartScene()
    {
        using namespace GilneasLastChanceAtHumanity;

        SayToPlayer(me, BT_KRENNAN_NOT_GIVING_UP);
        if (Creature* godfrey = ObjectAccessor::GetCreature(*me, _godfreyGuid))
            godfrey->GetMotionMaster()->MovePoint(POINT_GODFREY_PILLORY, GodfreyPilloryPos);

        _scheduler.Schedule(4s, [this](TaskContext /*context*/)
        {
            if (Creature* godfrey = ObjectAccessor::GetCreature(*me, _godfreyGuid))
            {
                godfrey->SetFacingToObject(me);
                SayToPlayer(godfrey, GilneasLastChanceAtHumanity::BT_GODFREY_PROTOCOL);
            }
        });
        _scheduler.Schedule(12s, [this](TaskContext /*context*/)
        {
            if (Creature* genn = me->FindNearestCreature(GilneasLastChanceAtHumanity::NPC_KING_GENN_GREYMANE_PILLORY, 20.0f))
                SayToPlayer(genn, GilneasLastChanceAtHumanity::BT_GENN_PROTOCOL);
        });
        _scheduler.Schedule(20s, [this](TaskContext /*context*/)
        {
            if (Creature* genn = me->FindNearestCreature(GilneasLastChanceAtHumanity::NPC_KING_GENN_GREYMANE_PILLORY, 20.0f))
                SayToPlayer(genn, GilneasLastChanceAtHumanity::BT_GENN_DOUBLE_DOSAGE);
        });
    }

    // A say heard by the cursed player only (the scene is his; others at the pillory are in their own scene).
    void SayToPlayer(Creature* speaker, uint32 broadcastTextId)
    {
        Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid);
        if (!player)
            return;

        Trinity::BroadcastTextBuilder builder(speaker, CHAT_MSG_MONSTER_SAY, broadcastTextId, player);
        Trinity::LocalizedPacketDo<Trinity::BroadcastTextBuilder> localizer(builder);
        localizer(player);

        if (BroadcastTextEntry const* bct = sBroadcastTextStore.LookupEntry(broadcastTextId))
            if (uint32 sound = uint32(bct->SoundEntriesID[speaker->getGender() == GENDER_FEMALE ? 1 : 0]))
                speaker->PlayDirectSound(sound, player);
    }

    void Leave()
    {
        _scheduler.CancelAll();
        if (Creature* godfrey = ObjectAccessor::GetCreature(*me, _godfreyGuid))
            godfrey->DespawnOrUnsummon();
        me->DespawnOrUnsummon();
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
    ObjectGuid _playerGuid;
    ObjectGuid _godfreyGuid;
    bool _sceneStarted = false;
};

// 68639 Forcecast Worgen Intro Completion (14375 reward): effect 1 is a SCRIPT_EFFECT whose value is the curse 68630.
// Removing 68630 also removes its linked stun/invisibility 68631 (SPELL_AURA_LINKED); effect 2 then teleports the
// player to the release point.
class spell_gilneas_forcecast_worgen_intro_completion : public SpellScript
{
    PrepareSpellScript(spell_gilneas_forcecast_worgen_intro_completion);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        if (Unit* target = GetHitUnit())
            target->RemoveAurasDueToSpell(GilneasLastChanceAtHumanity::SPELL_CURSE_OF_THE_WORGEN);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_gilneas_forcecast_worgen_intro_completion::HandleScript, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// ============================================================================================================
// 14368 "Save the Children!": 68596 / 68597 / 68598 (the click on James / Cynthia / Ashley) - the player tells the child
// where to go. Each spell's SCRIPT_EFFECT on the caster carries the line's BroadcastText as its value (BT 36328 "Your
// mother's in the basement next door. Get to her now!", 36329 "It's not safe here. Go to the Allens' basement.", 36331
// "Join the others inside the basement next door. Hurry!"). Source: TCPP gilneas_chapter_2.cpp
// spell_gilneas_quest_save_the_children (player->Talk(BasePoints, CHAT_MSG_SAY, ..., child)); the credit and the child's
// answer stay in the children's SmartAI.
// ============================================================================================================
class spell_gilneas_save_the_children : public SpellScript
{
    PrepareSpellScript(spell_gilneas_save_the_children);

    void HandleScript(SpellEffIndex effIndex)
    {
        Player* player = GetHitPlayer();
        SpellEffectInfo const* effect = GetSpellInfo()->GetEffect(effIndex);
        if (!player || !effect)
            return;

        player->Talk(uint32(effect->BasePoints), CHAT_MSG_SAY, sWorld->getFloatConfig(CONFIG_LISTEN_RANGE_SAY), GetExplTargetUnit());
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_gilneas_save_the_children::HandleScript, EFFECT_ALL, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// ============================================================================================================
// 14395 "Gasping for Breath": the watchman rides the player and is saved on the shore.
// Player sees (Wowpedia "Gasping for Breath", via the MoP fork #483): click a drowning watchman, he climbs onto you,
// swim him ashore; he thanks you there and the rescue counts. DB2: 68735 "Rescue Drowning Watchman" gives the clicker
// vehicle id 520 (aura 296) for 180 s; its effect 1 (script effect) hits the watchman.
// Ported from MoP zone_gilneas.cpp npc_drowning_watchman (fork smoke-tested).
// ============================================================================================================
namespace GilneasGaspingForBreath
{
    enum
    {
        NPC_DROWNING_WATCHMAN_CREDIT    = 36450,
        SPELL_RESCUE_DROWNING_WATCHMAN  = 68735,
        SPELL_DROWNING                  = 68730,
        SPELL_RIDE_VEHICLE_HARDCODED    = 46598,
        SAY_WATCHMAN_SAVED              = 3,       // Legion's group 3: BT 36417 / 36418 / 36419, one picked at random
    };
}

struct npc_drowning_watchman : public ScriptedAI
{
    npc_drowning_watchman(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _scheduler.CancelAll();
        _carrierGuid.Clear();
        _carriedMs = 0;
        _saved = false;
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        using namespace GilneasGaspingForBreath;

        if (spell->Id != SPELL_RESCUE_DROWNING_WATCHMAN || !caster || !caster->IsPlayer() || !_carrierGuid.IsEmpty() || _saved)
            return;

        _carrierGuid = caster->GetGUID();
        _carriedMs = 0;
        _pickupPos = caster->GetPosition();
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->RemoveAurasDueToSpell(SPELL_DROWNING);

        // The clicker's vehicle kit (aura 296 of the same spell) comes with the same cast: board a moment later.
        _scheduler.Schedule(300ms, [this](TaskContext /*context*/)
        {
            Player* carrier = ObjectAccessor::GetPlayer(*me, _carrierGuid);
            if (!carrier)
            {
                me->DespawnOrUnsummon(1000);
                return;
            }

            if (carrier->GetVehicleKit())
                me->EnterVehicle(carrier);
            else
                me->CastSpell(carrier, GilneasGaspingForBreath::SPELL_RIDE_VEHICLE_HARDCODED, true);
        });

        _scheduler.Schedule(1s, [this](TaskContext context)
        {
            CheckShore();
            if (!_saved && !_carrierGuid.IsEmpty())
                context.Repeat(1s);
        });
    }

    void CheckShore()
    {
        using namespace GilneasGaspingForBreath;

        _carriedMs += 1000;
        Player* carrier = ObjectAccessor::GetPlayer(*me, _carrierGuid);

        // Dropped (carrier gone or dead, dismounted, rescue aura expired): back into the water (despawn, respawn).
        if (!carrier || !carrier->IsAlive() || me->GetVehicleBase() != carrier || !carrier->HasAura(SPELL_RESCUE_DROWNING_WATCHMAN))
        {
            if (_carriedMs < 2000 && carrier && carrier->HasAura(SPELL_RESCUE_DROWNING_WATCHMAN))
                return; // still boarding
            if (carrier)
                carrier->RemoveAurasDueToSpell(SPELL_RESCUE_DROWNING_WATCHMAN);
            if (me->GetVehicleBase())
                me->ExitVehicle();
            _carrierGuid.Clear();
            me->DespawnOrUnsummon(1000);
            return;
        }

        // On the shore: the carrier stands out of the water, and has carried him at least 10 yd (three watchmen lie in
        // shallow water where the carrier never counts as in water).
        if (_carriedMs >= 2000 && !carrier->IsInWater() && carrier->GetExactDist2d(&_pickupPos) >= 10.0f)
        {
            _saved = true;
            carrier->KilledMonsterCredit(NPC_DROWNING_WATCHMAN_CREDIT);
            Talk(SAY_WATCHMAN_SAVED, carrier->GetGUID());
            me->ExitVehicle();
            carrier->RemoveAurasDueToSpell(SPELL_RESCUE_DROWNING_WATCHMAN);
            _carrierGuid.Clear();
            me->DespawnOrUnsummon(4000);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);
    }

private:
    TaskScheduler _scheduler;
    ObjectGuid _carrierGuid;
    Position _pickupPos;
    uint32 _carriedMs = 0;
    bool _saved = false;
};

// ============================================================================================================
// 14382 "Two By Sea": the Forsaken Catapults on Duskmist Shore.
// Player sees (Wowpedia "Two By Sea"; TCPP gilneas_chapter_2.cpp npc_gilneas_forsaken_catapult): a Forsaken Machinist
// sits in each catapult, which cannot be targeted while he is there; once he is killed the catapult turns friendly and
// can be boarded; its Launch (68659, spell_gen_launch, on the action bar from spell1) throws the player onto a ship deck,
// and the catapult disappears 9 s after he leaves it (respawn on the spawn timer, machinist included).
// Ported from TCPP (machinist board/leave, friendly faction, 9 s despawn); TCPP's own launch mechanism (66251/96114) and
// the fiery boulders are not ported (Legion's spell_gen_launch does the throw). Seat 0 has CAN_CONTROL: OnCharmed is
// overridden so this AI stays and sees the player leave.
// ============================================================================================================
namespace GilneasTwoBySea
{
    enum
    {
        NPC_FORSAKEN_MACHINIST  = 36292,
        FACTION_FRIENDLY        = 35,
    };
}

// 68659 Launch: throws the catapult's own rider to the aimed spot. Legion's spell_gen_launch (used before) throws every
// player its effect 0 area hits at the aimed spot (AfterHit runs per hit unit), so a bystander there was thrown too.
// Same throw as spell_gen_launch (no-fall-damage aura 66251, jump with speedXY = distance, speedZ 10), limited to the
// player seated on the casting catapult.
class spell_gilneas_catapult_launch : public SpellScript
{
    PrepareSpellScript(spell_gilneas_catapult_launch);

    Player* GetRider()
    {
        Player* player = GetHitPlayer();
        if (!player || !GetCaster() || player->GetVehicleBase() != GetCaster())
            return nullptr;
        return player;
    }

    void HandleForceCast(SpellEffIndex /*effIndex*/)
    {
        if (Player* player = GetRider())
            player->AddAura(66251, player); // Launch: no falling damage
    }

    void Launch()
    {
        Player* player = GetRider();
        WorldLocation const* position = GetExplTargetDest();
        if (!player || !position)
            return;

        player->ExitVehicle();
        float dist = position->GetExactDist2d(player->GetPositionX(), player->GetPositionY());
        // MotionMaster has no (x, y, z, speedXY, speedZ) overload: five floats would bind x to an implicit Position.
        player->GetMotionMaster()->MoveJump(Position(position->GetPositionX(), position->GetPositionY(), position->GetPositionZ()), dist, 10.0f);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_gilneas_catapult_launch::HandleForceCast, EFFECT_1, SPELL_EFFECT_FORCE_CAST);
        AfterHit += SpellHitFn(spell_gilneas_catapult_launch::Launch);
    }
};

struct npc_forsaken_catapult_duskhaven : public ScriptedAI
{
    npc_forsaken_catapult_duskhaven(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
        // Legion's respawn keeps faction and unit flags: back to the template's, the machinist accessory sets the rest.
        me->RestoreFaction();
        if (!HasMachinist())
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
    }

    bool HasMachinist() const
    {
        if (Vehicle* kit = me->GetVehicleKit())
            for (auto const& seat : kit->Seats)
                if (Unit* passenger = ObjectAccessor::GetUnit(*me, seat.second.Passenger.Guid))
                    if (passenger->GetEntry() == GilneasTwoBySea::NPC_FORSAKEN_MACHINIST && passenger->IsAlive())
                        return true;
        return false;
    }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    void OnCharmed(bool /*apply*/) override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        using namespace GilneasTwoBySea;

        if (!passenger)
            return;

        if (passenger->GetEntry() == NPC_FORSAKEN_MACHINIST)
        {
            if (apply)
            {
                me->RestoreFaction();
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                passenger->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
            }
            else
            {
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
                me->setFaction(FACTION_FRIENDLY);
            }
        }
        else if (passenger->IsPlayer() && !apply)
            me->DespawnOrUnsummon(9000);
    }

    void UpdateAI(uint32 /*diff*/) override { }
};

// ============================================================================================================
// 14401 "Grandma's Cat": Chance, Lucius the Cruel and Grandma Wahl.
// Player sees (MoP fork #477, the sniff's texts): he picks up Chance, the cat; Lucius the Cruel walks up ("I'll be taking
// this cat..."), kneels by it, takes it and attacks the player; Grandma Wahl comes running, turns worgen, yells "You do
// not mess with my kitty you son of a mongrel!" and fights Lucius; killing Lucius drops the cat (loot 49281), and Wahl
// walks off. Ported from MoP zone_gilneas.cpp npc_chance_the_cat / npc_lucius_the_cruel / npc_wahl (fork #477,
// smoke-tested: summoner kept by guid, the escort started after the summon reset). Legion API: TaskScheduler instead of
// lambda events, the escort started on the summon's first update. Legion texts: Lucius group 0 (BT 36420), Wahl group 1
// (BT 36421). Lucius is a TIMED_OR_DEAD summon: his corpse stays until it decays, so the cat can be looted.
// Ours: one Lucius per pick-up (the cat loses its click until it respawns); if Lucius evades he despawns and
// Wahl walks on.
// ============================================================================================================
namespace GilneasGrandmasCat
{
    enum
    {
        NPC_WAHL                    = 36458,
        NPC_LUCIUS_THE_CRUEL        = 36461,
        DISPLAY_WAHL_WORGEN         = 36852,
        SPELL_CATCH_CAT             = 68743,
        SPELL_LUCIUS_SHOOT          = 41440,
        SAY_LUCIUS_THIS_CAT         = 0,
        YELL_WAHL_DONT_MESS         = 1,
        ACTION_CONTINUE_SCENE       = 3,
        POINT_CATCH_CHANCE          = 4,
        GUID_PLAYER                 = 1,
    };

    Position const LuciusSpawnPos = { -2111.533f, 2329.95f, 7.390349f, 0.0f };
    Position const LuciusCatchPos = { -2106.372f, 2331.106f, 7.360674f, 0.0f };
    Position const WahlSpawnPos   = { -2098.366f, 2352.075f, 7.160643f, 0.0f };
}

// Grandma Wahl 36458: the static spawn is the quest giver and does nothing here; the copy Lucius summons plays the scene.
struct npc_wahl_grandmas_cat : public npc_escortAI
{
    npc_wahl_grandmas_cat(Creature* creature) : npc_escortAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _luciusGuid = summoner->GetGUID();
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, 0);   // the scene's Wahl is not the quest giver
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        _startPending = true;
    }

    void DoAction(int32 const action) override
    {
        if (action == GilneasGrandmasCat::ACTION_CONTINUE_SCENE)
            _scheduler.Schedule(4s, [this](TaskContext /*context*/)
            {
                me->CombatStop(true);
                me->SetReactState(REACT_PASSIVE);
                SetEscortPaused(false);
            });
    }

    void WaypointReached(uint32 point) override
    {
        using namespace GilneasGrandmasCat;

        if (point != 1 || !me->isSummon())
            return;

        SetEscortPaused(true);
        me->SetDisplayId(DISPLAY_WAHL_WORGEN);
        Talk(YELL_WAHL_DONT_MESS);
        me->SetReactState(REACT_AGGRESSIVE);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);

        _scheduler.Schedule(800ms, [this](TaskContext /*context*/)
        {
            Creature* lucius = ObjectAccessor::GetCreature(*me, _luciusGuid);
            if (lucius && lucius->IsAlive())
                AttackStart(lucius);
            else
                DoAction(GilneasGrandmasCat::ACTION_CONTINUE_SCENE);
        });
    }

    void UpdateAI(uint32 diff) override
    {
        if (_startPending)
        {
            _startPending = false;
            AddWaypoint(0, -2106.54f, 2342.69f, 6.93668f);
            AddWaypoint(1, -2106.12f, 2334.90f, 7.36691f);
            AddWaypoint(2, -2117.80f, 2357.15f, 5.88139f);
            AddWaypoint(3, -2111.46f, 2366.22f, 7.17151f);
            Start(false, true);
        }

        _scheduler.Update(diff);
        npc_escortAI::UpdateAI(diff);
    }

private:
    TaskScheduler _scheduler;
    ObjectGuid _luciusGuid;
    bool _startPending = false;
};

struct npc_lucius_the_cruel : public ScriptedAI
{
    npc_lucius_the_cruel(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        using namespace GilneasGrandmasCat;

        _chanceGuid = summoner->GetGUID();
        SetCombatMovement(false);
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->GetMotionMaster()->MovePoint(POINT_CATCH_CHANCE, LuciusCatchPos);
        _scheduler.Schedule(1s, [this](TaskContext /*context*/)
        {
            Talk(GilneasGrandmasCat::SAY_LUCIUS_THIS_CAT, _playerGuid);
        });
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == GilneasGrandmasCat::GUID_PLAYER)
            _playerGuid = guid;
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE || id != GilneasGrandmasCat::POINT_CATCH_CHANCE || _caught)
            return;

        _caught = true;
        me->HandleEmoteCommand(EMOTE_ONESHOT_KNEEL);
        _scheduler.Schedule(4s, [this](TaskContext /*context*/)
        {
            // He has the cat: Chance goes, Lucius turns on the player, Grandma Wahl comes running.
            if (Creature* chance = ObjectAccessor::GetCreature(*me, _chanceGuid))
                chance->DespawnOrUnsummon(500);

            _scheduler.Schedule(1s, [this](TaskContext /*context*/)
            {
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                me->SetReactState(REACT_AGGRESSIVE);
                if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGuid))
                    if (player->IsAlive())
                        AttackStart(player);
            });
            _scheduler.Schedule(1500ms, [this](TaskContext /*context*/)
            {
                if (TempSummon* wahl = me->SummonCreature(GilneasGrandmasCat::NPC_WAHL, GilneasGrandmasCat::WahlSpawnPos, TEMPSUMMON_TIMED_DESPAWN, 180000))
                    _wahlGuid = wahl->GetGUID();
            });
        });
    }

    void ReleaseWahl()
    {
        if (Creature* wahl = ObjectAccessor::GetCreature(*me, _wahlGuid))
            if (wahl->IsAIEnabled)
                wahl->AI()->DoAction(GilneasGrandmasCat::ACTION_CONTINUE_SCENE);
    }

    void EnterEvadeMode() override
    {
        ReleaseWahl();
        me->DespawnOrUnsummon();
    }

    void JustDied(Unit* /*killer*/) override
    {
        ReleaseWahl();
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (!UpdateVictim())
            return;

        if (_shootTimer <= diff)
        {
            _shootTimer = 1000;
            if (me->GetDistance(me->getVictim()) > 2.0f)
                DoCastVictim(GilneasGrandmasCat::SPELL_LUCIUS_SHOOT);
        }
        else
            _shootTimer -= diff;

        DoMeleeAttackIfReady();
    }

private:
    TaskScheduler _scheduler;
    ObjectGuid _chanceGuid;
    ObjectGuid _playerGuid;
    ObjectGuid _wahlGuid;
    uint32 _shootTimer = 500;
    bool _caught = false;
};

struct npc_chance_the_cat : public ScriptedAI
{
    npc_chance_the_cat(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _busy = false;
        me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        using namespace GilneasGrandmasCat;

        if (spell->Id != SPELL_CATCH_CAT || !caster || !caster->IsPlayer() || _busy)
            return;

        _busy = true;
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        if (TempSummon* lucius = me->SummonCreature(NPC_LUCIUS_THE_CRUEL, LuciusSpawnPos, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, 180000))
            lucius->AI()->SetGUID(caster->GetGUID(), GUID_PLAYER);
        else
            Reset();
    }

    void UpdateAI(uint32 /*diff*/) override { }

private:
    bool _busy = false;
};

// ============================================================================================================
// 24468 "Stranded at the Marsh": every Crash Survivor is locked in combat with a Swamp Crocolisk; killing it saves him
// and he runs back to the crash site.
// Player sees (Wowpedia "Stranded at the Marsh", via the MoP fork #483): "The survivors are locked in combat with Swamp
// Crocolisks. Kill the crocolisk to save the survivor, who will quickly run back to the crash site".
// Ported from MoP zone_gilneas.cpp npc_crash_survivor (fork smoke-tested). The survivor deals no damage to creatures and
// cannot drop below 50% to them, so only players kill the crocolisks (the objective counts 37078 kills). Unlike the
// fork, Legion's static Swamp Crocolisks 36882 stay (sniffed; KillCredit1 37078).
// ============================================================================================================
namespace GilneasStrandedAtTheMarsh
{
    enum
    {
        NPC_SWAMP_CROCOLISK     = 37078,
        SAY_SURVIVOR_SAVED      = 3,        // Legion's group 3: BT 36909 / 36910
        POINT_CRASH_SITE        = 1,
    };

    Position const CrashSitePos = { -2149.4f, 1775.73f, 6.31862f, 0.0f };
}

struct npc_crash_survivor : public ScriptedAI
{
    npc_crash_survivor(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        if (_saved)
            return;

        _scheduler.CancelAll();
        _scheduler.Schedule(1s, [this](TaskContext context)
        {
            using namespace GilneasStrandedAtTheMarsh;

            if (_saved)
                return;

            Creature* croc = ObjectAccessor::GetCreature(*me, _crocGuid);
            if (!croc || !croc->IsAlive())
            {
                float x, y, z;
                me->GetNearPoint(me, x, y, z, 0.0f, 3.0f, me->GetOrientation());
                if (TempSummon* summon = me->SummonCreature(NPC_SWAMP_CROCOLISK, x, y, z, me->GetAngle(x, y) + float(M_PI), TEMPSUMMON_CORPSE_TIMED_DESPAWN, 10000))
                {
                    _crocGuid = summon->GetGUID();
                    summon->AI()->AttackStart(me);
                    AttackStart(summon);
                }
            }
            else if (!me->isInCombat())
                AttackStart(croc);

            context.Repeat(5s);
        });
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (attacker && attacker->IsCreature() && me->HealthBelowPctDamaged(50, damage))
            damage = 0;
    }

    void DamageDealt(Unit* victim, uint32& damage, DamageEffectType /*damageType*/) override
    {
        if (victim && victim->IsCreature())
            damage = 0;
    }

    void EnterEvadeMode() override
    {
        // Keep the staged fight going while the crocolisk lives; it may be busy with a player.
        if (!_saved)
            if (Creature* croc = ObjectAccessor::GetCreature(*me, _crocGuid))
                if (croc->IsAlive())
                    return;

        ScriptedAI::EnterEvadeMode();
    }

    void SummonedCreatureDies(Creature* summon, Unit* killer) override
    {
        using namespace GilneasStrandedAtTheMarsh;

        if (summon->GetGUID() != _crocGuid || _saved)
            return;

        _saved = true;
        _scheduler.CancelAll();
        me->CombatStop(true);
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        Player* player = killer ? killer->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;
        Talk(SAY_SURVIVOR_SAVED, player ? player->GetGUID() : ObjectGuid::Empty);
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(POINT_CRASH_SITE, CrashSitePos);

        _scheduler.Schedule(7s, [this](TaskContext /*context*/)
        {
            // Static spawn: the DB respawn timer brings him back with a new crocolisk.
            _saved = false;
            _crocGuid.Clear();
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NON_ATTACKABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
            me->SetReactState(REACT_AGGRESSIVE);
            me->DespawnOrUnsummon();
        });
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    TaskScheduler _scheduler;
    ObjectGuid _crocGuid;
    bool _saved = false;
};

// ============================================================================================================
// 24472 "Introductions Are in Order": looting Koroth's Banner makes Koroth yell, come to the banner, yell again and
// go home (MoP fork #476: "Who dares to touch Koroth's banner!?" / "You puny thief! Koroth find you! ...").
// Ported from MoP zone_gilneas.cpp npc_koroth_the_hillbreaker / go_koroth_banner. Legion has no MoveSplinePath: the
// two path points are walked with MovePoint. The yells are sent by BroadcastText (BT 36914 / 36913): Legion's creature_text
// group 3 of 36294 holds both lines, so Talk(3) would open with the thief line one time in three.
// ============================================================================================================
namespace GilneasKoroth
{
    enum
    {
        NPC_KOROTH_THE_HILLBREAKER  = 36294,
        ACTION_START_KOROTH_EVENT   = 1,
        BT_KOROTH_WHO_DARES         = 36914,
        BT_KOROTH_PUNY_THIEF        = 36913,
        POINT_KOROTH_PATH_FIRST     = 1,
        POINT_KOROTH_PATH_LAST      = 2,
    };

    Position const KorothPath[] =
    {
        { -2271.431f, 1963.941f, 99.342613f, 0.0f },
        { -2284.237f, 1963.801f, 95.656654f, 0.0f },
    };
}

struct npc_koroth_the_hillbreaker : public ScriptedAI
{
    npc_koroth_the_hillbreaker(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _scheduler.CancelAll();
        _sceneRunning = false;
    }

    void DoAction(int32 const action) override
    {
        using namespace GilneasKoroth;

        // The banner calls this on open (GO_ACTIVATED) and again when its loot is released (GO_JUST_DEACTIVATED),
        // which can come after the scene has ended (loot window left open): one scene per minute.
        if (action != ACTION_START_KOROTH_EVENT || _sceneRunning || me->isInCombat())
            return;

        time_t now = GameTime::GetGameTime();
        if (_lastScene && now - _lastScene < 60)
            return;

        _lastScene = now;
        _sceneRunning = true;
        Yell(BT_KOROTH_WHO_DARES);
        me->SetWalk(false);
        me->GetMotionMaster()->MovePoint(POINT_KOROTH_PATH_FIRST, KorothPath[0]);

        // Safety: a scene cut short (blocked path, lost inform) ends here.
        _scheduler.Schedule(20s, [this](TaskContext /*context*/)
        {
            if (!me->isInCombat())
                me->GetMotionMaster()->MoveTargetedHome();
            _sceneRunning = false;
        });
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        using namespace GilneasKoroth;

        if (type != POINT_MOTION_TYPE || !_sceneRunning)
            return;

        if (pointId == POINT_KOROTH_PATH_FIRST)
            me->GetMotionMaster()->MovePoint(POINT_KOROTH_PATH_LAST, KorothPath[1]);
        else if (pointId == POINT_KOROTH_PATH_LAST)
        {
            Yell(GilneasKoroth::BT_KOROTH_PUNY_THIEF);
            _scheduler.CancelAll();
            _scheduler.Schedule(3500ms, [this](TaskContext /*context*/)
            {
                if (!me->isInCombat())
                    me->GetMotionMaster()->MoveTargetedHome();
                _sceneRunning = false;
            });
        }
    }

    void Yell(uint32 broadcastTextId)
    {
        me->Talk(broadcastTextId, CHAT_MSG_MONSTER_YELL, sWorld->getFloatConfig(CONFIG_LISTEN_RANGE_YELL), nullptr);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        if (!UpdateVictim())
            return;

        DoMeleeAttackIfReady();
    }

private:
    TaskScheduler _scheduler;
    bool _sceneRunning = false;
    time_t _lastScene = 0;
};

struct go_koroth_banner : public GameObjectAI
{
    go_koroth_banner(GameObject* go) : GameObjectAI(go) { }

    void OnStateChanged(uint32 state, Unit* /*unit*/) override
    {
        // The chest is opened (GO_ACTIVATED) and reaches GO_JUST_DEACTIVATED once its loot is released: react to both
        // (Koroth ignores the second call). 80 yd: Koroth stands 25 yd from the banner.
        if (state != GO_ACTIVATED && state != GO_JUST_DEACTIVATED)
            return;

        if (Creature* koroth = go->FindNearestCreature(GilneasKoroth::NPC_KOROTH_THE_HILLBREAKER, 80.0f))
            if (koroth->IsAIEnabled)
                koroth->AI()->DoAction(GilneasKoroth::ACTION_START_KOROTH_EVENT);
    }
};

// ============================================================================================================
// Stout Mountain Horse 38765: the scripted rides of 14465 "To Greymane Manor" (Duskhaven -> Greymane Manor, path 38765)
// and 24677 "Flank the Forsaken" (Lord Hewell -> Livery Outpost, path 387650, scope C1's data).
// Player sees (MoP fork #483, Wowpedia "To Greymane Manor"): the horse carries him along the road; the Duskhaven gates
// open on the way; at the end he is set down and the horse goes.
// Both rides are summoned by 72772 (SummonProperties 161 = vehicle category) with the summoner seated. Vehicle 542's
// seat 6366 has VEHICLE_SEAT_FLAG_CAN_CONTROL, so the rider charms the horse: OnCharmed is overridden to keep this AI
// (CreatureAI::OnCharmed would swap in PossessedAI), client control is taken back on boarding, and the ride goes point
// by point over the `waypoints` path (SmartWaypointMgr), as in MoP zone_gilneas.cpp (fork smoke-tested).
// Interface for other scripts: none needed. The path is the one of PATH_DUSKHAVEN_TO_MANOR / PATH_HEWELL_TO_LIVERY whose
// first point is nearest to where the horse was summoned; SetData(DATA_PATH_ID, pathId) before the rider boards
// forces another `waypoints` path.
// ============================================================================================================
namespace GilneasStoutMountainHorse
{
    enum
    {
        PATH_DUSKHAVEN_TO_MANOR     = 38765,    // 14465, gates at points 3 and 13
        PATH_HEWELL_TO_LIVERY       = 387650,   // 24677
        GO_DUSKHAVEN_GATE_1         = 196863,
        GO_DUSKHAVEN_GATE_2         = 196864,
        POINT_RIDE_BASE             = 1000,
        DATA_PATH_ID                = 1,
    };
}

struct npc_stout_mountain_horse : public ScriptedAI
{
    npc_stout_mountain_horse(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    void OnCharmed(bool /*apply*/) override { }

    void SetData(uint32 type, uint32 value) override
    {
        if (type == GilneasStoutMountainHorse::DATA_PATH_ID && !_started)
            _forcedPathId = value;
    }

    uint32 SelectPath() const
    {
        using namespace GilneasStoutMountainHorse;

        if (_forcedPathId)
            return _forcedPathId;

        uint32 best = 0;
        float bestDist = 0.0f;
        for (uint32 pathId : { uint32(PATH_DUSKHAVEN_TO_MANOR), uint32(PATH_HEWELL_TO_LIVERY) })
        {
            WPPath* path = sSmartWaypointMgr->GetPath(pathId);
            if (!path)
                continue;

            auto first = path->find(1);
            if (first == path->end())
                continue;

            float dist = me->GetDistance2d(first->second->x, first->second->y);
            if (!best || dist < bestDist)
            {
                best = pathId;
                bestDist = dist;
            }
        }
        return best;
    }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        if (!who || !who->IsPlayer())
            return;

        if (!apply)
        {
            // Rider gone before the end (logout, death, teleport): the horse goes too.
            if (!_arrived)
            {
                _arrived = true;
                _scheduler.CancelAll();
                me->DespawnOrUnsummon(1000);
            }
            return;
        }

        if (_started)
            return;

        _started = true;
        who->ToPlayer()->SetClientControl(me, false);
        _pathId = SelectPath();
        _path = _pathId ? sSmartWaypointMgr->GetPath(_pathId) : nullptr;
        if (!_path || _path->empty())
        {
            Finish();
            return;
        }

        _lastPoint = 0;
        for (auto const& node : *_path)
            _lastPoint = std::max(_lastPoint, node.first);

        _point = 1;
        me->SetWalk(false);
        _scheduler.Schedule(1s, [this](TaskContext /*context*/) { MoveNext(); });
    }

    void MoveNext()
    {
        using namespace GilneasStoutMountainHorse;

        if (_arrived || !_path)
            return;

        _legMs = 0;
        auto itr = _path->find(_point);
        if (itr == _path->end())
        {
            if (++_point > _lastPoint)
                Finish();
            else
                MoveNext();
            return;
        }

        WayPoint const* wp = itr->second;
        me->GetMotionMaster()->MovePoint(POINT_RIDE_BASE + _point, wp->x, wp->y, wp->z, false);
    }

    void MovementInform(uint32 type, uint32 pointId) override
    {
        using namespace GilneasStoutMountainHorse;

        if (type != POINT_MOTION_TYPE || !_started || _arrived || pointId != POINT_RIDE_BASE + _point)
            return;

        uint32 delayMs = 1;
        if (_pathId == PATH_DUSKHAVEN_TO_MANOR && (_point == 3 || _point == 13))
        {
            if (GameObject* gate = me->FindNearestGameObject(_point == 3 ? GO_DUSKHAVEN_GATE_1 : GO_DUSKHAVEN_GATE_2, 30.0f))
            {
                gate->SetLootState(GO_READY);
                gate->UseDoorOrButton();
            }
            delayMs = 1000;
        }

        if (++_point > _lastPoint)
        {
            _scheduler.Schedule(std::chrono::milliseconds(delayMs), [this](TaskContext /*context*/) { Finish(); });
            return;
        }

        _scheduler.Schedule(std::chrono::milliseconds(delayMs), [this](TaskContext /*context*/) { MoveNext(); });
    }

    void Finish()
    {
        _arrived = true;
        _scheduler.CancelAll();
        if (Vehicle* kit = me->GetVehicleKit())
            kit->RemoveAllPassengers();
        me->DespawnOrUnsummon(1500);
    }

    void UpdateAI(uint32 diff) override
    {
        _scheduler.Update(diff);

        // Stall guard: a leg that does not finish in 20 s is re-issued (blocked spline or lost inform).
        if (_started && !_arrived && _path)
        {
            _legMs += diff;
            if (_legMs >= 20000)
                MoveNext();
        }
    }

private:
    TaskScheduler _scheduler;
    WPPath* _path = nullptr;
    uint32 _forcedPathId = 0;
    uint32 _pathId = 0;
    uint32 _point = 0;
    uint32 _lastPoint = 0;
    uint32 _legMs = 0;
    bool _started = false;
    bool _arrived = false;
};

void AddSC_gilneas_duskhaven()
{
    RegisterCreatureAI(npc_krennan_aranas_pillory);
    RegisterSpellScript(spell_gilneas_forcecast_worgen_intro_completion);
    RegisterSpellScript(spell_gilneas_save_the_children);
    RegisterCreatureAI(npc_drowning_watchman);
    RegisterCreatureAI(npc_forsaken_catapult_duskhaven);
    RegisterSpellScript(spell_gilneas_catapult_launch);
    RegisterCreatureAI(npc_wahl_grandmas_cat);
    RegisterCreatureAI(npc_lucius_the_cruel);
    RegisterCreatureAI(npc_chance_the_cat);
    RegisterCreatureAI(npc_crash_survivor);
    RegisterCreatureAI(npc_koroth_the_hillbreaker);
    RegisterGameObjectAI(go_koroth_banner);
    RegisterCreatureAI(npc_stout_mountain_horse);
}
