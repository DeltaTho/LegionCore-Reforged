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

        // On the shore: the carrier stands out of the water.
        if (_carriedMs >= 2000 && !carrier->IsInWater())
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
    uint32 _carriedMs = 0;
    bool _saved = false;
};

void AddSC_gilneas_duskhaven()
{
    RegisterCreatureAI(npc_krennan_aranas_pillory);
    RegisterSpellScript(spell_gilneas_forcecast_worgen_intro_completion);
    RegisterCreatureAI(npc_drowning_watchman);
}
