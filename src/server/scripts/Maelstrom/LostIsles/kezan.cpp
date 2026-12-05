////////////////////////////////////////////
///                                      ///
///         LEGIONCORE REFORGED          ///
///    Copyright 2026 Titans-Project     ///
///         All Rights Reserved.         ///
///                                      ///
///      Based on TrinityCore code       ///
///   Copyright 2008-2012 TrinityCore    ///
///   <http://www.trinitycore.org/>      ///
///                                      ///
////////////////////////////////////////////

/*
Phases:
start q14113/14153 spell phase(59073) phase 2.
start q14115 spell phase(59074) phase 4.
start q14116 spell - 59087 phase 8
 */

#include "ScriptPCH.h"
#include "ScriptedEscortAI.h"
#include "SpellMgr.h"
#include "Player.h"
#include "Creature.h"
#include "CreatureTextMgr.h"
#include "Vehicle.h"
#include "QuestData.h"

enum Kezan_quests
{
    QUEST_ROLLING_WITH_MY_HOMIES       = 14071,  //Rolling with my Homies
    QUEST_GOOD_HELP_IS_HARD_TO_FIND    = 14069,
    QUEST_NECESSARY_ROUGHNESS          = 24502,
    QUEST_GOAL                         = 24503,
    QUEST_GOAL_2                       = 28414,
    QUEST_LIBERATE_KAJAMITE            = 14124,
    QUEST_GREAT_BANK_HEIST             = 14122,
    QUEST_ROBBING_HOODS                = 14121,
};

// npc_deffiant_troll
enum NPC_DeffiantTroll
{
    DEFFIANT_KILL_CREDIT               = 34830,
    SPELL_LIGHTNING_VISUAL             = 66306,
    GO_DEPOSIT                         = 195489,
};

enum TrollSpell
{
    SPELL_NOT_WORK = 45111,
    SPELL_SLEEP    = 62248,
};

enum DefiantSay
{
    SAY_WORK_1 = 0,
    SAY_WORK_2,
    SAY_WORK_3,
    SAY_WORK_4,
    SAY_WORK_5,
    SAY_WORK_6,
    SAY_WORK_7,
    SAY_WORK_8
};

#define WORK_TIMER 20000

class npc_defiant_troll : public CreatureScript
{
    public:
    npc_defiant_troll() : CreatureScript("npc_deffiant_troll") { }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_defiant_trollAI(creature);
    }

    struct npc_defiant_trollAI : public ScriptedAI
    {
        npc_defiant_trollAI(Creature* creature) : ScriptedAI(creature) {}

        uint32 workTimer;
        bool work;

        void Reset () override
        {
            workTimer = 0;
            SetNotWork();
        }

        void SetNotWork()
        {
            work = false;
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_UNK_15 | UNIT_FLAG_NOT_SELECTABLE);
            me->CastSpell(me, SPELL_NOT_WORK, true);
            SetEquipmentSlots(false, 0);
            switch(urand(0, 2))
            {
                case 0:
                    me->CastSpell(me, SPELL_SLEEP, true);
                    break;
                case 1:
                    me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, 412);
                    break;
                default:
                    me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, 10);
                    break;
            }
        }

        void JustReachedHome() override
        {
            SetNotWork();
        }

        void SpellHit(Unit* caster, SpellInfo const* spell) override
        {
            if (spell->Id == SPELL_LIGHTNING_VISUAL && caster->GetTypeId() == TYPEID_PLAYER
                && caster->ToPlayer()->GetQuestStatus(QUEST_GOOD_HELP_IS_HARD_TO_FIND) == QUEST_STATUS_INCOMPLETE && work == false)
            {
                caster->ToPlayer()->KilledMonsterCredit(DEFFIANT_KILL_CREDIT, me->GetGUID());
                sCreatureTextMgr->SendChat(me, urand(0, 7), caster->GetGUID());
                me->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK_UNARMED);
                me->RemoveAllAuras();
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_UNK_15 | UNIT_FLAG_NOT_SELECTABLE);
                if (GameObject* Deposit = me->FindNearestGameObject(GO_DEPOSIT, 20))
                    me->GetMotionMaster()->MovePoint(1, Deposit->GetPositionX()-1, Deposit->GetPositionY(), Deposit->GetPositionZ());

                work = true;
                workTimer = WORK_TIMER;

                // set working animation
                me->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, 467);
                SetEquipmentSlots(false, urand(0, 1) == 0 ? 2202 : 2704);
            }
        }

        void UpdateAI(uint32 diff) override
        {
            //If work send working animation
            if (work)
            {
                if(workTimer > diff)
                    workTimer -= diff;
                else
                {
                    me->GetMotionMaster()->MoveTargetedHome();
                }
                return;
            }

            if (!UpdateVictim())
                return;

            DoMeleeAttackIfReady();
        }
    };
};


// ---------------------------------------------------------------------------------------------------------------------
// C-K1 (Kezan port, 2026-12-03): the Hot Rod 34840, Ace / Gobber / Izzy (Rolling with my Homies 14071 until Do it
// Yourself 14070 is handed in) and the Hired Looters of Robbing Hoods (14121). Everything new sits in namespace
// KezanHotRod; the global names after it keep AddSC_kezan's registrations.
// ---------------------------------------------------------------------------------------------------------------------

enum Rod_Enum // also read by spell_gen_radio and spell_gen_stop_playing_current_music below
{
    RADIO_MUSIC                     = 23406,
    GOBLIN_ZONE_MUSIC               = 15962,
};

// zone_hillsbrad_scene.cpp: one creature_text line to this player only (Legion's creature_text has no personal range; a
// say from a personal summon reaches every player around)
void TalkToPlayer(Creature* speaker, uint8 group, Player* player);

namespace KezanHotRod
{
    enum HotRodData
    {
        NPC_HOT_ROD                     = 34840,

        // 66301 "Rolling with my Homies: Hot Rod - Knockback": knock back 90/90 in a cone (TARGET_UNIT_CONE_ENTRY), its
        // targets limited by Legion's conditions 13/1/66301 to the Kezan Citizens 35063 / 35075 and the Hired Looters 35234
        SPELL_HOT_ROD_KNOCKBACK         = 66301,

        HOT_ROD_KNOCKBACK_INTERVAL      = 500,
    };

    // 34840 Hot Rod: summoned by the Keys to the Hot Rod (46856 -> 66393, SummonProperties 827: a minion vehicle the player
    // drives from seat 0, CAN_CONTROL; Unit::_ExitVehicle despawns it 200 ms after he gets out). Replaces Legion's SmartAI
    // rows on 34840 (2026_12_24_20): their PASSENGER_REMOVED casts made the player summon three more permanent homie copies
    // on every exit, and their SET_DATA rows went to 34957-34959, whose SmartAI never runs (ScriptName wins).
    // - The radio is the driver's to switch on: the 66299 Radio button on the car's bar (spell4, spell_gen_radio; Wowhead
    //   14071 2010-12-11 [+44] "Don't forget to turn on your radio"). The zone music comes back when he gets out (what
    //   90247 Stop Playing Current Music does through spell_gen_stop_playing_current_music).
    // - While the car drives forward, the driver casts 66301 every 500 ms, at any time, not only during Robbing Hoods:
    //   Wowhead 14071 2010-12-11 [+44] "run over citizens", 2011-01-04 [+9]. The cone reaches the citizens and looters only
    //   (conditions); the looters' side is npc_kezan_hired_looter. The driver casts it (as MoP) so a looter knows
    //   whose quest the hit is for.
    // 66301's cone is 8 degrees wide (SpellTargetRestrictions ConeDegrees 8: +-4 degrees from the driver's seat, 12 yd), so a
    // car driven into a looter or citizen hit him only when he stood dead ahead of the seat. Mostly it missed: the looter,
    // hostile, turned on the car and his first hit ended the ride (66392's aura interrupt flags include TAKE_DAMAGE and
    // DIRECT_DAMAGE, 7.3.5 DB2; since 2026-12-05 SpellMgr strips those so only the car's death ends the ride), so Robbing
    // Hoods by car threw the player out instead of handing him the loot. Now whoever
    // the car is about to touch is run over too (ours): checked every 100 ms, a body in the car's path, from just behind its
    // centre to one check's travel ahead of its front (run speed with Punch It: up to ~3 yd per check), within the two bodies'
    // reach plus 0.5 yd to either side of its heading. Same three entries as conditions 13/1/66301, only those the driver can see.
    float const HOT_ROD_RUN_OVER_MARGIN     = 0.5f;
    uint32 const HOT_ROD_RUN_OVER_INTERVAL  = 100;
    uint32 const HOT_ROD_RUN_OVER_COOLDOWN  = 1000;    // the same body is not knocked again within 1 s

    void CollectRunOver(Creature* car, Player* driver, float lookAhead, std::vector<Creature*>& out)
    {
        std::list<Creature*> nearby;
        for (uint32 entry : { 35234u, 35063u, 35075u })   // Hired Looter, Kezan Citizen x2 (conditions 13/1/66301)
            car->GetCreatureListWithEntryInGridAppend(nearby, entry, 15.0f);

        float const cosO = std::cos(car->GetOrientation());
        float const sinO = std::sin(car->GetOrientation());
        for (Creature* target : nearby)
        {
            if (!target->IsAlive() || target->IsInEvadeMode() || !target->InSamePhase(driver) || !driver->canSeeOrDetect(target))
                continue;

            float const dx = target->GetPositionX() - car->GetPositionX();
            float const dy = target->GetPositionY() - car->GetPositionY();
            float const along = dx * cosO + dy * sinO;           // ahead of the car's centre along its heading
            float const side = std::fabs(dy * cosO - dx * sinO); // off its line
            float const reach = car->GetCombatReach() + target->GetCombatReach() + HOT_ROD_RUN_OVER_MARGIN;
            if (along < -car->GetCombatReach() || along > reach + lookAhead || side > reach)
                continue;

            if (std::find(out.begin(), out.end(), target) == out.end())
                out.push_back(target);
        }
    }

    struct npc_hot_rodAI : public ScriptedAI
    {
        npc_hot_rodAI(Creature* creature) : ScriptedAI(creature), _knockTimer(0), _runOverTimer(0) { }

        // the driver charms the car (seat 0 CAN_CONTROL): CreatureAI::OnCharmed would switch this AI off
        void OnCharmed(bool /*apply*/) override { }
        void AttackStart(Unit* /*who*/) override { }
        void EnterCombat(Unit* /*who*/) override { }
        void MoveInLineOfSight(Unit* /*who*/) override { }
        void EnterEvadeMode() override { }

        void PassengerBoarded(Unit* who, int8 seatId, bool apply) override
        {
            Player* player = who->ToPlayer();
            if (!player || seatId != 0)
                return;

            if (apply)
            {
                _driverGuid = player->GetGUID();
                _knockTimer = HOT_ROD_KNOCKBACK_INTERVAL;
                _runOverTimer = HOT_ROD_RUN_OVER_INTERVAL;
            }
            else
            {
                _driverGuid.Clear();
                _lastRunOver.clear();
                player->PlayDistanceSound(GOBLIN_ZONE_MUSIC, player);
            }
        }

        // read by spell_kezan_hot_rod_knockback while the knockback picks its targets (same call stack as the cast below)
        std::vector<Creature*> const& GetPendingRunOver() const { return _pendingRunOver; }

        void UpdateAI(uint32 diff) override
        {
            if (_driverGuid.IsEmpty())
                return;

            _now += diff;
            _knockTimer = _knockTimer > diff ? _knockTimer - diff : 0;
            _runOverTimer = _runOverTimer > diff ? _runOverTimer - diff : 0;
            if (_knockTimer && _runOverTimer)
                return;

            Player* driver = ObjectAccessor::GetPlayer(*me, _driverGuid);
            if (!driver || driver->GetVehicleBase() != me)
            {
                _driverGuid.Clear();
                return;
            }

            bool const forward = me->HasUnitMovementFlag(MOVEMENTFLAG_FORWARD);

            if (!_runOverTimer)
            {
                _runOverTimer = HOT_ROD_RUN_OVER_INTERVAL;
                if (forward)
                {
                    std::vector<Creature*> touched;
                    float const lookAhead = me->GetSpeed(MOVE_RUN) * HOT_ROD_RUN_OVER_INTERVAL / float(IN_MILLISECONDS);
                    CollectRunOver(me, driver, lookAhead, touched);
                    for (Creature* target : touched)
                    {
                        auto itr = _lastRunOver.find(target->GetGUID());
                        if (itr != _lastRunOver.end() && _now - itr->second < HOT_ROD_RUN_OVER_COOLDOWN)
                            continue;
                        _lastRunOver[target->GetGUID()] = _now;
                        _pendingRunOver.push_back(target);
                    }

                    if (!_pendingRunOver.empty())
                    {
                        driver->CastSpell(driver, SPELL_HOT_ROD_KNOCKBACK, true);
                        _pendingRunOver.clear();
                        _knockTimer = HOT_ROD_KNOCKBACK_INTERVAL;
                        return;
                    }
                }
            }

            if (!_knockTimer)
            {
                _knockTimer = HOT_ROD_KNOCKBACK_INTERVAL;
                if (forward)
                    driver->CastSpell(driver, SPELL_HOT_ROD_KNOCKBACK, true);
            }
        }

    private:
        ObjectGuid _driverGuid;
        uint32 _knockTimer;
        uint32 _runOverTimer;
        uint32 _now = 0;
        std::vector<Creature*> _pendingRunOver;
        std::map<ObjectGuid, uint32> _lastRunOver;
    };

    class npc_hot_rod : public CreatureScript
    {
    public:
        npc_hot_rod() : CreatureScript("npc_hot_rod") { }

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_hot_rodAI(creature);
        }
    };

    // 66301: adds the bodies the car's AI found in its path (CollectRunOver) to the cone's own targets. A looter hit twice in
    // one cast is listed once; a looter whose loot was handed over is dead, so a later hit gives nothing (npc_kezan_hired_looter).
    class spell_kezan_hot_rod_knockback : public SpellScriptLoader
    {
    public:
        spell_kezan_hot_rod_knockback() : SpellScriptLoader("spell_kezan_hot_rod_knockback") { }

        class spell_kezan_hot_rod_knockback_SpellScript : public SpellScript
        {
            PrepareSpellScript(spell_kezan_hot_rod_knockback_SpellScript);

            void AddRunOver(std::list<WorldObject*>& targets)
            {
                Unit* caster = GetCaster();
                Creature* car = caster && caster->GetVehicleBase() ? caster->GetVehicleBase()->ToCreature() : nullptr;
                if (!car || car->GetEntry() != NPC_HOT_ROD || !car->IsAIEnabled)
                    return;

                npc_hot_rodAI* ai = dynamic_cast<npc_hot_rodAI*>(car->AI());
                if (!ai)
                    return;

                for (Creature* target : ai->GetPendingRunOver())
                    if (target->IsInWorld() && target->IsAlive() && std::find(targets.begin(), targets.end(), target) == targets.end())
                        targets.push_back(target);
            }

            void Register() override
            {
                OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_kezan_hot_rod_knockback_SpellScript::AddRunOver, EFFECT_0, TARGET_UNIT_CONE_ENTRY);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_kezan_hot_rod_knockback_SpellScript();
        }
    };

    enum HomieData
    {
        // quest_objectives 14071 by StorageIndex: 0 "Keys to the Hot Rod used" (48323, 66393's credit), 1 Izzy (34959),
        // 2 Ace (34957), 3 Gobber (34958)
        HOMIE_STORAGE_HOT_ROD_USED      = 0,

        NPC_IZZY_STATIC                 = 34890,
        NPC_ACE_STATIC                  = 34892,
        NPC_GOBBER_STATIC               = 34954,

        NPC_ACE_COPY                    = 34957,
        NPC_GOBBER_COPY                 = 34958,
        NPC_IZZY_COPY                   = 34959,

        SPELL_SUMMON_ACE_COPY           = 66597,
        SPELL_SUMMON_GOBBER_COPY        = 66599,
        SPELL_SUMMON_IZZY_COPY          = 66600,

        // spell_area 14071 (2026_12_22_14): 49416 sees Ace (invisibility 7, 66403), 49417 Gobber (8, 66404), 60922 Izzy (9, 66405)
        SPELL_DETECT_ACE                = 49416,
        SPELL_DETECT_GOBBER             = 49417,
        SPELL_DETECT_IZZY               = 60922,
    };

    float const HOMIE_PICKUP_RANGE = 10.0f;

    struct HomieInfo
    {
        uint32 staticEntry;
        uint32 copyEntry;
        int8 storageIndex;      // 14071 objective
        uint32 summonSpell;     // pickup summon (SummonProperties 2021: MINIPET, personal)
        uint32 detectSpell;
    };

    HomieInfo const homieInfo[3] =
    {
        { NPC_ACE_STATIC,    NPC_ACE_COPY,    2, SPELL_SUMMON_ACE_COPY,    SPELL_DETECT_ACE    },
        { NPC_GOBBER_STATIC, NPC_GOBBER_COPY, 3, SPELL_SUMMON_GOBBER_COPY, SPELL_DETECT_GOBBER },
        { NPC_IZZY_STATIC,   NPC_IZZY_COPY,   1, SPELL_SUMMON_IZZY_COPY,   SPELL_DETECT_IZZY   },
    };

    HomieInfo const* GetHomieInfo(uint32 entry)
    {
        for (HomieInfo const& info : homieInfo)
            if (info.staticEntry == entry || info.copyEntry == entry)
                return &info;
        return nullptr;
    }

    // 34892 Ace, 34954 Gobber, 34890 Izzy: the homies waiting at their spots for Rolling with my Homies (14071), seen only
    // through the quest's detection auras (spell_area, 2026_12_22_14). Legion's version picked a homie up whenever any
    // vehicle came within 10 yd, whether its driver could see him or had him already (a new copy on every pass, the
    // invisible homie included), and never on foot.
    // Now (Wowhead 14071 2010-12-07 [+4] "You do have to start the car, but do not need to be in it to pick up";
    // 2012-11-23 [+4]): a player on 14071 who can see the homie picks him up within 10 yd, from the Hot Rod or on foot once
    // he has started the car (objective "Keys to the Hot Rod used"). The pickup credits the objective, drops that homie's
    // detection (its spell_area condition keeps it off from then on: the static homie vanishes for him) and summons the copy
    // that rides along (npc_roling_friends_guard). MoP.
    struct npc_roling_friendsAI : public ScriptedAI
    {
        npc_roling_friendsAI(Creature* creature) : ScriptedAI(creature) { }

        void Reset() override { }
        void UpdateAI(uint32 /*diff*/) override { }

        void MoveInLineOfSight(Unit* who) override
        {
            Player* player = who->ToPlayer();
            if (!player)
            {
                // the Hot Rod itself: its driver
                if (who->GetEntry() != NPC_HOT_ROD || !who->GetVehicleKit())
                    return;
                if (Unit* driver = who->GetVehicleKit()->GetPassenger(0))
                    player = driver->ToPlayer();
                if (!player)
                    return;
            }

            if (!me->IsWithinDistInMap(player, HOMIE_PICKUP_RANGE))
                return;

            if (player->GetQuestStatus(QUEST_ROLLING_WITH_MY_HOMIES) != QUEST_STATUS_INCOMPLETE)
                return;

            HomieInfo const* info = GetHomieInfo(me->GetEntry());
            Quest const* quest = sQuestDataStore->GetQuestTemplate(QUEST_ROLLING_WITH_MY_HOMIES);
            if (!info || !quest)
                return;

            // from the Hot Rod (driver's seat), or on foot once the car has been started
            if (Unit* vehicle = player->GetVehicleBase())
            {
                if (vehicle->GetEntry() != NPC_HOT_ROD)
                    return;
            }
            else if (!player->GetQuestObjectiveData(quest, HOMIE_STORAGE_HOT_ROD_USED))
                return;

            // only a homie he can see (his detection aura for this homie is on), and only once
            if (!player->canSeeOrDetect(me) || player->GetQuestObjectiveData(quest, info->storageIndex))
                return;

            player->KilledMonsterCredit(info->copyEntry);
            player->RemoveAurasDueToSpell(info->detectSpell);
            player->CastSpell(player, info->summonSpell, true);
        }
    };

    class npc_roling_friends : public CreatureScript
    {
    public:
        npc_roling_friends() : CreatureScript("npc_roling_friends") { }

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_roling_friendsAI(creature);
        }
    };

    enum HomieFollowData
    {
        MAP_KEZAN                       = 648,
        ZONE_KEZAN                      = 4737,
        QUEST_DO_IT_YOURSELF            = 14070,

        // the four deadbeats of Do it Yourself; they give up at 0-20 % health (SmartAI, 2026_12_22_03)
        NPC_BRUNO_FLAMERETARDANT        = 34835,
        NPC_FRANKIE_GEARSLIPPER         = 34876,
        NPC_JACK_THE_HAMMER             = 34877,
        NPC_SUDSY_MAGEE                 = 34878,

        // creature_text 34957 Ace / 34959 Izzy (Legion's groups; Gobber 34958 has none)
        TALK_HOMIE_TAUNT                = 0,
        TALK_HOMIE_AGGRO                = 1,
        TALK_HOMIE_DEATHWING            = 2,

        // for the football scripts (C-K2): after Deathwing flies over, Ace and Izzy say their group 2 line (wiki 24503)
        ACTION_HOMIES_DEATHWING_LINES   = 3,
    };

    float const HOMIE_FOLLOW_DIST           = 2.5f;
    float const HOMIE_RESUMMON_RANGE        = 100.0f;   // a copy further away (teleport, graveyard) is replaced
    float const HOMIE_DEADBEAT_RANGE        = 40.0f;
    float const HOMIE_SURRENDER_FLOOR_PCT   = 21.0f;    // Gobber leaves the give-up blow (0-20 %) to the player
    uint32 const HOMIE_CHECK_INTERVAL       = 500;
    uint32 const HOMIE_WATCH_INTERVAL       = 2000;

    // Hot Rod seats (vehicle 448: seat 0 driver, 1-3 passengers) and the copies' resummon spells (SummonProperties 2021)
    int8 GetHomieSeat(uint32 copyEntry)
    {
        switch (copyEntry)
        {
            case NPC_ACE_COPY:    return 1;
            case NPC_GOBBER_COPY: return 2;
            case NPC_IZZY_COPY:   return 3;
            default:              return -1;
        }
    }

    uint32 GetHomieResummonSpell(uint32 copyEntry)
    {
        switch (copyEntry)
        {
            case NPC_ACE_COPY:    return 66644;
            case NPC_GOBBER_COPY: return 66645;
            case NPC_IZZY_COPY:   return 66646;
            default:              return 0;
        }
    }

    // From the first pickup (14071 taken) until Do it Yourself (14070) is handed in, in Kezan.
    bool IsHomieRideAlongState(Player* player)
    {
        return player->GetMapId() == MAP_KEZAN && player->GetZoneId() == ZONE_KEZAN &&
            player->GetQuestStatus(QUEST_ROLLING_WITH_MY_HOMIES) != QUEST_STATUS_NONE &&
            player->GetQuestStatus(QUEST_DO_IT_YOURSELF) != QUEST_STATUS_REWARDED;
    }

    // 14071 handed in and 14070 not yet: the beat-downs (Gobber helps).
    bool IsHomieBeatDownState(Player* player)
    {
        return IsHomieRideAlongState(player) && player->GetQuestStatus(QUEST_ROLLING_WITH_MY_HOMIES) == QUEST_STATUS_REWARDED;
    }

    bool IsKezanDeadbeat(Unit const* unit)
    {
        if (!unit || !unit->IsCreature())
            return false;

        switch (unit->GetEntry())
        {
            case NPC_BRUNO_FLAMERETARDANT:
            case NPC_FRANKIE_GEARSLIPPER:
            case NPC_JACK_THE_HAMMER:
            case NPC_SUDSY_MAGEE:
                return true;
            default:
                return false;
        }
    }

    void DismissKezanHomies(Player* player)
    {
        std::list<Creature*> homies;
        for (HomieInfo const& info : homieInfo)
            player->GetAllMinionsByEntry(homies, info.copyEntry);

        for (Creature* homie : homies)
            if (TempSummon* summon = homie->ToTempSummon())
                summon->UnSummon();
    }

    int32 const homieSeatEmotes[6] = { 273, 274, 11, 5, 25, 1 };        // Legion's npc_roling_friends_guard (Ace, Izzy)
    int32 const gobberSeatEmotes[6] = { 463, 20, 15, 1, 11, 440 };      // (Gobber)

    // 34957 Ace, 34958 Gobber, 34959 Izzy: the player's own copies (pickup 66597 / 66599 / 66600, resummon 66644-66646;
    // SummonProperties 2021: MINIPET, personal, permanent, IMMUNE_TO_PC | IMMUNE_TO_NPC, Spell::EffectSummonType).
    // Sources: Wowhead 14071 2010-12-08 [+4] ("Ace, Gobber & Izzy will become your companions until you turn in the quest
    // Do It Yourself. Gobber will assist you with most of the beat-downs ... Once you turn in Do It Yourself they will
    // disappear"); wiki 14070 (Sassy: "you three make sure you tag along with $n and help him", Legion's SmartAI 34668 id 3
    // says it; Ace and Izzy cheer). Legion's script seated a copy only when it was summoned beside a driver (the MINIPET
    // summon then ran EnterEvadeMode -> MoveFollow on the boarding copy), let none of them fight (IMMUNE_TO_NPC) and never
    // sent them away. Now, in Kezan between the first pickup and the 14070 hand-in:
    // - they take their seats (Ace 1, Gobber 2, Izzy 3) whenever their player sits in a Hot Rod, get out with him (the car
    //   despawns 200 ms after its driver leaves, Unit::_ExitVehicle) and otherwise follow him on foot, Ace on his left,
    //   Gobber behind, Izzy on his right; seated they gesture as in Legion's script;
    // - after 14071 is handed in, when the player fights one of the four deadbeats, Ace and Izzy say a line each (to him
    //   only: TalkToPlayer) and Gobber fights the deadbeat, never below 21 % (the deadbeat's give-up blow is the player's),
    //   and stops when it gives up (faction 35) or the fight ends; Ace and Izzy only cheer;
    // - they are resummoned after a relog, death or teleport and removed at the 14070 hand-in (player_kezan_homie_followers).
    // Timings, the follow places, Gobber's 21 % floor and the line choice are ours (MoP).
    struct npc_roling_friends_guardAI : public ScriptedAI
    {
        npc_roling_friends_guardAI(Creature* creature) : ScriptedAI(creature), _checkTimer(HOMIE_CHECK_INTERVAL), _emoteTimer(0),
            _talkTimer(0), _talkGroup(0), _boardWait(0), _formationSet(false) { }

        // a copy cannot be hurt (Legion's "god mode", kept)
        void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
        {
            damage = 0;
        }

        // the evade of the MINIPET summon (and any later one) starts a stock follow: take our place again
        void Reset() override
        {
            _formationSet = false;
        }

        void OnCharmed(bool /*apply*/) override { }
        void MoveInLineOfSight(Unit* /*who*/) override { }
        void AttackStart(Unit* /*who*/) override { }    // Gobber fights only through Check()

        void DamageDealt(Unit* victim, uint32& damage, DamageEffectType /*damageType*/) override
        {
            if (!IsKezanDeadbeat(victim))
                return;

            uint32 floor = victim->CountPctFromMaxHealth(HOMIE_SURRENDER_FLOOR_PCT);
            uint32 health = victim->GetHealth();
            if (damage >= health || health - damage < floor)
                damage = health > floor ? health - floor : 0;
        }

        void DoAction(int32 const action) override
        {
            if (action != ACTION_HOMIES_DEATHWING_LINES)
                return;

            // wiki 24503: Ace, then Izzy (timing ours)
            if (me->GetEntry() == NPC_ACE_COPY)
                QueueTalk(TALK_HOMIE_DEATHWING, 4000);
            else if (me->GetEntry() == NPC_IZZY_COPY)
                QueueTalk(TALK_HOMIE_DEATHWING, 7000);
        }

        void UpdateAI(uint32 diff) override
        {
            Player* owner = GetOwnerPlayer();
            if (!owner || !owner->IsInWorld() || owner->GetMapId() != me->GetMapId())
                return;

            if (_boardWait)
                _boardWait = _boardWait > diff ? _boardWait - diff : 0;

            if (_talkTimer)
            {
                if (_talkTimer <= diff)
                {
                    _talkTimer = 0;
                    TalkToPlayer(me, _talkGroup, owner);
                }
                else
                    _talkTimer -= diff;
            }

            if (me->GetVehicle())
            {
                if (_emoteTimer <= diff)
                {
                    me->HandleEmoteCommand(me->GetEntry() == NPC_GOBBER_COPY ? gobberSeatEmotes[urand(0, 5)] : homieSeatEmotes[urand(0, 5)]);
                    _emoteTimer = urand(4000, 8000);
                }
                else
                    _emoteTimer -= diff;
            }

            if (_checkTimer <= diff)
            {
                _checkTimer = HOMIE_CHECK_INTERVAL;
                Check(owner);
            }
            else
                _checkTimer -= diff;

            if (Unit* victim = me->getVictim())
            {
                if (!victim->IsAlive() || me->GetVehicle() || !owner->IsValidAttackTarget(victim))
                    StopFight(owner);
                else
                    DoMeleeAttackIfReady();
            }
        }

    private:
        Player* GetOwnerPlayer() const
        {
            if (TempSummon const* summon = me->ToTempSummon())
                if (Unit* summoner = summon->GetSummoner())
                    return summoner->ToPlayer();
            return nullptr;
        }

        float GetFollowAngleForHomie() const
        {
            switch (me->GetEntry())
            {
                case NPC_ACE_COPY:  return float(M_PI) / 2.0f;
                case NPC_IZZY_COPY: return float(M_PI) * 1.5f;
                default:            return float(M_PI);
            }
        }

        void QueueTalk(uint8 group, uint32 delay)
        {
            _talkGroup = group;
            _talkTimer = delay;
        }

        void FollowOwner(Player* owner)
        {
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveFollow(owner, HOMIE_FOLLOW_DIST, GetFollowAngleForHomie());
            _formationSet = true;
        }

        // The deadbeat the player is fighting: his melee victim, his selected target, or one near him, each alive, near,
        // still a valid target for him (a deadbeat that gave up is faction 35) and with the player on its threat list - not
        // "its victim is the player": a deadbeat held by the player's pet, or turned on Gobber, is still the player's fight
        // (Wowhead 14071 [+4] "Gobber will assist you with most of the beat-downs"; MoP tests IsInCombatWith(owner)).
        Creature* FindDeadbeatFight(Player* owner) const
        {
            if (!owner->isInCombat())
                return nullptr;

            auto onThreatList = [owner](Unit* unit) -> bool
            {
                for (HostileReference* ref : unit->getThreatManager().getThreatList())
                    if (ref->getUnitGuid() == owner->GetGUID())
                        return true;
                return false;
            };

            auto fits = [owner, &onThreatList](Unit* unit) -> bool
            {
                return IsKezanDeadbeat(unit) && unit->IsAlive() && unit->isInCombat() &&
                    unit->IsWithinDistInMap(owner, HOMIE_DEADBEAT_RANGE) && owner->IsValidAttackTarget(unit) &&
                    onThreatList(unit);
            };

            if (Unit* victim = owner->getVictim())
                if (fits(victim))
                    return victim->ToCreature();

            if (Unit* selected = ObjectAccessor::GetUnit(*owner, owner->GetSelection()))
                if (fits(selected))
                    return selected->ToCreature();

            for (uint32 entry : { uint32(NPC_BRUNO_FLAMERETARDANT), uint32(NPC_FRANKIE_GEARSLIPPER), uint32(NPC_JACK_THE_HAMMER), uint32(NPC_SUDSY_MAGEE) })
            {
                std::list<Creature*> deadbeats;
                owner->GetCreatureListWithEntryInGrid(deadbeats, entry, HOMIE_DEADBEAT_RANGE);
                for (Creature* deadbeat : deadbeats)
                    if (fits(deadbeat))
                        return deadbeat;
            }

            return nullptr;
        }

        void Board(Unit* hotRod)
        {
            if (_boardWait || !me->IsWithinDistInMap(hotRod, HOMIE_RESUMMON_RANGE))
                return;

            Vehicle* kit = hotRod->GetVehicleKit();
            int8 seat = GetHomieSeat(me->GetEntry());
            if (!kit || seat < 0 || !kit->HasEmptySeat(seat))
                return;

            _boardWait = 2000;  // the join is a delayed event (VehicleJoinEvent): don't ask again meanwhile
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveIdle();
            me->EnterVehicle(hotRod, seat);
        }

        void StartFight(Unit* target)
        {
            // the MINIPET summon is IMMUNE_TO_NPC, which Unit::_IsValidAttackTarget refuses against a creature
            me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
            if (me->Attack(target, true))
                me->GetMotionMaster()->MoveChase(target);
        }

        void StopFight(Player* owner)
        {
            me->AttackStop();
            me->CombatStop(true);
            me->DeleteThreatList();
            me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC);
            if (!me->GetVehicle())
                FollowOwner(owner);
        }

        void Check(Player* owner)
        {
            if (!IsHomieRideAlongState(owner))
                return;             // player_kezan_homie_followers sends us away

            // a copy left behind (the player drove off) keeps moving: its cell would not update otherwise
            if (!me->isActiveObject())
                me->setActive(true);

            Unit* ownerVehicle = owner->GetVehicleBase();
            Unit* hotRod = ownerVehicle && ownerVehicle->GetEntry() == NPC_HOT_ROD ? ownerVehicle : nullptr;

            if (Vehicle* seat = me->GetVehicle())
            {
                if (seat->GetBase() != hotRod)
                    me->ExitVehicle();
                return;
            }

            if (hotRod)
            {
                if (me->getVictim())
                    StopFight(owner);
                Board(hotRod);
                return;
            }

            if (IsHomieBeatDownState(owner))
            {
                Creature* deadbeat = FindDeadbeatFight(owner);
                if (!deadbeat)
                    _lastDeadbeatGuid.Clear();
                else if (deadbeat->GetGUID() != _lastDeadbeatGuid)
                {
                    // a new beat-down: Ace shouts first, then Izzy (Gobber has no lines)
                    _lastDeadbeatGuid = deadbeat->GetGUID();
                    if (me->GetEntry() == NPC_ACE_COPY)
                        QueueTalk(TALK_HOMIE_AGGRO, 1000);
                    else if (me->GetEntry() == NPC_IZZY_COPY)
                        QueueTalk(TALK_HOMIE_TAUNT, 3500);
                }

                if (me->GetEntry() == NPC_GOBBER_COPY)
                {
                    if (deadbeat)
                    {
                        if (me->getVictim() != deadbeat)
                            StartFight(deadbeat);
                        return;
                    }

                    if (me->getVictim())
                        StopFight(owner);
                }
            }
            else if (me->getVictim())
                StopFight(owner);

            if (!me->getVictim() && (!_formationSet || me->GetMotionMaster()->GetCurrentMovementGeneratorType() != FOLLOW_MOTION_TYPE))
                FollowOwner(owner);
        }

        uint32 _checkTimer;
        uint32 _emoteTimer;
        uint32 _talkTimer;
        uint8 _talkGroup;
        uint32 _boardWait;
        bool _formationSet;
        ObjectGuid _lastDeadbeatGuid;
    };

    class npc_roling_friends_guard : public CreatureScript
    {
    public:
        npc_roling_friends_guard() : CreatureScript("npc_roling_friends_guard") { }

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_roling_friends_guardAI(creature);
        }
    };

    // Keeps a player's homie copies between the first pickup of 14071 and the 14070 hand-in, in Kezan: resummons a
    // missing, dead or far (> 100 yd, not seated) copy with 66644-66646 and keeps one of each (while 14071 is still in
    // progress, only the homies already picked up), and removes them all when 14071 is abandoned or 14070 handed in.
    // Checked on the player's update every 2 s per player, after the cheap map/zone test. (MoP.)
    class player_kezan_homie_followers : public PlayerScript
    {
    public:
        player_kezan_homie_followers() : PlayerScript("player_kezan_homie_followers") { }

        void OnUpdate(Player* player, uint32 /*diff*/) override
        {
            if (player->GetMapId() != MAP_KEZAN || player->GetZoneId() != ZONE_KEZAN)
                return;

            uint32 const now = getMSTime();
            {
                std::lock_guard<std::mutex> lock(_lock);
                uint32& last = _lastCheck[player->GetGUID()];
                if (last && getMSTimeDiff(last, now) < HOMIE_WATCH_INTERVAL)
                    return;
                last = now;
            }

            if (!player->IsInWorld() || player->IsBeingTeleported())
                return;

            if (!IsHomieRideAlongState(player))
            {
                DismissKezanHomies(player);
                return;
            }

            if (!player->IsAlive() || player->isInFlight())
                return;

            Quest const* quest = sQuestDataStore->GetQuestTemplate(QUEST_ROLLING_WITH_MY_HOMIES);
            if (!quest)
                return;

            bool const rewarded = player->GetQuestStatus(QUEST_ROLLING_WITH_MY_HOMIES) == QUEST_STATUS_REWARDED;
            for (HomieInfo const& info : homieInfo)
            {
                // while 14071 is in progress only a homie already picked up comes back; the others still wait at their spots
                if (!rewarded && !player->GetQuestObjectiveData(quest, info.storageIndex))
                    continue;

                std::list<Creature*> copies;
                player->GetAllMinionsByEntry(copies, info.copyEntry);

                Creature* keep = nullptr;
                for (Creature* copy : copies)
                {
                    bool usable = copy->IsAlive() && (copy->GetVehicle() || copy->IsWithinDistInMap(player, HOMIE_RESUMMON_RANGE));
                    if (usable && !keep)
                        keep = copy;
                    else if (TempSummon* summon = copy->ToTempSummon())
                        summon->UnSummon();
                }

                if (!keep)
                    player->CastSpell(player, GetHomieResummonSpell(info.copyEntry), true);
            }
        }

        void OnQuestReward(Player* player, Quest const* quest) override
        {
            // "Once you turn in Do It Yourself they will disappear"
            if (quest->GetQuestId() == QUEST_DO_IT_YOURSELF)
                DismissKezanHomies(player);
        }

        void OnQuestAbandon(Player* player, Quest const* quest) override
        {
            if (quest->GetQuestId() == QUEST_ROLLING_WITH_MY_HOMIES)
                DismissKezanHomies(player);
        }

        void OnLogout(Player* player) override
        {
            std::lock_guard<std::mutex> lock(_lock);
            _lastCheck.erase(player->GetGUID());
        }

    private:
        std::mutex _lock;
        std::unordered_map<ObjectGuid, uint32> _lastCheck;
    };
} // namespace KezanHotRod

using KezanHotRod::npc_roling_friends;
using KezanHotRod::npc_roling_friends_guard;

#include "SmartAI.h"

namespace KezanHotRod
{
    enum HiredLooterData
    {
        NPC_HIRED_LOOTER                = 35234,
        ITEM_STOLEN_LOOT                = 47530,
        STOLEN_LOOT_REQUIRED            = 12,
    };

    uint32 const LOOTER_CALM_TIME           = 3000;
    uint32 const LOOTER_BAG_ERROR_INTERVAL  = 5000;

    // 35234 Hired Looter: keeps its SmartAI (Torch Toss, TDB's row 0) and adds the Hot Rod's side of Robbing Hoods (14121).
    // What the player should see (quest text "Use your Hot Rod to run over Hired Looters", Megs' hint BT 48844; Wowhead
    // 14121 2010-12-29 [+3] "push into them"; the loot goes straight to the bags): a looter hit by the car's cone (66301,
    // cast by the driver, npc_hot_rod) while the driver is on 14121 and still needs Stolen Loot dies and one Stolen Loot
    // 47530 goes into his bags. Legion had no Hot Rod caster at all (npc_hot_rod unregistered) and its dormant version
    // killed the looter after AddItem without a quest-count or bag check (the loot was lost with full bags).
    // Ours (MoP): with full bags the looter is only pushed and the
    // bag-full error shows at most once per looter every 5 s; any other hit only pushes him: if he is fighting someone
    // else (a player on foot) that fight goes on, otherwise the driver's and car's threat is dropped, he leaves the fight if
    // nobody else is on his list, evades if he turns on the driver or car within 3 s and walks back to his spot after 3 s.
    // He dies by his own hand with no loot recipient: no corpse loot or XP on top of the item (Legion's dormant script used
    // Bloody Explosion 3240, a self-kill, too). On foot the quest works as before (creature_loot 47530, quest-only).
    struct npc_kezan_hired_looterAI : public SmartAI
    {
        npc_kezan_hired_looterAI(Creature* creature) : SmartAI(creature), _homeTimer(0), _calmTimer(0), _bagErrorTimer(0) { }

        void Reset() override
        {
            SmartAI::Reset();
            _homeTimer = 0;
            _calmTimer = 0;
        }

        void SpellHit(Unit* caster, SpellInfo const* spellInfo) override
        {
            SmartAI::SpellHit(caster, spellInfo);

            if (spellInfo->Id != SPELL_HOT_ROD_KNOCKBACK || !me->IsAlive())
                return;

            Player* player = caster->ToPlayer();
            if (!player)
                return;

            if (player->GetQuestStatus(QUEST_ROBBING_HOODS) == QUEST_STATUS_INCOMPLETE && !player->HasItemCount(ITEM_STOLEN_LOOT, STOLEN_LOOT_REQUIRED))
            {
                ItemPosCountVec dest;
                InventoryResult msg = player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, ITEM_STOLEN_LOOT, 1);
                if (msg == EQUIP_ERR_OK)
                {
                    if (player->AddItem(ITEM_STOLEN_LOOT, 1))
                    {
                        me->SetLootRecipient(nullptr);
                        me->Kill(me, false);
                        return;
                    }
                }
                else if (!_bagErrorTimer)
                {
                    player->SendEquipError(msg, nullptr, nullptr, ITEM_STOLEN_LOOT);
                    _bagErrorTimer = LOOTER_BAG_ERROR_INTERVAL;
                }
            }
            else if (player->GetVehicleBase() && player->GetVehicleBase()->GetEntry() == NPC_HOT_ROD)
            {
                // user decision (2026-12-05): the Hot Rod keeps running looters over once the loot is no longer needed
                // (quest done, never taken, or all 12 carried); no item, no corpse loot or XP, as above
                me->SetLootRecipient(nullptr);
                me->Kill(me, false);
                return;
            }

            // only pushed aside
            Unit* vehicle = player->GetVehicleBase();
            Unit* victim = me->getVictim();
            if (victim && victim != player && victim != vehicle)
                return;     // he keeps his fight with someone on foot

            // -101: below -100 % Legion removes the reference (ThreatContainer::modifyThreatPercent); -100 would keep it at 0
            me->getThreatManager().modifyThreatPercent(player, -101);
            if (vehicle)
                me->getThreatManager().modifyThreatPercent(vehicle, -101);
            if (me->getThreatManager().isThreatListEmpty())
            {
                me->AttackStop();
                me->CombatStop(true);
            }

            _calmDriverGuid = player->GetGUID();
            _calmVehicleGuid = vehicle ? vehicle->GetGUID() : ObjectGuid::Empty;
            _calmTimer = LOOTER_CALM_TIME;
            _homeTimer = LOOTER_CALM_TIME;
        }

        void UpdateAI(uint32 diff) override
        {
            _bagErrorTimer = _bagErrorTimer > diff ? _bagErrorTimer - diff : 0;

            if (_calmTimer)
            {
                _calmTimer = _calmTimer > diff ? _calmTimer - diff : 0;
                Unit* victim = me->getVictim();
                if (victim && me->IsAlive() && (victim->GetGUID() == _calmDriverGuid || victim->GetGUID() == _calmVehicleGuid))
                {
                    _calmTimer = 0;
                    _homeTimer = 0;
                    EnterEvadeMode();
                    return;
                }
            }

            if (_homeTimer)
            {
                if (_homeTimer <= diff)
                {
                    _homeTimer = 0;
                    if (me->IsAlive() && !me->isInCombat())
                        me->GetMotionMaster()->MoveTargetedHome();
                }
                else
                    _homeTimer -= diff;
            }

            SmartAI::UpdateAI(diff);
        }

    private:
        uint32 _homeTimer;
        uint32 _calmTimer;
        uint32 _bagErrorTimer;
        ObjectGuid _calmDriverGuid;
        ObjectGuid _calmVehicleGuid;
    };

    class npc_kezan_hired_looter : public CreatureScript
    {
    public:
        npc_kezan_hired_looter() : CreatureScript("npc_kezan_hired_looter") { }

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_kezan_hired_looterAI(creature);
        }
    };
} // namespace KezanHotRod

/*
    Quest Necessary Roughness id=24502
    Vehicle Bilgewater Buccaneer id=37179 q.24502
*/

enum NecessaryRoughness
{
    NPC_VEH_PHASE_1                 = 37179,    //q24502
    NPC_VEH_PHASE_2                 = 37213,    //q37203
    NPC_PHASE_2_TARGET              = 37203,    //q37203

    TEXT_VEH_ANNOUNCE               = 0,

    EVENT_START_SHARK               = 1,
    EVENT_PLAY_SOUND                = 2,
    EVENT_FAIL                      = 3,
    EVENT_COMPLETE                  = 4,

    SOUND_START                     = 17466,
    SOUND_START_2                   = 17467,

    SPELL_SUMMON_VEH_PHASE_2        = 70075,
    SPELL_REVEHICLE                 = 70065,    // 70075+70065 

    SPELL_SUMMON                    = 69971,    //summon sharks 1. -8288.62 Y: 1479.97 Z: 43.8908
    SPELL_SUMMON_2                  = 69976,    //summon sharks 2. -8273.75 Y: 1484.46 Z: 42.9395
    SPELL_SUMMON_3                  = 69977,    //summon sharks 3. -8288.08 Y: 1487.72 Z: 43.8463
    SPELL_SUMMON_4                  = 69978,    //summon sharks 4. -8281.04 Y: 1477.49 Z: 43.3046
    SPELL_SUMMON_5                  = 69979,    //summon sharks 5. -8281.33 Y: 1490.41 Z: 43.4756
    SPELL_SUMMON_6                  = 69980,    //summon sharks 6. -8295.1 Y: 1484.91 Z: 44.3231
    SPELL_SUMMON_7                  = 69981,    //-8294.66 Y: 1474.68 Z: 44.2946
    SPELL_SUMMON_8                  = 69982,    //-8294.61 Y: 1493.67 Z: 44.6239
    SPELL_DESPAWN_SHARKS            = 69987,

    WAIPOINTS_SUMMON_1              = 371140,
    WAIPOINTS_SUMMON_2              = 371141,
    WAIPOINTS_SUMMON_3              = 371142,
    WAIPOINTS_SUMMON_4              = 371143,
    WAIPOINTS_SUMMON_5              = 371144,
    WAIPOINTS_SUMMON_6              = 371145,
    WAIPOINTS_SUMMON_7              = 371146,
    WAIPOINTS_SUMMON_8              = 371147,

    MAX_SPELL_ENUM                  = 8,
};

int citizen_emotes[6] = {1, 274, 92, 15, 94, 25};
int spell_summon[8] = {SPELL_SUMMON, SPELL_SUMMON_2, SPELL_SUMMON_3, SPELL_SUMMON_4, SPELL_SUMMON_5, SPELL_SUMMON_6, SPELL_SUMMON_7, SPELL_SUMMON_8};
float spawn_coods[8][3] =
{
    {-8288.62f, 1479.97f, 43.8908f},
    {-8273.75f, 1484.46f, 42.9395f},
    {-8288.08f, 1487.72f, 43.8463f},
    {-8281.04f, 1477.49f, 43.3046f},
    {-8281.33f, 1490.41f, 43.4756f},
    {-8295.1f,  1484.91f, 44.3231f},
    {-8294.66f, 1474.68f, 44.2946f},
    {-8294.61f, 1493.67f, 44.6239f},
};

class VehicleTriger : public BasicEvent
{
    public:
        explicit VehicleTriger(Unit *owner, uint32 spell) : _owner(owner), _spell(spell) { }

        bool Execute(uint64 /*currTime*/, uint32 /*diff*/) override
        {
            _owner->CastSpell(_owner, _spell, true);
            return true;
        }

    private:
        Unit *_owner;
        uint32 _spell;
};

// ---------------------------------------------------------------------------------------------------------------------
// 24502 Necessary Roughness / 24503 (28414) Fourth and Goal (C-K2, event brief KA2 E2; data 2026_12_22_16).
// What the player sees:
// - Necessary Roughness: he clicks the parked shredder 48526 next to the pitch and sits in his own Bilgewater Buccaneer 37179
//   (70015, its ride 70016 gives the "get in" credit 48271). The shredder says "Throw your Footbombs at those Steamwheedle
//   Sharks!" to him, and 5 s later eight Steamwheedle Sharks 37114 (his own, nobody else sees them) walk at him from the far
//   end of the pitch; a footbomb (69992 -> 69993) that lands on one drops it and counts it. When none is left (all hit, or
//   gone after 2 min) a new set walks in 2 s later, until he has eight. He hands the quest in from the tracker, seated.
// - Fourth and Goal (pop-up after the hand-in, or the Coach): taken from the pop-up while still seated (the shredder waits up
//   to 60 s for his answer), he goes straight from it into the kicking shredder 37213 (70075) on the same spot; taken later
//   (or 28414 from the Coach) he is set down at the parked shredder's spot facing the far goal and 1 s later sits in 37213.
//   37213 always stands on the kick spot facing the goal before he boards it (its seat camera is placed from that facing,
//   aimed at the smokestacks: CameraMode 129). Coach Crosscheck tells him
//   "Kick the Footbomb between the smokestacks up and behind the opposing goal!" (to him only). A kick (70051 -> 70052) aimed
//   through the smokestacks and long enough scores when the ball gets there; the ground shakes, Deathwing flies over the
//   pitch (his own copy of Legion's Deathwing 423070, path 423070, his yell), Ace and Izzy (if still with him) say their
//   lines, and 6 s after the goal he is put down. He hands the quest in to the Coach.
// Sources: TDB 4.4.2 / 12.1.0 (templates; no static sharks), MoP/LoA data (spellclick 70015/70075, VehicleId 579), 7.3.5 spells (70015 summons 37179 and
// rides it with 70016 = credit 48271; 69971-69982 summon the sharks at Legion's spell_target_position spots; 70075 summons
// 37213; 66322 / 423070 Deathwing), Wowhead 24502/24503 comments (aim between the smokestacks), wiki 24503 (the homies'
// lines, the ground shaking). Legion's own: the shark spots and walk-in end points (UWOW's npc_steamwheedle_shark, unused),
// Deathwing 423070 and his path/texts, the radio loop, the boarding line. MoP's (ours there, kept): the private sharks and
// the 2 s re-wave, the kick judge's tolerances, the 1 s steps of the 24503 hand-over, the 6 s eject, the earthquake.
// ---------------------------------------------------------------------------------------------------------------------
namespace KezanFootball
{
    enum FootballData
    {
        FB_MAP_KEZAN                    = 648,

        FB_QUEST_NECESSARY_ROUGHNESS    = 24502,
        FB_QUEST_FOURTH_AND_GOAL        = 24503,
        FB_QUEST_FOURTH_AND_GOAL_ALT    = 28414,

        FB_NPC_COACH_CROSSCHECK         = 37106,
        FB_NPC_BUCCANEER_SHARKS         = 37179,
        FB_NPC_BUCCANEER_GOAL           = 37213,
        FB_NPC_STEAMWHEEDLE_SHARK       = 37114,
        FB_NPC_GOAL_TARGET              = 37203,
        FB_NPC_DEATHWING                = 423070,   // Legion's flyover Deathwing (SmartAI: path 423070, yell, emote)
        FB_NPC_ACE_COPY                 = 34957,
        FB_NPC_IZZY_COPY                = 34959,

        FB_SPELL_THROW_FOOTBOMB_HIT     = 69993,
        FB_SPELL_SUMMON_GOAL_SHREDDER   = 70075,
        FB_SPELL_RIDE_HARDCODED         = 46598,
        FB_SPELL_GROUND_RUMBLE          = 78607,

        FB_TALK_BUCCANEER_SHARKS        = 0,        // 37179: "Throw your Footbombs at those Steamwheedle Sharks!" (42)
        FB_TALK_COACH_KICK              = 0,        // 37106: "Kick the Footbomb between the smokestacks ..." (41)

        FB_SOUND_SHARKS                 = 17466,    // Legion's loops while seated (npc_bilgewater_buccaneer / _2)
        FB_SOUND_GOAL                   = 17467,

        FB_ACTION_HOMIES_DEATHWING      = 3,        // KezanHotRod::ACTION_HOMIES_DEATHWING_LINES (C-K1)

        FB_SHARK_COUNT                  = 8,
        FB_SHARK_LIFETIME               = 120000,
        FB_SHARK_START_DELAY            = 3000,
        FB_FIRST_WAVE_DELAY             = 5000,
        FB_WAVE_CHECK_INTERVAL          = 2000,
        FB_EJECT_DELAY                  = 6000,
        FB_HAND_OVER_WAIT               = 60000,    // seated after the 24502 hand-in while the 24503 pop-up is open (ours)
        FB_DEATHWING_LIFETIME           = 60000,
    };

    // The parked shredder 48526 (Legion spawn 240083) is where both shredders stand; facing the far goal.
    Position const KickSpot = { -8250.91f, 1484.29f, 41.4999f, 3.12414f };
    float const KICK_SPOT_RANGE = 100.0f;   // a 24503 taken further away (never at the pitch) gets no hand-over

    // 37203 Fourth and Goal Target between the smokestacks (TDB 4.4.2 / 12.1.0 spot; 2026_12_22_16 moves Legion's spawn there)
    Position const GoalTargetPos = { -8385.2f, 1482.47f, 126.73f, 0.0f };

    // Legion's 37203 SmartAI id 1 summoned Deathwing here (20 yd over the pitch) before his path 423070
    Position const DeathwingSpawnPos = { -8261.16f, 1486.31f, 63.6325f, 2.945f };

    // Legion's spell_target_position of 69971 and 69976-69982 (the eight shark spots at the far end of the pitch) and the
    // last point of each shark's walk in UWOW's npc_steamwheedle_shark (not registered in Legion), 10 yd short of the shredder
    Position const SharkSpawnPos[FB_SHARK_COUNT] =
    {
        { -8288.62f, 1479.97f, 43.8908f, 0.0f },
        { -8273.75f, 1484.46f, 42.9395f, 0.0f },
        { -8288.08f, 1487.72f, 43.8463f, 0.0f },
        { -8281.04f, 1477.49f, 43.3046f, 0.0f },
        { -8281.33f, 1490.41f, 43.4756f, 0.0f },
        { -8295.10f, 1484.91f, 44.3231f, 0.0f },
        { -8294.66f, 1474.68f, 44.2946f, 0.0f },
        { -8294.61f, 1493.67f, 44.6239f, 0.0f },
    };

    Position const SharkEndPos[FB_SHARK_COUNT] =
    {
        { -8260.878f, 1483.131f, 42.17003f, 0.0f },
        { -8260.942f, 1484.347f, 42.16010f, 0.0f },
        { -8261.186f, 1485.215f, 42.14810f, 0.0f },
        { -8260.705f, 1482.075f, 42.14810f, 0.0f },
        { -8260.743f, 1486.248f, 42.14829f, 0.0f },
        { -8260.942f, 1484.410f, 42.14810f, 0.0f },
        { -8260.713f, 1482.114f, 42.14810f, 0.0f },
        { -8260.721f, 1486.349f, 42.16659f, 0.0f },
    };

    bool IsFourthAndGoal(uint32 questId)
    {
        return questId == FB_QUEST_FOURTH_AND_GOAL || questId == FB_QUEST_FOURTH_AND_GOAL_ALT;
    }

    bool HasFourthAndGoalIncomplete(Player* player)
    {
        return player->GetQuestStatus(FB_QUEST_FOURTH_AND_GOAL) == QUEST_STATUS_INCOMPLETE ||
            player->GetQuestStatus(FB_QUEST_FOURTH_AND_GOAL_ALT) == QUEST_STATUS_INCOMPLETE;
    }

    bool HasScored(Player* player)
    {
        for (uint32 questId : { uint32(FB_QUEST_FOURTH_AND_GOAL), uint32(FB_QUEST_FOURTH_AND_GOAL_ALT) })
        {
            QuestStatus status = player->GetQuestStatus(questId);
            if (status == QUEST_STATUS_COMPLETE || status == QUEST_STATUS_REWARDED)
                return true;
        }
        return false;
    }

    Player* GetDriver(Creature* vehicle)
    {
        Vehicle* kit = vehicle->GetVehicleKit();
        Unit* passenger = kit ? kit->GetPassenger(0) : nullptr;
        return passenger ? passenger->ToPlayer() : nullptr;
    }

    // 48526 Bilgewater Buccaneer (the parked shredder): spellclick 70015 (24502 taken) / 70075 (24503 or 28414 taken), from
    // 2026_12_22_16. Legion's OnSpellClick completed Necessary Roughness outright or gave the Fourth and Goal credit on a click
    // ("HACK!!!!!!!!"); the quests are now done in the summoned shredders, so the click only casts the spellclick spell.
    class npc_bilgewater_buccaneer_click : public CreatureScript
    {
        public:
            npc_bilgewater_buccaneer_click() : CreatureScript("npc_bilgewater_buccaneer_click") { }

            struct npc_bilgewater_buccaneer_clickAI : public CreatureAI
            {
                npc_bilgewater_buccaneer_clickAI(Creature* creature) : CreatureAI(creature)
                {
                    me->SetReactState(REACT_PASSIVE);
                }

                void Reset() override { }
                void EnterCombat(Unit* /*who*/) override { }
                void UpdateAI(uint32 /*diff*/) override { }
            };

            CreatureAI* GetAI(Creature* creature) const override
            {
                return new npc_bilgewater_buccaneer_clickAI(creature);
            }
    };

    // 37179 Bilgewater Buccaneer (Necessary Roughness): a minion vehicle (SummonProperties 3090, personal) the player
    // controls from seat 0 (CAN_CONTROL: the AI keeps running through the empty OnCharmed). Its bar spell 69992 Throw Footbomb
    // is cast by the shredder; 69993 lands on the sharks (conditions 13/1/69993 -> 37114, 2026_12_22_16).
    class npc_bilgewater_buccaneer : public CreatureScript
    {
        public:
            npc_bilgewater_buccaneer() : CreatureScript("npc_bilgewater_buccaneer") { }

        struct npc_bilgewater_buccaneerAI : public ScriptedAI
        {
            npc_bilgewater_buccaneerAI(Creature* creature) : ScriptedAI(creature), _sharks(creature)
            {
                me->SetControlled(true, UNIT_STATE_ROOT);
            }

            void Reset() override
            {
                _soundTimer = 0;
                _waveTimer = 0;
            }

            void OnCharmed(bool /*apply*/) override { }
            void AttackStart(Unit* /*who*/) override { }
            void EnterEvadeMode() override { }

            // 70015 lasts for good (SpellDuration 21) and PassengerBoarded(false) is the only other way out: if its ride 70016
            // never seats the clicker, the shredder goes after 5 s like the kicking shredder 37213 and the vault
            void IsSummonedBy(Unit* /*summoner*/) override
            {
                if (_driverGuid.IsEmpty())
                    _boardTimeout = 5000;
            }

            void JustSummoned(Creature* summon) override
            {
                _sharks.Summon(summon);
            }

            void SummonedCreatureDespawn(Creature* summon) override
            {
                _sharks.Despawn(summon);
            }

            void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
            {
                Player* player = who->ToPlayer();
                if (!player)
                    return;

                if (!apply)
                {
                    // out of the shredder (left, hand-over to Fourth and Goal, logout, death): the sharks and the shredder go
                    _sharks.DespawnAll();
                    _driverGuid.Clear();
                    _soundTimer = 0;
                    _waveTimer = 0;
                    me->DespawnOrUnsummon(1000);
                    return;
                }

                _driverGuid = player->GetGUID();
                _boardTimeout = 0;
                if (player->GetQuestStatus(FB_QUEST_NECESSARY_ROUGHNESS) != QUEST_STATUS_INCOMPLETE)
                    return;

                sCreatureTextMgr->SendChat(me, FB_TALK_BUCCANEER_SHARKS, player->GetGUID());
                _soundTimer = 1000;
                _waveTimer = FB_FIRST_WAVE_DELAY;
            }

            void UpdateAI(uint32 diff) override
            {
                // summoned but never boarded: don't stand there for good
                if (_boardTimeout)
                {
                    if (_boardTimeout <= diff)
                    {
                        _boardTimeout = 0;
                        if (_driverGuid.IsEmpty())
                            me->DespawnOrUnsummon();
                    }
                    else
                        _boardTimeout -= diff;
                }

                if (_driverGuid.IsEmpty())
                    return;

                Player* player = ObjectAccessor::GetPlayer(*me, _driverGuid);
                if (!player || !player->IsOnVehicle(me))
                    return;

                QuestStatus const status = player->GetQuestStatus(FB_QUEST_NECESSARY_ROUGHNESS);
                if (status == QUEST_STATUS_REWARDED && !HasScored(player) && _handOverWait < FB_HAND_OVER_WAIT)
                {
                    // handed in from the tracker: Fourth and Goal (24503) is offered at once in a pop-up. He stays seated
                    // while he answers it; accepting it puts him straight into the kicking shredder on this spot
                    // (player_kezan_football::OnQuestAccept), as retail's 24503 does (PLAYER_CAST_ON_ACCEPT, the
                    // kicking shredder 70075 summoned on the caster). Putting him down at once (2026_12_22_16) threw him
                    // out of the shredder only to put him into the next one 2 s later.
                    _handOverWait += diff;
                    _soundTimer = 0;
                    _waveTimer = 0;
                    if (!_sharks.empty())
                        _sharks.DespawnAll();
                    return;
                }

                if (status == QUEST_STATUS_NONE || status == QUEST_STATUS_REWARDED)
                {
                    // abandoned, or handed in and the pop-up left unanswered (he can take it later from the tracker,
                    // the hand-over then sets him down at the kick spot first)
                    player->ExitVehicle();
                    return;
                }

                bool const incomplete = status == QUEST_STATUS_INCOMPLETE;

                if (_soundTimer)
                {
                    if (_soundTimer <= diff)
                    {
                        player->PlayDirectSound(FB_SOUND_SHARKS, player);
                        _soundTimer = incomplete ? 1000 : 0;
                    }
                    else
                        _soundTimer -= diff;
                }

                if (!incomplete)
                {
                    // eight sharks down (or the quest dropped): the rest leave the pitch; he hands in from the tracker
                    if (!_sharks.empty())
                        _sharks.DespawnAll();
                    _waveTimer = 0;
                    return;
                }

                if (!_waveTimer)
                    return;

                if (_waveTimer > diff)
                {
                    _waveTimer -= diff;
                    return;
                }

                _waveTimer = FB_WAVE_CHECK_INTERVAL;
                if (!HasLiveShark())
                    SummonSharks(player);
            }

        private:
            bool HasLiveShark()
            {
                for (ObjectGuid const& guid : _sharks)
                    if (Creature* shark = ObjectAccessor::GetCreature(*me, guid))
                        if (shark->IsAlive())
                            return true;
                return false;
            }

            // The sharks belong to this shredder (it is their summoner, so its footbombs count) and are seen by its driver only
            void SummonSharks(Player* player)
            {
                for (uint8 i = 0; i < FB_SHARK_COUNT; ++i)
                    if (Creature* shark = me->SummonCreature(FB_NPC_STEAMWHEEDLE_SHARK, SharkSpawnPos[i], TEMPSUMMON_TIMED_DESPAWN,
                        FB_SHARK_LIFETIME, 0, player->GetGUID()))
                        shark->AI()->SetData(0, i);
            }

            SummonList _sharks;
            ObjectGuid _driverGuid;
            uint32 _soundTimer = 0;
            uint32 _waveTimer = 0;
            uint32 _boardTimeout = 0;
            uint32 _handOverWait = 0;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_bilgewater_buccaneerAI(creature);
        }
    };

    // 37114 Steamwheedle Shark: summoned by a 37179 for its driver; walks in from the far end of the pitch and goes down to that
    // shredder's footbomb only (another player's footbomb landing on it does nothing). Replaces Legion's SmartAI rows 0-1 on
    // 37114 (SpellHit 69993 -> credit the invoker, despawn), which credited whoever's footbomb hit any shark.
    class npc_kezan_steamwheedle_shark : public CreatureScript
    {
        public:
            npc_kezan_steamwheedle_shark() : CreatureScript("npc_kezan_steamwheedle_shark") { }

        struct npc_kezan_steamwheedle_sharkAI : public ScriptedAI
        {
            npc_kezan_steamwheedle_sharkAI(Creature* creature) : ScriptedAI(creature) { }

            void Reset() override { }
            void AttackStart(Unit* /*who*/) override { }
            void MoveInLineOfSight(Unit* /*who*/) override { }
            void EnterEvadeMode() override { }

            void IsSummonedBy(Unit* summoner) override
            {
                _shredderGuid = summoner->GetGUID();
                me->SetReactState(REACT_PASSIVE);
                me->SetWalk(true);
                _startTimer = FB_SHARK_START_DELAY;
            }

            void SetData(uint32 /*type*/, uint32 data) override
            {
                if (data < FB_SHARK_COUNT)
                    _index = data;
            }

            void SpellHit(Unit* caster, SpellInfo const* spell) override
            {
                if (spell->Id != FB_SPELL_THROW_FOOTBOMB_HIT || !me->IsAlive() || !caster || caster->GetGUID() != _shredderGuid)
                    return;

                // the footbomb is the shredder's bar spell: its driver gets the credit (KillSelf: no second credit from a kill)
                if (Creature* shredder = caster->ToCreature())
                    if (Player* player = GetDriver(shredder))
                        player->KilledMonsterCredit(FB_NPC_STEAMWHEEDLE_SHARK, me->GetGUID());

                _startTimer = 0;
                me->GetMotionMaster()->Clear();
                me->Kill(me);
                me->DespawnOrUnsummon(2000);
            }

            void UpdateAI(uint32 diff) override
            {
                if (!_startTimer)
                    return;

                if (_startTimer > diff)
                {
                    _startTimer -= diff;
                    return;
                }

                _startTimer = 0;
                me->GetMotionMaster()->MovePoint(1, SharkEndPos[_index]);
            }

        private:
            ObjectGuid _shredderGuid;
            uint32 _startTimer = 0;
            uint32 _index = 0;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_kezan_steamwheedle_sharkAI(creature);
        }
    };

    // 37213 Bilgewater Buccaneer (Fourth and Goal): VehicleId 579 (2026_12_22_16; its seat 6806 pitches 30-45 degrees, so the
    // kick 70051 can be aimed), summoned by 70075 (SummonProperties 3110, personal), which seats nobody.
    class npc_bilgewater_buccaneer_2 : public CreatureScript
    {
        public:
            npc_bilgewater_buccaneer_2() : CreatureScript("npc_bilgewater_buccaneer_2") { }

        struct npc_bilgewater_buccaneer_2_AI : public ScriptedAI
        {
            npc_bilgewater_buccaneer_2_AI(Creature* creature) : ScriptedAI(creature)
            {
                me->SetControlled(true, UNIT_STATE_ROOT);
            }

            void Reset() override { }
            void OnCharmed(bool /*apply*/) override { }
            void AttackStart(Unit* /*who*/) override { }
            void EnterEvadeMode() override { }

            // Legion cast 70065 for the summoner here; its nearest-37213 search can pick another player's shredder standing on
            // the same spot, so the summoner boards this one by name (46598, triggered: not refused while mounted)
            void IsSummonedBy(Unit* summoner) override
            {
                if (!summoner->IsPlayer())
                    return;

                // 70075 summons on the caster, facing his way. Seat 6806's camera (CameraMode 129) is locked on the
                // smokestacks (its target is that world point) and is placed from the shredder's facing, and the seat turns
                // only 90 degrees either side: a shredder summoned facing the parked one (spellclick) or sideways put the
                // camera off to the side. It stands on the kick spot facing the goal before anyone boards it.
                if (me->IsWithinDist3d(&KickSpot, 30.0f))
                {
                    Position spot = KickSpot;
                    spot.SetOrientation(KickSpot.GetAngle(GoalTargetPos.GetPositionX(), GoalTargetPos.GetPositionY()));
                    me->NearTeleportTo(spot);
                }

                ObjectGuid summonerGuid = summoner->GetGUID();
                Creature* shredder = me;
                me->AddDelayedEvent(100, [shredder, summonerGuid]() -> void
                {
                    Player* player = ObjectAccessor::GetPlayer(*shredder, summonerGuid);
                    if (!player || !player->IsAlive() || !player->IsWithinDistInMap(shredder, 30.0f))
                        return;

                    // still in the Necessary Roughness shredder (24503 taken from its pop-up): straight from one into
                    // the other, the ride takes him out of the first (Unit::_EnterVehicle); any other vehicle: no
                    Unit* base = player->GetVehicleBase();
                    if (base && base->GetEntry() != FB_NPC_BUCCANEER_SHARKS)
                        return;

                    player->CastSpell(shredder, FB_SPELL_RIDE_HARDCODED, true);
                });
                _summonerGuid = summonerGuid;
                _boardTimeout = 5000;
            }

            void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
            {
                Player* player = who->ToPlayer();
                if (!player)
                    return;

                if (!apply)
                {
                    _driverGuid.Clear();
                    me->DespawnOrUnsummon();
                    return;
                }

                _driverGuid = player->GetGUID();
                _boardTimeout = 0;
                _ejectTimer = 0;
                _soundTimer = 1000;

                if (!HasFourthAndGoalIncomplete(player))
                    return;

                // The Coach's hint (his SmartAI said it on accept only, so the pop-up after the tracker hand-in had none)
                if (Creature* coach = me->FindNearestCreature(FB_NPC_COACH_CROSSCHECK, 200.0f))
                    TalkToPlayer(coach, FB_TALK_COACH_KICK, player);

                // No 76651 (Increased Mod Detected Range, +1000 yd, infinite, death-persistent) on the player here, as
                // UWOW had: it was saved with him and every hostile creature of Kezan and the Lost Isles noticed him from
                // as far as it could see him. Retail puts it only on creatures (TDB creature_addon, e.g. 47606/23837).
                me->SetFacingTo(me->GetAngle(GoalTargetPos.GetPositionX(), GoalTargetPos.GetPositionY()));
            }

            void UpdateAI(uint32 diff) override
            {
                // summoned but never boarded (the summoner died or went away in the 100 ms): don't stand there for good
                if (_boardTimeout)
                {
                    if (_boardTimeout <= diff)
                    {
                        _boardTimeout = 0;
                        if (_driverGuid.IsEmpty())
                            me->DespawnOrUnsummon();
                    }
                    else
                        _boardTimeout -= diff;
                }

                if (_driverGuid.IsEmpty())
                    return;

                Player* player = ObjectAccessor::GetPlayer(*me, _driverGuid);
                if (!player || !player->IsOnVehicle(me))
                    return;

                if (_soundTimer)
                {
                    if (_soundTimer <= diff)
                    {
                        player->PlayDirectSound(FB_SOUND_GOAL, player);
                        _soundTimer = HasFourthAndGoalIncomplete(player) ? 1000 : 0;
                    }
                    else
                        _soundTimer -= diff;
                }

                // the goal is scored: let the ground shake and Deathwing come over, then put him down
                if (!HasScored(player))
                {
                    _ejectTimer = 0;
                    if (!HasFourthAndGoalIncomplete(player))
                        player->ExitVehicle();   // abandoned while seated
                    return;
                }

                _ejectTimer += diff;
                if (_ejectTimer >= FB_EJECT_DELAY)
                {
                    _ejectTimer = 0;
                    player->ExitVehicle();
                }
            }

        private:
            ObjectGuid _summonerGuid;
            ObjectGuid _driverGuid;
            uint32 _boardTimeout = 0;
            uint32 _ejectTimer = 0;
            uint32 _soundTimer = 0;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_bilgewater_buccaneer_2_AI(creature);
        }
    };

    // 70051 Kick Footbomb (37213's bar spell, TARGET_DEST_TRAJ, triggers the missile 70052): judged from the client's aim
    // before the cast. Scores when the kick's line passes within 15 yd of the goal target 37203 between the smokestacks and
    // the ball comes down no more than 20 yd short of it, or was kicked at (near) the seat's full pitch (0.70 of 0.785 rad).
    // The credit lands when the ball reaches the goal (distance / horizontal speed, at most 5 s). A miss says nothing.
    // Tolerances and the delay are MoP's (ours); every kick is logged (scripts, error level) with its numbers for tuning.
    float const KICK_SIDEWAYS_TOLERANCE = 15.0f;
    float const KICK_SHORT_TOLERANCE    = 20.0f;
    float const KICK_FULL_PITCH         = 0.70f;

    class spell_kezan_fourth_and_goal_kick : public SpellScriptLoader
    {
        public:
            spell_kezan_fourth_and_goal_kick() : SpellScriptLoader("spell_kezan_fourth_and_goal_kick") { }

        class spell_kezan_fourth_and_goal_kick_SpellScript : public SpellScript
        {
            PrepareSpellScript(spell_kezan_fourth_and_goal_kick_SpellScript);

            // the delay (ms) until the ball reaches the goal for a scoring kick, -1 for a miss
            static int32 JudgeKick(Player* player, Position const& src, SpellCastTargets const& targets)
            {
                Position const* dst = targets.GetDstPos();
                float dx = dst->GetPositionX() - src.GetPositionX();
                float dy = dst->GetPositionY() - src.GetPositionY();
                float dist2d = std::sqrt(dx * dx + dy * dy);
                if (dist2d < 1.0f)
                {
                    TC_LOG_ERROR("scripts", "Fourth and Goal kick [tuning] by %s: no direction (destination on the kicker), miss", player->GetName());
                    return -1;
                }

                float ux = dx / dist2d;
                float uy = dy / dist2d;
                float tx = GoalTargetPos.GetPositionX() - src.GetPositionX();
                float ty = GoalTargetPos.GetPositionY() - src.GetPositionY();
                float along = tx * ux + ty * uy;                 // the goal's distance along the kick
                float sideways = std::fabs(tx * uy - ty * ux);   // and off its line
                float pitch = targets.HasTraj() ? targets.GetPitch() : 0.0f;

                bool aimed = along > 0.0f && sideways <= KICK_SIDEWAYS_TOLERANCE;
                bool farEnough = dist2d >= along - KICK_SHORT_TOLERANCE || pitch >= KICK_FULL_PITCH;
                bool scores = aimed && farEnough;

                TC_LOG_ERROR("scripts", "Fourth and Goal kick [tuning] by %s: goal at %.1f yd along the kick, %.1f yd sideways (max %.1f); "
                    "ball lands at %.1f yd; pitch %.3f, speed %.1f, traj %u: %s", player->GetName(), along, sideways,
                    KICK_SIDEWAYS_TOLERANCE, dist2d, pitch, targets.GetSpeed(), targets.HasTraj() ? 1 : 0,
                    scores ? "SCORES" : (aimed ? "miss (short)" : "miss (wide)"));

                if (!scores)
                    return -1;

                float speedXY = targets.HasTraj() ? targets.GetSpeedXY() : 0.0f;
                if (speedXY < 1.0f)
                    return 0;

                return int32(std::min(5000.0f, std::max(0.0f, along / speedXY * 1000.0f)));
            }

            void CheckKick()
            {
                Unit* caster = GetCaster();
                Creature* shredder = caster ? caster->ToCreature() : nullptr;
                if (!shredder || !shredder->IsVehicle())
                    return;

                Player* player = GetDriver(shredder);
                if (!player || !HasFourthAndGoalIncomplete(player))
                    return;

                SpellCastTargets const& targets = GetSpell()->m_targets;
                if (!targets.HasDst())
                    return;

                Position src = targets.HasSrc() ? Position(*targets.GetSrcPos()) : shredder->GetPosition();
                int32 delay = JudgeKick(player, src, targets);
                if (delay < 0)
                    return;

                if (!delay)
                {
                    player->KilledMonsterCredit(FB_NPC_GOAL_TARGET);
                    return;
                }

                // the player's own event list: it goes with him (logout)
                player->AddDelayedEvent(uint64(delay), [player]() -> void
                {
                    if (HasFourthAndGoalIncomplete(player))
                        player->KilledMonsterCredit(FB_NPC_GOAL_TARGET);
                });
            }

            void Register() override
            {
                BeforeCast += SpellCastFn(spell_kezan_fourth_and_goal_kick_SpellScript::CheckKick);
            }
        };

        SpellScript* GetSpellScript() const override
        {
            return new spell_kezan_fourth_and_goal_kick_SpellScript();
        }
    };

    // Quest hooks (Legion has no quest ScriptName):
    // - Fourth and Goal taken from the pop-up while still seated in 37179: 70075 at once, and he rides the kicking shredder
    //   from the first one (no set-down); should he still sit in 37179 1 s later, he is put down.
    // - Taken otherwise (the pop-up answered after he was put down, or 28414 from the Coach): out of any other vehicle, 1 s
    //   later set down at the kick spot facing the far goal, 1 s later 70075 (the kicking shredder) if he is still there.
    // - Fourth and Goal complete (the goal): the ground shakes, his own Deathwing flies over, Ace and Izzy speak.
    class player_kezan_football : public PlayerScript
    {
        public:
            player_kezan_football() : PlayerScript("player_kezan_football") { }

            void OnQuestAccept(Player* player, Quest const* quest) override
            {
                if (!IsFourthAndGoal(quest->GetQuestId()) || player->GetMapId() != FB_MAP_KEZAN)
                    return;

                if (!player->IsWithinDist3d(&KickSpot, KICK_SPOT_RANGE))
                    return;

                if (Unit* base = player->GetVehicleBase())
                {
                    // the 24503 pop-up answered while still seated in the Necessary Roughness shredder (it waits for him):
                    // the kicking shredder comes on this spot and he rides it from the first one, nobody is put down
                    if (base->GetEntry() == FB_NPC_BUCCANEER_SHARKS)
                    {
                        player->CastSpell(player, FB_SPELL_SUMMON_GOAL_SHREDDER, true);

                        // the switch failed (no kicking shredder, or its ride refused): don't leave him in an inert 37179
                        // for the rest of its 60 s wait; out, and the parked shredder's click (70075) is there for him
                        player->AddDelayedEvent(1000, [player]() -> void
                        {
                            Unit* seat = player->GetVehicleBase();
                            if (seat && seat->GetEntry() == FB_NPC_BUCCANEER_SHARKS && HasFourthAndGoalIncomplete(player))
                                player->ExitVehicle();
                        });
                        return;
                    }

                    player->ExitVehicle();
                }

                player->AddDelayedEvent(1000, [player]() -> void
                {
                    if (!HasFourthAndGoalIncomplete(player) || player->GetVehicle() || !player->IsAlive() ||
                        !player->IsWithinDist3d(&KickSpot, KICK_SPOT_RANGE))
                        return;

                    player->NearTeleportTo(KickSpot);
                    player->AddDelayedEvent(1000, [player]() -> void
                    {
                        if (HasFourthAndGoalIncomplete(player) && !player->GetVehicle() && player->IsAlive() &&
                            player->IsWithinDist3d(&KickSpot, 10.0f))
                            player->CastSpell(player, FB_SPELL_SUMMON_GOAL_SHREDDER, true);
                    });
                });
            }

            void OnQuestComplete(Player* player, Quest const* quest) override
            {
                if (!IsFourthAndGoal(quest->GetQuestId()) || player->GetMapId() != FB_MAP_KEZAN)
                    return;

                player->CastSpell(player, FB_SPELL_GROUND_RUMBLE, true);

                if (TempSummon* deathwing = player->SummonCreature(FB_NPC_DEATHWING, DeathwingSpawnPos, TEMPSUMMON_TIMED_DESPAWN,
                    FB_DEATHWING_LIFETIME, 0, player->GetGUID()))
                    deathwing->setActive(true);   // his path goes 260 yd out over the town

                // wiki 24503: "What was that thing, toots?" / "Why's the ground shaking, <name>?!" (C-K1's copies, if still out)
                for (uint32 entry : { uint32(FB_NPC_ACE_COPY), uint32(FB_NPC_IZZY_COPY) })
                {
                    std::list<Creature*> homies;
                    player->GetAllMinionsByEntry(homies, entry);
                    for (Creature* homie : homies)
                        if (homie->IsAlive() && homie->IsAIEnabled)
                            homie->AI()->DoAction(FB_ACTION_HOMIES_DEATHWING);
                }
            }
    };
} // namespace KezanFootball

using KezanFootball::npc_bilgewater_buccaneer_click;
using KezanFootball::npc_bilgewater_buccaneer;
using KezanFootball::npc_bilgewater_buccaneer_2;

int wp_steamwheedle_shark[8] = { WAIPOINTS_SUMMON_1, WAIPOINTS_SUMMON_2, WAIPOINTS_SUMMON_3, WAIPOINTS_SUMMON_4, WAIPOINTS_SUMMON_5, WAIPOINTS_SUMMON_6, WAIPOINTS_SUMMON_7, WAIPOINTS_SUMMON_8 };
int final_point[8] = { 4, 3, 4, 4, 4, 5, 5, 5 };

enum
{
    SPELL_BALL_HIT      = 69993,
    SPELL_DEATH         = 29266,
};

// Steamwheedle Shark
class npc_steamwheedle_shark : public CreatureScript
{
    public:
        npc_steamwheedle_shark() : CreatureScript("npc_steamwheedle_shark") { }

        struct npc_steamwheedle_sharkAI : public npc_escortAI
    {
        npc_steamwheedle_sharkAI(Creature* creature) : npc_escortAI(creature) {}

        uint8 _ID;
        EventMap events;

        void Reset() override { _ID = 0;}

        void IsSummonedBy(Unit* summoner) override
        {
            // as at creation we didn't get spellId creation use event for check it.
            events.ScheduleEvent(EVENT_START_SHARK, 1000);
        }

        void SpellHit(Unit* caster, SpellInfo const* spell) override
        {
            if (spell->Id == SPELL_BALL_HIT && !me->HasAura(SPELL_DEATH))
            {
                if (caster->GetTypeId() == TYPEID_UNIT && caster->ToCreature()->IsVehicle())
                {
                    if(caster->GetVehicleKit())
                    if (Unit* passanger = caster->GetVehicleKit()->GetPassenger(0))
                        if(Player* plr = passanger->ToPlayer())
                        {
                            plr->KilledMonsterCredit(me->GetEntry(), me->GetGUID());
                            //check if we are on complete state
                            if(plr->GetQuestStatus(QUEST_NECESSARY_ROUGHNESS) == QUEST_STATUS_COMPLETE)
                            {
                                if (caster->ToCreature() && caster->IsAIEnabled)
                                    caster->ToCreature()->AI()->DoAction(EVENT_COMPLETE);
                            }
                        }
                }
                me->CastSpell(me, SPELL_DEATH, true);
                //hack for dummy effectof that spell.
                me->SetFlag(UNIT_FIELD_FLAGS_2, UNIT_FLAG2_FEIGN_DEATH);
                me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_PREVENT_EMOTES);
                me->GetMotionMaster()->Clear(false);
                me->GetMotionMaster()->MoveIdle();
                me->DespawnOrUnsummon(1000);
            }
        }

        void WaypointReached(uint32 id) override
        {
            if(final_point[_ID]==id)
            {
                //quest event failed
                if (TempSummon* summon = me->ToTempSummon())
                {
                    if (Unit* summoner = summon->GetSummoner())
                        if (summoner->ToCreature() && summoner->IsAIEnabled)
                            summoner->ToCreature()->AI()->DoAction(EVENT_FAIL);
                }
            }
        }

        void UpdateAI(uint32 diff) override
        {
            npc_escortAI::UpdateAI(diff);
            events.Update(diff);
            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_START_SHARK:
                    {
                        switch(me->GetUInt32Value(UNIT_FIELD_CREATED_BY_SPELL))
                        {
                            case SPELL_SUMMON:
                                _ID = 0;
                                AddWaypoint(0, -8289.612f, 1479.857f, 43.79533f, 0);
                                AddWaypoint(1, -8288.619f, 1479.970f, 43.79533f, 5000);
                                AddWaypoint(2, -8278.678f, 1481.103f, 43.17033f, 5000);
                                AddWaypoint(3, -8268.736f, 1482.235f, 42.54533f, 5000);
                                AddWaypoint(4, -8260.878f, 1483.131f, 42.17003f, 5000);
                                break;
                            case SPELL_SUMMON_2:
                                _ID = 1;
                                AddWaypoint(0, -8274.75f, 1484.469f, 42.92033f, 0);
                                AddWaypoint(1, -8273.75f, 1484.46f, 42.92033f, 5000);
                                AddWaypoint(2, -8264.75f, 1484.381f, 42.3981f, 5000);
                                AddWaypoint(3, -8260.942f, 1484.347f, 42.1601f, 10000);
                                break;
                            case SPELL_SUMMON_3:
                                _ID = 2;
                                AddWaypoint(0, -8289.076f, 1487.813f, 43.92033f, 0);
                                AddWaypoint(1, -8288.08f, 1487.72f, 43.92033f, 5000);
                                AddWaypoint(2, -8281.107f, 1487.07f, 43.29533f, 5000);
                                AddWaypoint(3, -8269.154f, 1485.957f, 42.67033f, 5000);
                                AddWaypoint(4, -8261.186f, 1485.215f, 42.1481f, 5000);
                                break;
                            case SPELL_SUMMON_4:
                                _ID = 3;
                                AddWaypoint(0, -8282.017f, 1477.271f, 43.29533f, 0);
                                AddWaypoint(1, -8281.041f, 1477.49f, 43.29533f, 5000);
                                AddWaypoint(2, -8270.32f, 1479.907f, 42.67033f, 5000);
                                AddWaypoint(3, -8261.549f, 1481.885f, 42.1481f, 5000);
                                AddWaypoint(4, -8260.705f, 1482.075f, 42.1481f, 5000);
                                break;
                            case SPELL_SUMMON_5:
                                _ID = 4;
                                AddWaypoint(0, -8282.311f, 1490.609f, 43.54533f, 0);
                                AddWaypoint(1, -8281.33f, 1490.41f, 43.54533f, 5000);
                                AddWaypoint(2, -8273.486f, 1488.824f, 42.92033f, 5000);
                                AddWaypoint(3, -8264.662f, 1487.04f, 42.3981f, 5000);
                                AddWaypoint(4, -8260.743f, 1486.248f, 42.14829f, 5000);
                                break;
                            case SPELL_SUMMON_6:
                                _ID = 5;
                                AddWaypoint(0, -8296.1f, 1484.925f, 44.29533f, 0);
                                AddWaypoint(1, -8295.1f, 1484.91f, 44.29533f, 5000);
                                AddWaypoint(2, -8284.1f, 1484.749f, 43.54533f, 5000);
                                AddWaypoint(3, -8274.1f, 1484.603f, 42.92033f, 5000);
                                AddWaypoint(4, -8265.1f, 1484.471f, 42.3981f, 5000);
                                AddWaypoint(5, -8260.942f, 1484.41f, 42.1481f, 5000);
                                break;
                            case SPELL_SUMMON_7:
                                _ID = 6;
                                AddWaypoint(0, -8295.637f, 1474.465f, 44.17033f, 0);
                                AddWaypoint(1, -8294.66f, 1474.68f, 44.17033f, 5000);
                                AddWaypoint(2, -8284.895f, 1476.818f, 43.54533f, 5000);
                                AddWaypoint(3, -8274.152f, 1479.171f, 42.92033f, 5000);
                                AddWaypoint(4, -8266.34f, 1480.882f, 42.3981f, 5000);
                                AddWaypoint(5, -8260.713f, 1482.114f, 42.1481f, 5000);
                                break;
                            case SPELL_SUMMON_8:
                                _ID = 7;
                                AddWaypoint(0, -8295.589f, 1493.881f, 44.29533f, 0);
                                AddWaypoint(1, -8294.611f, 1493.67f, 44.29533f, 5000);
                                AddWaypoint(2, -8284.846f, 1491.561f, 43.67033f, 5000);
                                AddWaypoint(3, -8275.08f, 1489.451f, 43.04533f, 5000);
                                AddWaypoint(4, -8266.291f, 1487.553f, 42.5231f, 5000);
                                AddWaypoint(5, -8260.721f, 1486.349f, 42.16659f, 5000);
                                break;
                            default:
                                return;
                        }
                        Start(false, false);
                        break;
                    }
                    default:
                        break;
                }
            }
        }
 
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_steamwheedle_sharkAI(creature);
    }
};

class spell_gen_stop_playing_current_music : public SpellScriptLoader
{
public:
    spell_gen_stop_playing_current_music() : SpellScriptLoader("spell_gen_stop_playing_current_music") { }

    class spell_gen_stop_playing_current_music_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_gen_stop_playing_current_music_SpellScript);
              
        void HandleScript(SpellEffIndex /*effIndex*/)
        {
            if (Unit* owner =  GetCaster()->GetOwner())
            {
                if (Player* player = owner->ToPlayer())
                    player->PlayDistanceSound(GOBLIN_ZONE_MUSIC, player);
            }
        }

        void Register() override
        {
            OnEffectHitTarget += SpellEffectFn(spell_gen_stop_playing_current_music_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_DUMMY);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_gen_stop_playing_current_music_SpellScript();
    }
};

class spell_gen_radio : public SpellScriptLoader
{
public:
    spell_gen_radio() : SpellScriptLoader("spell_gen_radio") { }

    class spell_gen_radio_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_gen_radio_SpellScript);

        void HandleScript(SpellEffIndex /*effIndex*/)
        {
            if (Unit* owner =  GetCaster()->GetOwner())
            {
                if (Player* player = owner->ToPlayer())
                    player->PlayDistanceSound(RADIO_MUSIC, player);
            }
        }

        void Register() override
        {
            OnEffectHitTarget += SpellEffectFn(spell_gen_radio_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_DUMMY);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_gen_radio_SpellScript();
    }
};

// ---------------------------------------------------------------------------------------------------------------------
// 14122 The Great Bank Heist (C-K2, event brief KB2-B1; texts 2026_12_22_37).
// What the player sees: he right-clicks a First Bank of Kezan vault door (195449 -> 67555) and sits in his own vault 35486
// (nobody else sees it), its Vault Breaking bar at 0. The vault tells him (to him only) "You are breaking into the vault to
// retrieve your Personal Riches!", "Use what is called for in your Goblin All-In-1-Der Belt below to crack open the
// vault!", the progress bar line and "Good luck!" (1 / 6 / 13 / 20 s), then asks for one of the five belt tools at a time
// ("Use your Blastcrackers!" ...). The right tool within 5 s: "Correct!" and +10; a wrong one: "Incorrect!" and -10; none:
// "Timed Out!"; the next request 1 s later. Once the requests have started the bar fades 5 every 4 s. At 100: "Success!
// You have your Personal Riches!", the quest's vault credit, the Personal Riches (67492), and he is put down 2 s before the
// vault goes. Leaving early, abandoning the quest, logging out or dying ends it with nothing; he can click a door again.
// What was wrong in Legion: the seat controls the vault (VehicleSeat 5326 CAN_CONTROL), so the tool buttons are cast by the
// vault (SpellHandler: the mover has the spell) and their TARGET_UNIT_VEHICLE is the vault's own vehicle base, i.e. none:
// spell_bank_hacking_spells' hit handler never ran, every request timed out and the vault despawned with the credit given at
// boarding and no Personal Riches. A tool pressed after an answer read hacking_spell[100]; the vault was public, unrooted,
// gave its credit when boarded, said "Error!", had no fade and despawned on the first time-out.
// Sources: 7.3.5 spells (67476 ride, 67508/67522/67524/67525/67526 tools, 67492 Vault Cracked! = create 46858 on the
// passenger, 67502 Timer, vehicle 476 power display 82 VAULT_CRACKING_PROGRESS), TDB 4.4.2 / 12.1.0 creature_text 35486
// (the four intro lines, "Incorrect!", "Timed Out!"), wiki 14122 ("5% fades every few seconds", "Timed out!"). Legion's own,
// kept: its text groups and tool order, the 5 s window, +/-10 (67493 / 67494 bp). MoP's (ours there): the intro timing,
// the 1 s gap, 4 s decay interval, credit at 100, the abandon check.
// ---------------------------------------------------------------------------------------------------------------------
enum GreatBankHeistData
{
    NPC_FIRST_BANK_OF_KEZAN_VAULT   = 35486,
    ITEM_PERSONAL_RICHES            = 46858,

    SPELL_VAULT_CRACKING_TOOLSET    = 67476,
    SPELL_VAULT_CRACKED             = 67492,    // creates 46858 on the vault's passenger (TARGET_UNIT_TARGET_PASSENGER)
    SPELL_VAULT_TIMER               = 67502,

    SPELL_VAULT_BLASTCRACKERS       = 67508,
    SPELL_VAULT_KAJAMITE_DRILL      = 67522,
    SPELL_VAULT_EAR_O_SCOPE         = 67524,
    SPELL_VAULT_INFINIFOLD_LOCKPICK = 67525,
    SPELL_VAULT_AMAZING_G_RAY       = 67526,

    // creature_text 35486 (Legion's groups; 13 from 2026_12_22_37)
    TALK_VAULT_BREAKING_IN          = 0,
    TALK_VAULT_PROGRESS_BAR         = 1,
    TALK_VAULT_GOOD_LUCK            = 2,
    TALK_VAULT_USE_G_RAY            = 3,
    TALK_VAULT_TIMED_OUT            = 4,
    TALK_VAULT_USE_BLASTCRACKERS    = 5,
    TALK_VAULT_USE_EAR_O_SCOPE      = 6,
    TALK_VAULT_CORRECT              = 7,
    TALK_VAULT_USE_KAJAMITE_DRILL   = 8,
    TALK_VAULT_USE_LOCKPICK         = 9,
    TALK_VAULT_INCORRECT            = 10,
    TALK_VAULT_SUCCESS              = 11,
    TALK_VAULT_USE_THE_BELT         = 13,

    DATA_VAULT_TOOL_USED            = 1,

    VAULT_STEP                      = 10,
    VAULT_MAX                       = 100,
    VAULT_INTRO_END                 = 23000,
    VAULT_PROMPT_GAP                = 1000,
    VAULT_PROMPT_WINDOW             = 5000,
    VAULT_DECAY_STEP                = 5,
    VAULT_DECAY_INTERVAL            = 4000,
    VAULT_BOARD_TIMEOUT             = 5000,
};

uint32 const VaultToolSpells[5] =
{
    SPELL_VAULT_AMAZING_G_RAY, SPELL_VAULT_BLASTCRACKERS, SPELL_VAULT_EAR_O_SCOPE, SPELL_VAULT_INFINIFOLD_LOCKPICK, SPELL_VAULT_KAJAMITE_DRILL
};

uint8 const VaultToolTexts[5] =
{
    TALK_VAULT_USE_G_RAY, TALK_VAULT_USE_BLASTCRACKERS, TALK_VAULT_USE_EAR_O_SCOPE, TALK_VAULT_USE_LOCKPICK, TALK_VAULT_USE_KAJAMITE_DRILL
};

// 67555 The Great Bank Heist: Vault Interact (the vault door 195449's spell, cast by the player on himself)
class spell_great_bank_heist : public SpellScriptLoader
{
public:
    spell_great_bank_heist() : SpellScriptLoader("spell_great_bank_heist") { }

    class spell_great_bank_heist_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_great_bank_heist_SpellScript);

        void HandleScript(SpellEffIndex /*effIndex*/)
        {
            Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
            if (!player || player->GetVehicle() || player->GetQuestStatus(QUEST_GREAT_BANK_HEIST) != QUEST_STATUS_INCOMPLETE)
                return;

            // his own vault: only he sees it
            if (TempSummon* vault = player->SummonCreature(NPC_FIRST_BANK_OF_KEZAN_VAULT, player->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN, 0, 0,
                player->GetGUID()))
                player->CastSpell(vault, SPELL_VAULT_CRACKING_TOOLSET, true);
        }

        void Register() override
        {
            OnEffectHitTarget += SpellEffectFn(spell_great_bank_heist_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_great_bank_heist_SpellScript();
    }
};

// 67508 Blastcrackers, 67522 Kaja'mite Drill, 67524 Ear-O-Scope, 67525 Infinifold Lockpick, 67526 Amazing G-Ray (the vault's
// bar): cast by the vault itself (control seat), so their TARGET_UNIT_VEHICLE hits nothing: AfterCast tells the vault which
// tool was used. A player-cast copy (caster = the rider) still reaches the vault through the hit.
class spell_gen_bank_hacking_spell : public SpellScriptLoader
{
public:
    spell_gen_bank_hacking_spell() : SpellScriptLoader("spell_bank_hacking_spells") { }

    class spell_gen_bank_hacking_spell_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_gen_bank_hacking_spell_SpellScript);

        static void ToolUsed(Creature* vault, uint32 spellId)
        {
            if (vault && vault->GetEntry() == NPC_FIRST_BANK_OF_KEZAN_VAULT && vault->IsAIEnabled)
                vault->AI()->SetData(DATA_VAULT_TOOL_USED, spellId);
        }

        void HandleAfterCast()
        {
            if (Creature* vault = GetCaster() ? GetCaster()->ToCreature() : nullptr)
                ToolUsed(vault, GetSpellInfo()->Id);
        }

        void HandleScript(SpellEffIndex /*effIndex*/)
        {
            Unit* caster = GetCaster();
            if (caster && caster->IsPlayer())
                ToolUsed(caster->GetVehicleCreatureBase(), GetSpellInfo()->Id);
        }

        void Register() override
        {
            AfterCast += SpellCastFn(spell_gen_bank_hacking_spell_SpellScript::HandleAfterCast);
            OnEffectHitTarget += SpellEffectFn(spell_gen_bank_hacking_spell_SpellScript::HandleScript, EFFECT_0, SPELL_EFFECT_DUMMY);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_gen_bank_hacking_spell_SpellScript();
    }
};

// 35486 First Bank of Kezan Vault (vehicle 476, seat 5326 CAN_CONTROL: the AI keeps running through the empty OnCharmed)
class npc_hack_bank_controller : public CreatureScript
{
    public:
        npc_hack_bank_controller() : CreatureScript("npc_hack_bank_controller") { }

    struct npc_hack_bank_controllerAI : public ScriptedAI
    {
        enum VaultState
        {
            STATE_IDLE,
            STATE_INTRO,
            STATE_GAP,
            STATE_PROMPT,
            STATE_DONE,
        };

        npc_hack_bank_controllerAI(Creature* creature) : ScriptedAI(creature)
        {
            me->SetPowerType(POWER_MANA);
            me->SetMaxPower(POWER_MANA, VAULT_MAX);
            me->SetPower(POWER_MANA, 0);
        }

        void Reset() override { }
        void OnCharmed(bool /*apply*/) override { }
        void AttackStart(Unit* /*who*/) override { }
        void EnterEvadeMode() override { }

        void IsSummonedBy(Unit* /*summoner*/) override
        {
            _boardTimeout = VAULT_BOARD_TIMEOUT;
        }

        void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
        {
            if (!apply)
            {
                who->RemoveAurasDueToSpell(SPELL_VAULT_TIMER);
                if (who->GetGUID() == _riderGuid || _riderGuid.IsEmpty())
                    Finish(nullptr, false);
                return;
            }

            if (!who->IsPlayer() || _state != STATE_IDLE)
                return;

            _riderGuid = who->GetGUID();
            _boardTimeout = 0;
            _progress = 0;
            _timer = 0;
            _decayTimer = 0;
            _introStep = 0;
            me->SetPower(POWER_MANA, 0);
            me->SetControlled(true, UNIT_STATE_ROOT);   // the control seat would let him drive the vault away
            _state = STATE_INTRO;
        }

        void SetData(uint32 type, uint32 spellId) override
        {
            if (type != DATA_VAULT_TOOL_USED || _state != STATE_PROMPT)
                return;

            int8 used = -1;
            for (uint8 i = 0; i < 5; ++i)
                if (VaultToolSpells[i] == spellId)
                    used = int8(i);

            Player* player = ObjectAccessor::GetPlayer(*me, _riderGuid);
            if (used < 0 || !player)
                return;

            ClearPrompt(player);

            if (used == _wanted)
            {
                _progress = std::min<int32>(_progress + VAULT_STEP, VAULT_MAX);
                if (_progress < VAULT_MAX)
                    Say(TALK_VAULT_CORRECT, player);
            }
            else
            {
                _progress = std::max<int32>(_progress - VAULT_STEP, 0);
                Say(TALK_VAULT_INCORRECT, player);
            }

            me->SetPower(POWER_MANA, _progress);

            if (_progress >= VAULT_MAX)
            {
                if (player->GetQuestStatus(QUEST_GREAT_BANK_HEIST) == QUEST_STATUS_INCOMPLETE)
                {
                    Say(TALK_VAULT_SUCCESS, player);
                    player->KilledMonsterCredit(NPC_FIRST_BANK_OF_KEZAN_VAULT);
                    me->CastSpell(player, SPELL_VAULT_CRACKED, true);
                    if (!player->HasItemCount(ITEM_PERSONAL_RICHES, 1, true))
                        player->AddItem(ITEM_PERSONAL_RICHES, 1);
                }
                Finish(player, true);
                return;
            }

            _state = STATE_GAP;
            _timer = 0;
        }

        void UpdateAI(uint32 diff) override
        {
            if (_state == STATE_IDLE)
            {
                // summoned and never boarded (the ride failed): don't stand in the bank for good
                if (_boardTimeout)
                {
                    if (_boardTimeout <= diff)
                    {
                        _boardTimeout = 0;
                        Finish(nullptr, false);
                    }
                    else
                        _boardTimeout -= diff;
                }
                return;
            }

            if (_state == STATE_DONE)
                return;

            Player* player = ObjectAccessor::GetPlayer(*me, _riderGuid);
            if (!player || !player->IsOnVehicle(me))
            {
                Finish(nullptr, false);
                return;
            }

            // abandoned (or otherwise no longer in progress) inside the vault: no Personal Riches without the quest
            if (player->GetQuestStatus(QUEST_GREAT_BANK_HEIST) != QUEST_STATUS_INCOMPLETE)
            {
                ClearPrompt(player);
                Finish(player, true);
                return;
            }

            _timer += diff;

            // wiki 14122: once the requests have started the bar fades 5 % every few seconds (4 s: ours)
            if (_state == STATE_GAP || _state == STATE_PROMPT)
            {
                _decayTimer += diff;
                if (_decayTimer >= VAULT_DECAY_INTERVAL)
                {
                    _decayTimer = 0;
                    if (_progress > 0)
                    {
                        _progress = std::max<int32>(_progress - VAULT_DECAY_STEP, 0);
                        me->SetPower(POWER_MANA, _progress);
                    }
                }
            }

            switch (_state)
            {
                case STATE_INTRO:
                {
                    static uint32 const introTime[4] = { 1000, 6000, 13000, 20000 };
                    static uint8 const introText[4] = { TALK_VAULT_BREAKING_IN, TALK_VAULT_USE_THE_BELT, TALK_VAULT_PROGRESS_BAR, TALK_VAULT_GOOD_LUCK };
                    while (_introStep < 4 && _timer >= introTime[_introStep])
                        Say(introText[_introStep++], player);

                    if (_timer >= VAULT_INTRO_END)
                    {
                        _state = STATE_GAP;
                        _timer = 0;
                        _decayTimer = 0;
                    }
                    break;
                }
                case STATE_GAP:
                    if (_timer >= VAULT_PROMPT_GAP)
                    {
                        _wanted = urand(0, 4);
                        Say(VaultToolTexts[_wanted], player);
                        me->CastSpell(player, SPELL_VAULT_TIMER, true);
                        _state = STATE_PROMPT;
                        _timer = 0;
                    }
                    break;
                case STATE_PROMPT:
                    if (_timer >= VAULT_PROMPT_WINDOW)
                    {
                        // too slow: the fade is the cost; ask again
                        ClearPrompt(player);
                        Say(TALK_VAULT_TIMED_OUT, player);
                        _state = STATE_GAP;
                        _timer = 0;
                    }
                    break;
                default:
                    break;
            }
        }

    private:
        // creature_text 35486 is raid boss whisper (42): to the rider only
        void Say(uint8 group, Player* player)
        {
            sCreatureTextMgr->SendChat(me, group, player->GetGUID());
        }

        void ClearPrompt(Player* player)
        {
            player->RemoveAurasDueToSpell(SPELL_VAULT_TIMER);
            me->RemoveAurasDueToSpell(SPELL_VAULT_TIMER);
        }

        void Finish(Player* player, bool exit)
        {
            if (_state == STATE_DONE)
                return;

            _state = STATE_DONE;
            if (player && exit && player->IsOnVehicle(me))
                player->ExitVehicle();
            me->DespawnOrUnsummon(2000);
        }

        ObjectGuid _riderGuid;
        uint8 _state = STATE_IDLE;
        uint32 _timer = 0;
        uint32 _decayTimer = 0;
        uint32 _boardTimeout = 0;
        uint8 _introStep = 0;
        uint8 _wanted = 0;
        int32 _progress = 0;
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_hack_bank_controllerAI(creature);
    }
};

// ---------------------------------------------------------------------------------------------------------------------
// 14120 A Bazillion Macaroons?! -> 14125 447: Mount Kajaro is erupting and fiery boulders rain down on Kezan (C-K2, event
// brief KB2-B3, cosmetic). What the player sees: from the 14120 hand-in until 447 is complete, while alive, outdoors and on
// foot in Kezan, a fiery boulder (70472's missile visual, SpellVisual 14804) falls from 20 yd up onto a spot 15-40 yd from
// him every 15-30 s (the first 5-15 s after the state begins). Only he sees his boulders.
// Sourced: the 7.3.5 spells 70473 "A Bazillion Macaroons?!: Summon Fiery Boulder Caster" (-> 37748, an invisible bunny:
// displays 1126 / 11686) and 70472 "...: Fiery Boulder" (a DUMMY at a destination, missile speed 40, visual 34205 ->
// SpellVisual 14804), the quest texts of 14120-14125. Nothing in the data casts either. Ours (MoP's): who summons
// the bunny, the rate, the distance, the height, the 8 s bunny life. Ours here: the visual is sent as an orphan spell visual
// from the bunny (Unit::PlayOrphanSpellVisual, delivered only to clients that have the bunny, i.e. its owner) instead of
// casting 70472: 70472's TARGET_DEST_NEARBY_ENTRY has no condition, and Legion's Spell::SelectImplicitNearbyTargets then
// searches within the spell's 0 yd range and either fails the cast or takes the bunny's own spot.
// ---------------------------------------------------------------------------------------------------------------------
namespace KezanBoulders
{
    enum BoulderData
    {
        BOULDER_MAP_KEZAN               = 648,
        BOULDER_ZONE_KEZAN              = 4737,
        BOULDER_QUEST_MACAROONS         = 14120,
        BOULDER_QUEST_447               = 14125,
        BOULDER_NPC_CASTER              = 37748,
        BOULDER_SPELL_VISUAL            = 14804,    // SpellXSpellVisual 34205 of 70472

        BOULDER_FIRST_MIN               = 5000,
        BOULDER_FIRST_MAX               = 15000,
        BOULDER_EVERY_MIN               = 15000,
        BOULDER_EVERY_MAX               = 30000,
        BOULDER_CASTER_LIFE             = 8000,
        BOULDER_VISUAL_DELAY            = 500,      // the bunny is at its owner's client by then
    };

    float const BOULDER_HEIGHT          = 20.0f;
    float const BOULDER_MISSILE_SPEED   = 40.0f;    // 70472 SpellMisc Speed

    // 37748 A Bazillion Macaroons Fiery Boulder Caster: summoned on the ground spot, private to its player
    class npc_kezan_bazillion_boulder_caster : public CreatureScript
    {
        public:
            npc_kezan_bazillion_boulder_caster() : CreatureScript("npc_kezan_bazillion_boulder_caster") { }

        struct npc_kezan_bazillion_boulder_casterAI : public ScriptedAI
        {
            npc_kezan_bazillion_boulder_casterAI(Creature* creature) : ScriptedAI(creature) { }

            void Reset() override { }
            void AttackStart(Unit* /*who*/) override { }
            void MoveInLineOfSight(Unit* /*who*/) override { }
            void EnterEvadeMode() override { }

            void IsSummonedBy(Unit* /*summoner*/) override
            {
                me->SetReactState(REACT_PASSIVE);
                me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
                _spot = me->GetPosition();
                _timer = BOULDER_VISUAL_DELAY;
            }

            void UpdateAI(uint32 diff) override
            {
                if (!_timer)
                    return;

                if (_timer > diff)
                {
                    _timer -= diff;
                    return;
                }

                _timer = 0;
                Position source = _spot;
                source.m_positionZ += BOULDER_HEIGHT;
                me->PlayOrphanSpellVisual(source, { 0.0f, 0.0f, 0.0f }, _spot, BOULDER_SPELL_VISUAL, BOULDER_MISSILE_SPEED);
            }

        private:
            Position _spot;
            uint32 _timer = 0;
        };

        CreatureAI* GetAI(Creature* creature) const override
        {
            return new npc_kezan_bazillion_boulder_casterAI(creature);
        }
    };

    class player_kezan_bazillion_boulders : public PlayerScript
    {
        public:
            player_kezan_bazillion_boulders() : PlayerScript("player_kezan_bazillion_boulders") { }

            // every player update: the cheap tests first
            void OnUpdate(Player* player, uint32 /*diff*/) override
            {
                if (player->GetMapId() != BOULDER_MAP_KEZAN || player->GetZoneId() != BOULDER_ZONE_KEZAN)
                    return;

                if (player->GetQuestStatus(BOULDER_QUEST_MACAROONS) != QUEST_STATUS_REWARDED)
                    return;

                QuestStatus const s447 = player->GetQuestStatus(BOULDER_QUEST_447);
                if (s447 == QUEST_STATUS_COMPLETE || s447 == QUEST_STATUS_REWARDED || !player->IsAlive())
                    return;

                uint32 const now = getMSTime();
                {
                    std::lock_guard<std::mutex> lock(_lock);
                    uint32& next = _next[player->GetGUID()];
                    if (!next)
                    {
                        next = now + urand(BOULDER_FIRST_MIN, BOULDER_FIRST_MAX);
                        return;
                    }
                    if (int32(now - next) < 0)
                        return;
                    next = now + urand(BOULDER_EVERY_MIN, BOULDER_EVERY_MAX);
                }

                if (player->GetVehicle() || player->isInFlight())
                    return;

                Map* map = player->GetMap();
                if (!map->IsOutdoors(player->GetPositionX(), player->GetPositionY(), player->GetPositionZ()))
                    return;

                float const angle = frand(0.0f, 2.0f * float(M_PI));
                float const dist = frand(15.0f, 40.0f);
                float const x = player->GetPositionX() + dist * std::cos(angle);
                float const y = player->GetPositionY() + dist * std::sin(angle);
                float const z = map->GetHeight(player->GetPhases(), x, y, player->GetPositionZ() + 30.0f, true, 80.0f);
                if (z <= INVALID_HEIGHT + 1.0f || std::fabs(z - player->GetPositionZ()) > 30.0f || !map->IsOutdoors(x, y, z))
                    return;

                player->SummonCreature(BOULDER_NPC_CASTER, x, y, z, 0.0f, TEMPSUMMON_TIMED_DESPAWN, BOULDER_CASTER_LIFE, player->GetGUID());
            }

            void OnLogout(Player* player) override
            {
                std::lock_guard<std::mutex> lock(_lock);
                _next.erase(player->GetGUID());
            }

        private:
            std::mutex _lock;
            std::unordered_map<ObjectGuid, uint32> _next;
    };
} // namespace KezanBoulders

//67502 - ����������� |cFFFF2222����������� �����-���������!|r$B|TInterface\Icons\INV_Misc_EngGizmos_20.blp:64|t
//67020 - sound - 847 - 16381 - spell 67494
//67502 -67496 ����������� |cFFFF2222�������������!|r$B|TInterface\Icons\INV_Misc_Bomb_07.blp:64|t

//Kaja'mite Deposit
enum misc_data
{
    GO_KAJAMITE_CHUNK       = 195492, //Kaja'mite Chunk
};

class go_kajamite_deposit : public GameObjectScript
{
public:
    go_kajamite_deposit() : GameObjectScript("go_kajamite_deposit") { }

    bool OnGossipHello(Player* player, GameObject* go) override
    {
        if (player->GetQuestStatus(QUEST_LIBERATE_KAJAMITE) == QUEST_STATUS_INCOMPLETE)
        {
            go->SendCustomAnim(0);
            go->SetLootState(GO_JUST_DEACTIVATED);

            uint8 count = urand(1, 4);
            Position pos;
            while(count > 0)
            {
                go->GetRandomPoint(*go, 5.0f, pos);
                go->SummonGameObject(GO_KAJAMITE_CHUNK, pos.m_positionX, pos.m_positionY, pos.m_positionZ, 0, 0, 0, 0, 0, 30000);
                --count;
            }
        }
        return true;
    }
};

// 447: the Gasbot Control Panel sends Gasbot into the KTC headquarters, where it sets the place ablaze
enum Gasbot447
{
    QUEST_447                   = 14125,
    NPC_GASBOT                  = 37598,
    SPELL_GASBOT_GAS_STREAM     = 70256,
    SPELL_GASBOT_EXPLOSION      = 70259,
    POINT_GASBOT_HEADQUARTERS   = 1,
    EVENT_GASBOT_GAS            = 1,
    EVENT_GASBOT_EXPLODE        = 2,
    EVENT_GASBOT_DESPAWN        = 3,
};

Position const GasbotHeadquartersPos = { -8413.0f, 1366.0f, 104.7f, 0.0f };

// 70253 - 447: AICast Gasbot Master
class spell_kezan_gasbot_master : public SpellScriptLoader
{
public:
    spell_kezan_gasbot_master() : SpellScriptLoader("spell_kezan_gasbot_master") { }

    class spell_kezan_gasbot_master_SpellScript : public SpellScript
    {
        PrepareSpellScript(spell_kezan_gasbot_master_SpellScript);

        void HandleAfterCast()
        {
            Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
            if (!player || player->GetQuestStatus(QUEST_447) != QUEST_STATUS_INCOMPLETE)
                return;

            std::list<Creature*> gasbots;
            player->GetCreatureListWithEntryInGrid(gasbots, NPC_GASBOT, 100.0f);
            for (Creature* gasbot : gasbots)
                if (TempSummon* summon = gasbot->ToTempSummon())
                    if (summon->GetSummonerGUID() == player->GetGUID())
                        return;

            Position pos = player->GetNearPosition(2.0f, 0.0f);
            player->SummonCreature(NPC_GASBOT, pos, TEMPSUMMON_TIMED_DESPAWN, 60000, 0, player->GetGUID());
        }

        void Register() override
        {
            AfterCast += SpellCastFn(spell_kezan_gasbot_master_SpellScript::HandleAfterCast);
        }
    };

    SpellScript* GetSpellScript() const override
    {
        return new spell_kezan_gasbot_master_SpellScript();
    }
};

class npc_kezan_gasbot : public CreatureScript
{
public:
    npc_kezan_gasbot() : CreatureScript("npc_kezan_gasbot") { }

    struct npc_kezan_gasbotAI : public ScriptedAI
    {
        npc_kezan_gasbotAI(Creature* creature) : ScriptedAI(creature) { }

        ObjectGuid playerGUID;
        EventMap events;

        void IsSummonedBy(Unit* summoner) override
        {
            playerGUID = summoner->GetGUID();
            me->SetReactState(REACT_PASSIVE);
            me->SetWalk(true);
            me->GetMotionMaster()->MovePoint(POINT_GASBOT_HEADQUARTERS, GasbotHeadquartersPos);
        }

        void MovementInform(uint32 type, uint32 id) override
        {
            if (type == POINT_MOTION_TYPE && id == POINT_GASBOT_HEADQUARTERS)
                events.ScheduleEvent(EVENT_GASBOT_GAS, 500);
        }

        void UpdateAI(uint32 diff) override
        {
            events.Update(diff);

            while (uint32 eventId = events.ExecuteEvent())
            {
                switch (eventId)
                {
                    case EVENT_GASBOT_GAS:
                        DoCast(me, SPELL_GASBOT_GAS_STREAM, true);
                        events.ScheduleEvent(EVENT_GASBOT_EXPLODE, 4000);
                        break;
                    case EVENT_GASBOT_EXPLODE:
                        DoCast(me, SPELL_GASBOT_EXPLOSION, true);
                        if (Player* player = ObjectAccessor::GetPlayer(*me, playerGUID))
                            player->KilledMonsterCredit(NPC_GASBOT);
                        events.ScheduleEvent(EVENT_GASBOT_DESPAWN, 1500);
                        break;
                    case EVENT_GASBOT_DESPAWN:
                        me->DespawnOrUnsummon();
                        break;
                }
            }
        }
    };

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_kezan_gasbotAI(creature);
    }
};

// ===========================================================================
// C-K3 (goblin port, 2026-12-03): 447 sabotage visuals, Life Savings drive and login net, the party's fireworks.
// Ported from MoP 5.4.8 zone_kezan_escape.cpp / zone_kezan.cpp; Legion differences are noted per script.
// ===========================================================================
#include "SpellScript.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "WorldSession.h"
#include "EasternKingdoms/Zones/zone_hillsbrad_scene.h"   // TalkToPlayer: a line to one player only (Legion's creature_text has no personal range)
#include <algorithm>
#include <cmath>
#include <mutex>
#include <unordered_set>

namespace KezanC3
{

// ---------------------------------------------------------------------------
// 14125 "447": the sabotage visuals.
// Each quest goober casts its force spell on the user (Data10: 201735 Defective Generator -> 70197, 201733 Leaky Stove -> 70238,
// 201734 Flammable Bed -> 70245). In 7.3.5 those only put a 100 ms "Master" marker on the player (70223 / 70239, or the 70251
// missile for the bed); the summons that show the sabotage - 70198 / 70241 / 70249 "447: Summon Overloaded Generator / Stove
// Leak / Smoldering Bed" (DEST_NEARBY_ENTRY, conditions: the goober), creatures 37561 / 37590 / 37594 whose SmartAI puts on the
// visual aura (70226 / 70236 / 70250) and despawns after 60 s - were never cast in Legion.
// What the player sees: sparks at the generator, gas at the stove, a smouldering bed, for a minute after each use.
// Sourced: the spells and summons (7.3.5 DB2). Ours (MoP): the force spell makes the user cast the summon instead of
// the marker, once per object and player while his helper lives (a quick second click summons nothing).
// ---------------------------------------------------------------------------
enum Sabotage447
{
    QUEST_447_SABOTAGE                  = 14125,
    SPELL_447_FORCE_GENERATOR           = 70197,
    SPELL_447_FORCE_STOVE               = 70238,
    SPELL_447_FORCE_BED                 = 70245,
    SPELL_447_SUMMON_GENERATOR          = 70198,
    SPELL_447_SUMMON_STOVE              = 70241,
    SPELL_447_SUMMON_BED                = 70249,
    NPC_447_OVERLOADED_GENERATOR        = 37561,
    NPC_447_STOVE_LEAK                  = 37590,
    NPC_447_SMOLDERING_BED              = 37594,
};

class spell_447_sabotage_visual : public SpellScript
{
    PrepareSpellScript(spell_447_sabotage_visual);

    void HandleForceCast(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Player* player = GetHitPlayer();
        if (!player || player->GetQuestStatus(QUEST_447_SABOTAGE) == QUEST_STATUS_REWARDED)
            return;

        uint32 summonSpell = 0, entry = 0;
        switch (GetSpellInfo()->Id)
        {
            case SPELL_447_FORCE_GENERATOR: summonSpell = SPELL_447_SUMMON_GENERATOR; entry = NPC_447_OVERLOADED_GENERATOR; break;
            case SPELL_447_FORCE_STOVE:     summonSpell = SPELL_447_SUMMON_STOVE;     entry = NPC_447_STOVE_LEAK;           break;
            case SPELL_447_FORCE_BED:       summonSpell = SPELL_447_SUMMON_BED;       entry = NPC_447_SMOLDERING_BED;       break;
            default: return;
        }

        std::list<Creature*> live;
        player->GetCreatureListWithEntryInGrid(live, entry, 40.0f);
        for (Creature* helper : live)
            if (helper->IsAlive() && helper->isSummon() && helper->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
                return;

        player->CastSpell(player, summonSpell, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_447_sabotage_visual::HandleForceCast, EFFECT_0, SPELL_EFFECT_FORCE_CAST);
    }
};


// ---------------------------------------------------------------------------
// 14126 "Life Savings": Sassy's drive to the yacht (KB3 B2, ledger 123/129/131/133).
//
// What the player sees (wiki "Life Savings" On the trip; comments 2011-09-01 + replies: Sassy drove in 2012; 2010-12-30 [+12]
// "Villa Mook bowling at the docks leading to the yacht"): "Okay, Sassy, I'm ready to go." -> Sassy (34668 SmartAI 17/18) casts
// 70319 "Force Cast Summon the Hot Rod" on the player, who casts 70321: Hot Rod 37676 at Sassy's spot (condition: nearby 34668),
// the player boarded into seat 1 by its ride spell 66724 "Sassy's Driving", the Sassy accessory 37680 at the wheel (seat 0).
// "Hang on! I'm putting the pedal to the metal!!!" - the car races down from KTC Headquarters; at the bend before the Kaja'Cola
// balloon Sassy says "We'll have to go around.", then yells "OUT OF THE WAY!" and from there runs over the citizens and the mooks
// on the dock (70330 knockback, conditioned to 35063/35075/49218, who walk back to their spot 4 s later). At the end of the dock
// the car jumps onto the deck and skids (70325): "Here we are, safe and... OH NO! We've been double-crossed!"; the player is set
// down on the deck, Chip (to a female) / Candy (to a male) says "We're through, <name>! I'm with Candy/Chip now.", the car and
// Sassy go. Sassy's and the ex's lines go to the rider only (TalkToPlayer).
// Sourced: the spells, the vehicle and its accessory, the lines (BT 37256-37259, 49306/49307). Ours (as MoP): the route (no sniff;
// the corners of a navmesh ground path, every leg checked with a Detour query on Legion's own 0648 mmaps, 2026-12-03: 16 legs,
// 30-103 yd, all complete), the speed (20 yd/s, MoP's car), the timings, where each line is said, the knockback targets, the
// walk back. The deck jump spot of the ladder/mortar is 70390's spell_target_position (LoA's; no TDB row).
//
// Legion (checked in its code):
// - The ride seat 7006 has CAN_CONTROL: boarding charms the car for the player (Unit::SetCharmedBy -> SetClientControl(car, true),
//   AI()->OnCharmed(true), which would swap in PossessedAI). OnCharmed is empty here and the rider's control is taken back on
//   boarding (as Gilneas' bat and UWOW's Mardum ride), so the car drives its legs and the player cannot steer.
// - A vehicle summon is the player's minion: Unit::_ExitVehicle despawns it 200 ms after its owner leaves, so the ex's line is
//   scheduled on the player, not on the car.
// - The exit spot: _ExitVehicle asks the car's CalcExitVehiclePos (the aura removal runs it at once inside ExitVehicle); it puts
//   the rider on the deck when the car stands there. _ExitVehicle restarts the fall height at the exit spot.
// - Logout while seated: WorldSession::LogoutPlayer saves the player (in the car, on the route), then CleanupsBeforeDelete ->
//   ExitVehicle -> PassengerBoarded(false) with PlayerLogout() set: the car marks him and player_kezan_life_savings puts him on
//   the deck at his next login.
// Exit paths: the rider gone mid-ride (logout: marked; any other exit on the spot while alive: sent to the deck), a leg that does
// not arrive in 15 s (retried once without path finding, then the player is set down and sent to the deck), nobody boarding in
// 5 s (unsummoned). The gossip stays while the quest is complete, so a failed ride can be asked for again.
// ---------------------------------------------------------------------------
enum LifeSavingsRide
{
    MAP_KEZAN                           = 648,
    QUEST_LIFE_SAVINGS                  = 14126,
    SPELL_LIFE_SAVINGS_COMPLETE         = 91847, // the quest's RewardSpell: movie 22 + screen effect (aura 260, AreaGroup Kezan)
    SPELL_LIFE_SAVINGS_TELEPORT         = 74100, // bind + teleport to the Lost Isles beach (stp 74100, 2026_12_22_44)
    AREA_SHIPWRECK_SHORE                = 4721,  // where 74100 binds (EffectBind takes the destination's area)

    NPC_LIFE_SAVINGS_HOT_ROD            = 37676, // Vehicle 592: seat 0 (6986) Sassy, seat 1 (7006) the player
    NPC_SASSY_DRIVER                    = 37680, // vehicle_template_accessory 37676 seat 0
    NPC_CANDY_CANE                      = 35053,
    NPC_CHIP_ENDALE                     = 35054,

    SPELL_HOT_ROD_SKID                  = 70325, // "Life Savings: Hot Rod Skid"
    SPELL_HOT_ROD_RIDE_KNOCKBACK        = 70330, // "Life Savings: Hot Rod - Knockback" (cone, conditioned to the run-over crowd)
    SPELL_ROPE_LADDER_JUMP              = 70390, // "Life Savings: Rope Ladder", jump to spell_target_position (on the deck)

    TALK_SASSY_GO_AROUND                = 0,     // creature_text 37680, BT 37257-37259
    TALK_SASSY_OUT_OF_THE_WAY           = 1,
    TALK_SASSY_DOUBLE_CROSSED           = 2,
    TALK_SASSY_PEDAL_TO_THE_METAL       = 3,     // BT 37256, as the car sets off
    TALK_EX_WERE_THROUGH                = 3,     // creature_text 35053 (BT 49306) / 35054 (BT 49307)

    POINT_RIDE_FIRST                    = 1,     // MovePoint ids 1..N follow RideRoute
    POINT_RIDE_JUMP                     = 100,

    RIDE_ROUTE_SAY_GO_AROUND            = 4,     // index in RideRoute reached -> line
    RIDE_ROUTE_YELL_OUT_OF_THE_WAY      = 5,     // and the knockback from here to the jump

    RIDE_START_DELAY                    = 1500,  // let the boarding finish
    RIDE_BOARD_WAIT                     = 5000,  // nobody boarded: unsummon
    RIDE_LEG_TIMEOUT                    = 15000, // a leg is at most ~105 yd at 20 yd/s
    RIDE_KNOCKBACK_PERIOD               = 500,
    RIDE_EJECT_DELAY                    = 2500,  // after landing
    RIDE_EX_LINE_DELAY                  = 1500,  // after the eject
    RIDE_SEND_TO_DECK_DELAY             = 500,
};

static float const RideSpeed = 20.0f;            // MoP's car (speed_run 2.857); Legion's template runs 8 yd/s
static float const RideJumpSpeedXY = 20.0f;
static float const RideJumpSpeedZ = 10.0f;

// HQ -> highway -> around the Kaja'Cola balloon -> docks (MoP's route; Detour on Legion's mmaps: every leg a complete path).
static Position const RideRoute[] =
{
    { -8384.0f, 1344.0f, 102.3f },
    { -8341.3f, 1365.3f,  89.2f },
    { -8278.4f, 1370.7f,  65.2f },
    { -8254.1f, 1375.2f,  51.6f },
    { -8214.9f, 1417.9f,  33.2f }, // "We'll have to go around."
    { -8154.1f, 1500.5f,  36.9f }, // "OUT OF THE WAY!" - runs people over from here on
    { -8130.7f, 1553.3f,  12.4f },
    { -8085.3f, 1621.3f,   7.9f },
    { -8077.9f, 1664.0f,  11.9f },
    { -8080.3f, 1719.2f,  18.6f },
    { -8088.0f, 1787.5f,  25.5f },
    { -8071.2f, 1804.5f,  35.7f },
    { -8021.3f, 1813.3f,  34.6f },
    { -7954.1f, 1829.9f,   8.1f }, // the Villa Mooks on the dock ("mook bowling")
    { -7914.7f, 1830.7f,   5.7f },
    { -7881.0f, 1827.9f,   4.3f }, // end of the dock (the deck is not reachable on foot: Detour finds no path onto it)
};
static uint32 const RideRouteSize = sizeof(RideRoute) / sizeof(RideRoute[0]);

// The deck: the car lands 5 yd from the Trade Prince 35222 (189977) and the player is set down beside it.
static Position const RideDeckLanding = { -7851.0f, 1840.4f, 7.9f, 0.0f };
static Position const RideDeckExit    = { -7850.4f, 1840.0f, 7.9f, 0.4f };

// Sassy's copy outside KTC Headquarters (189840): the only place a ride may start.
static Position const RideStartSassy  = { -8423.26f, 1324.7f, 101.9f, 0.0f };

// Distance from p to the segment a-b in the xy plane.
static float DistToSegment2d(Position const& p, Position const& a, Position const& b)
{
    float const dx = b.GetPositionX() - a.GetPositionX(), dy = b.GetPositionY() - a.GetPositionY();
    float const len2 = dx * dx + dy * dy;
    float t = 0.0f;
    if (len2 > 0.0f)
        t = std::max(0.0f, std::min(1.0f, ((p.GetPositionX() - a.GetPositionX()) * dx + (p.GetPositionY() - a.GetPositionY()) * dy) / len2));
    float const qx = a.GetPositionX() + dx * t, qy = a.GetPositionY() + dy * t;
    return std::sqrt((p.GetPositionX() - qx) * (p.GetPositionX() - qx) + (p.GetPositionY() - qy) * (p.GetPositionY() - qy));
}

// A player saved somewhere along the ride (he logged out in the car): true when within 20 yd of the route.
static bool IsOnRideRoute(Position const& p)
{
    if (DistToSegment2d(p, RideStartSassy, RideRoute[0]) <= 20.0f)
        return true;
    for (uint32 i = 0; i + 1 < RideRouteSize; ++i)
        if (DistToSegment2d(p, RideRoute[i], RideRoute[i + 1]) <= 20.0f)
            return true;
    return DistToSegment2d(p, RideRoute[RideRouteSize - 1], RideDeckLanding) <= 20.0f;
}

// Riders whose session closed during the drive: only they are put on the deck at their next login. Written on map 648's thread
// (the car's AI), read at login on the world thread (OnLoadFromDB): hence the lock. Lives until the worldserver stops; a player
// whose ride was cut by a restart walks back to Sassy and asks again (the option stays while the quest is complete).
static std::mutex RideLoggedOutLock;
static std::unordered_set<ObjectGuid::LowType> RideLoggedOut;

static void MarkRideLoggedOut(ObjectGuid const& guid)
{
    std::lock_guard<std::mutex> lock(RideLoggedOutLock);
    RideLoggedOut.insert(guid.GetCounter());
}

static bool TakeRideLoggedOut(ObjectGuid const& guid)
{
    std::lock_guard<std::mutex> lock(RideLoggedOutLock);
    return RideLoggedOut.erase(guid.GetCounter()) != 0;
}

static void SendRideToDeck(Player* player)
{
    // The lambda lives in the player's own function list: it goes with him.
    player->AddDelayedEvent(RIDE_SEND_TO_DECK_DELAY, [player]()
    {
        if (player->IsInWorld() && player->IsAlive() && player->GetMapId() == MAP_KEZAN && !player->IsOnVehicle())
            player->NearTeleportTo(RideDeckExit);
    });
}

// Kezan (zone 4737) lies west of x = -7000 on map 648 and the Lost Isles (zone 4720) east of x = 0.
static bool IsOnKezan(float x)
{
    return x < -7000.0f;
}

struct npc_life_savings_hot_rod : public ScriptedAI
{
    enum RidePhase
    {
        RIDE_WAITING,
        RIDE_STARTING,
        RIDE_DRIVING,
        RIDE_JUMPING,
        RIDE_LANDED,
        RIDE_DONE,
    };

    explicit npc_life_savings_hot_rod(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override { }
    void OnCharmed(bool /*apply*/) override { }
    void AttackStart(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetWalk(false);
        _phase = RIDE_WAITING;
        _timer = RIDE_BOARD_WAIT;

        // Summoned anywhere but at the HQ Sassy (the yacht copy shares her menu; its option is hidden by a condition): no ride.
        if (me->GetExactDist2d(&RideStartSassy) > 60.0f)
        {
            _phase = RIDE_DONE;
            me->DespawnOrUnsummon();
        }
    }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        Player* player = who->ToPlayer();
        if (!player)
            return;

        if (apply)
        {
            // The car is the summoner's alone: put anyone else out.
            ObjectGuid const summoner = me->isSummon() ? me->ToTempSummon()->GetSummonerGUID() : ObjectGuid::Empty;
            if (player->GetGUID() != summoner || _phase != RIDE_WAITING || !_riderGuid.IsEmpty())
            {
                if (player->GetGUID() != _riderGuid)
                    player->AddDelayedEvent(1, [player]()
                    {
                        if (player->IsInWorld() && player->GetVehicleBase() && player->GetVehicleBase()->GetEntry() == NPC_LIFE_SAVINGS_HOT_ROD)
                            player->ExitVehicle();
                    });
                return;
            }

            // The seat charmed the car for him (CAN_CONTROL): Sassy drives, he rides
            player->SetClientControl(me, false);
            _riderGuid = player->GetGUID();
            _phase = RIDE_STARTING;
            _timer = RIDE_START_DELAY;
            return;
        }

        if (player->GetGUID() != _riderGuid || _phase == RIDE_DONE || _ejecting)
            return;

        // Gone before the deck: logout, death, teleport, anything that took him out of the seat.
        TC_LOG_DEBUG("scripts", "npc_life_savings_hot_rod: %s left the ride at point %u", player->GetName(), _point);
        _phase = RIDE_DONE;
        _knockback = false;
        me->DespawnOrUnsummon(1000);

        if (player->GetSession() && player->GetSession()->PlayerLogout())
            MarkRideLoggedOut(player->GetGUID());
        else if (player->IsInWorld() && player->IsAlive() && player->GetMapId() == MAP_KEZAN &&
            player->GetDistance(me) < 50.0f && player->GetQuestStatus(QUEST_LIFE_SAVINGS) == QUEST_STATUS_COMPLETE)
            SendRideToDeck(player);
    }

    // Asked by Unit::_ExitVehicle for every passenger leaving: the rider set down on the deck lands beside the car.
    void CalcExitVehiclePos(Position& pos) override
    {
        if (_ejecting && me->GetExactDist2d(&RideDeckLanding) < 10.0f)
            pos.Relocate(RideDeckExit);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (_phase == RIDE_DRIVING && type == POINT_MOTION_TYPE && id == POINT_RIDE_FIRST + _point)
        {
            Player* player = GetRider();
            if (_point == RIDE_ROUTE_SAY_GO_AROUND)
                SassyTalk(TALK_SASSY_GO_AROUND, player);
            else if (_point == RIDE_ROUTE_YELL_OUT_OF_THE_WAY)
            {
                SassyTalk(TALK_SASSY_OUT_OF_THE_WAY, player);
                _knockback = true;
                _knockTimer = 0;
            }

            ++_point;
            _retried = false;
            if (_point < RideRouteSize)
                StartLeg(true);
            else
            {
                _knockback = false;
                _phase = RIDE_JUMPING;
                _timer = RIDE_LEG_TIMEOUT;
                me->GetMotionMaster()->MoveJump(RideDeckLanding, RideJumpSpeedXY, RideJumpSpeedZ, POINT_RIDE_JUMP);
            }
            return;
        }

        if (_phase == RIDE_JUMPING && type == EFFECT_MOTION_TYPE && id == POINT_RIDE_JUMP)
            Land();
    }

    void UpdateAI(uint32 diff) override
    {
        // A 37676 that was not summoned (none is spawned) is scenery, not a ride.
        if (_phase == RIDE_DONE || !me->isSummon())
            return;

        if (_phase != RIDE_WAITING && _phase != RIDE_LANDED && !GetRider())
        {
            // The rider vanished without PassengerBoarded (removed from the world with the car).
            if (!ObjectAccessor::FindPlayer(_riderGuid))
                MarkRideLoggedOut(_riderGuid);
            _phase = RIDE_DONE;
            _knockback = false;
            me->DespawnOrUnsummon(1000);
            return;
        }

        if (_knockback)
        {
            if (_knockTimer <= diff)
            {
                me->CastSpell(me, SPELL_HOT_ROD_RIDE_KNOCKBACK, true);
                _knockTimer = RIDE_KNOCKBACK_PERIOD;
            }
            else
                _knockTimer -= diff;
        }

        if (_timer > diff)
        {
            _timer -= diff;
            return;
        }
        _timer = 0;

        switch (_phase)
        {
            case RIDE_WAITING:
                // Summoned, nobody boarded.
                _phase = RIDE_DONE;
                me->DespawnOrUnsummon();
                break;
            case RIDE_STARTING:
                _phase = RIDE_DRIVING;
                _point = 0;
                _retried = false;
                SassyTalk(TALK_SASSY_PEDAL_TO_THE_METAL, GetRider());
                StartLeg(true);
                break;
            case RIDE_DRIVING:
                // The leg never arrived: once more in a straight line, then give up.
                if (!_retried)
                {
                    _retried = true;
                    StartLeg(false);
                }
                else
                    GiveUp();
                break;
            case RIDE_JUMPING:
                Land();
                break;
            case RIDE_LANDED:
                LandedStep();
                break;
            default:
                break;
        }
    }

private:
    Player* GetRider() const
    {
        if (_riderGuid.IsEmpty())
            return nullptr;
        Player* player = ObjectAccessor::GetPlayer(*me, _riderGuid);
        if (!player || player->GetVehicleBase() != me)
            return nullptr;
        return player;
    }

    void SassyTalk(uint8 group, Player* player)
    {
        if (!player || !me->GetVehicleKit())
            return;
        if (Unit* passenger = me->GetVehicleKit()->GetPassenger(0))
            if (Creature* sassy = passenger->ToCreature())
                if (sassy->GetEntry() == NPC_SASSY_DRIVER)
                    TalkToPlayer(sassy, group, player);
    }

    void StartLeg(bool generatePath)
    {
        Position const& p = RideRoute[_point];
        me->GetMotionMaster()->MovePoint(POINT_RIDE_FIRST + _point, p.GetPositionX(), p.GetPositionY(), p.GetPositionZ(), generatePath, RideSpeed);
        _timer = RIDE_LEG_TIMEOUT;
    }

    void Land()
    {
        if (_phase != RIDE_JUMPING)
            return;

        _phase = RIDE_LANDED;
        _landedStep = 0;
        _timer = RIDE_EJECT_DELAY;
        me->CastSpell(me, SPELL_HOT_ROD_SKID, true);
        SassyTalk(TALK_SASSY_DOUBLE_CROSSED, GetRider());
    }

    void LandedStep()
    {
        switch (_landedStep++)
        {
            case 0:
                if (Player* player = GetRider())
                {
                    // PassengerBoarded(false) must not take this exit for an abort; CalcExitVehiclePos puts him on the deck.
                    _ejecting = true;
                    player->ExitVehicle();
                    _ejecting = false;
                    // The jump's 15 s fallback may have left the car elsewhere: then he is sent to the deck.
                    if (player->GetExactDist2d(&RideDeckExit) > 3.0f)
                        SendRideToDeck(player);

                    // The ex's line runs on the player: the core unsummons the car (his minion) 200 ms after he leaves it.
                    player->AddDelayedEvent(RIDE_EX_LINE_DELAY, [player]()
                    {
                        if (!player->IsInWorld() || player->GetMapId() != MAP_KEZAN)
                            return;
                        uint32 const ex = player->getGender() == GENDER_FEMALE ? NPC_CHIP_ENDALE : NPC_CANDY_CANE;
                        if (Creature* speaker = player->FindNearestCreature(ex, 40.0f))
                            TalkToPlayer(speaker, TALK_EX_WERE_THROUGH, player);
                    });
                }
                _timer = RIDE_EX_LINE_DELAY;
                break;
            default:
                _phase = RIDE_DONE;
                me->DespawnOrUnsummon();
                break;
        }
    }

    // A leg failed twice: set the player down and send him to the deck.
    void GiveUp()
    {
        Player* player = GetRider();
        TC_LOG_DEBUG("scripts", "npc_life_savings_hot_rod: leg %u did not arrive, the rider is sent to the deck", _point);
        _phase = RIDE_DONE;
        _knockback = false;
        if (player)
        {
            _ejecting = true;   // not an abort: no second send from PassengerBoarded
            player->ExitVehicle();
            _ejecting = false;
            SendRideToDeck(player);
        }
        me->DespawnOrUnsummon(1000);
    }

    ObjectGuid _riderGuid;
    uint8 _phase = RIDE_WAITING;
    uint32 _timer = RIDE_BOARD_WAIT;
    uint32 _point = 0;
    uint8 _landedStep = 0;
    bool _retried = false;
    bool _ejecting = false;
    bool _knockback = false;
    uint32 _knockTimer = 0;
};

// 70330 "Life Savings: Hot Rod - Knockback": whoever the car ran over (conditions: Kezan Citizens 35063/35075, Villa Mooks 49218)
// gets up and walks back to his spot. Ours.
class spell_life_savings_hot_rod_knockback : public SpellScript
{
    PrepareSpellScript(spell_life_savings_hot_rod_knockback);

    void HandleAfterHit()
    {
        Creature* target = GetHitCreature();
        if (!target || !target->IsAlive())
            return;

        // The lambda lives in the target's own function list: it goes with him.
        target->AddDelayedEvent(4000, [target]()
        {
            if (target->IsAlive() && !target->isInCombat())
                target->GetMotionMaster()->MoveTargetedHome();
        });
    }

    void Register() override
    {
        AfterHit += SpellHitFn(spell_life_savings_hot_rod_knockback::HandleAfterHit);
    }
};

// 70389 "Life Savings: Rope Ladder - Cover" (gameobject 201791, in the water by the yacht; KP's 2026_12_22_54 spawns it) and 92629
// "Last Chance Yacht Boarding Mortar - Cover" (gameobject 207355, on the dock): both are a bare SCRIPT_EFFECT on the user; the
// ladder's real spell is 70390 "Life Savings: Rope Ladder" (jump to its spell_target_position on the deck). The mortar has no
// destination of its own anywhere (MoP, both TDBs): it uses 70390's too (ours). Wiki: both were added by the 2010-12-08 hotfix so
// that a player who falls in or reaches the dock on foot can board.
class spell_life_savings_yacht_boarding : public SpellScript
{
    PrepareSpellScript(spell_life_savings_yacht_boarding);

    void HandleScript(SpellEffIndex /*effIndex*/)
    {
        if (Player* player = GetHitPlayer())
            player->CastSpell(player, SPELL_ROPE_LADDER_JUMP, true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_life_savings_yacht_boarding::HandleScript, EFFECT_0, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 14126 "Life Savings": the login net (KB3 B1 and the ride's logout exit). Ours: no source says what retail did on a disconnect.
// OnLoadFromDB runs after Player::LoadFromDB and before AddPlayerToMap (CharacterHandler.cpp): the player is in no map yet, so
// Relocate places him before the client is told where he is.
// - A rider whose session closed during Sassy's drive (marked by the car, the jump included) and who logs in with the quest still
//   complete, on the route, is put on the yacht's deck, where the ride would have left him. Nobody else with the quest complete is
//   moved (a player who logged out on the deck stays there to hand it in).
// - At the hand-in the RewardSpell 91847 plays the movie, and quest_end_scripts 14126 (2026_12_22_44) has the player cast 74100
//   2 s later: bind at the beach (area 4721) and a near teleport there, at once, under the movie (map 648 both sides; only a far
//   teleport waits for the movie). A logout in those 2 s leaves the player saved on Kezan with 14126 rewarded: the queued script
//   step finds no target, and nothing would ever move him (Kezan has no way out). He is put on the 74100 landing point and his
//   hearthstone is bound there if it still points at Kezan.
// - The 91847 screen effect is saved with the player (Legion has no DONT_SAVE attribute table): taken off at login, when no movie
//   can be playing. Arriving on the Lost Isles also clears it (Player::UpdateAreaDependentAuras, its AreaGroup is Kezan).
class player_kezan_life_savings : public PlayerScript
{
public:
    player_kezan_life_savings() : PlayerScript("player_kezan_life_savings") { }

    void OnLoadFromDB(Player* player) override
    {
        if (player->GetMapId() != MAP_KEZAN || !IsOnKezan(player->GetPositionX()))
            return;

        if (player->GetQuestStatus(QUEST_LIFE_SAVINGS) == QUEST_STATUS_COMPLETE)
        {
            Position const pos = player->GetPosition();
            if (!TakeRideLoggedOut(player->GetGUID()) || !IsOnRideRoute(pos))
                return;

            TC_LOG_DEBUG("scripts", "player_kezan_life_savings: %s logged in on Sassy's route at %.1f %.1f %.1f, moved to the yacht's deck",
                player->GetName(), pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ());
            player->Relocate(RideDeckExit);
            player->SetFallInformation(0, RideDeckExit.GetPositionZ());
            // LoadFromDB stored the recall position at the saved spot
            player->SaveRecallPosition();
            return;
        }

        if (player->GetQuestStatus(QUEST_LIFE_SAVINGS) != QUEST_STATUS_REWARDED)
            return;

        SpellTargetPosition const* landing = sSpellMgr->GetSpellTargetPosition(SPELL_LIFE_SAVINGS_TELEPORT);
        if (!landing || landing->target_mapId != MAP_KEZAN)
            return;

        TC_LOG_DEBUG("scripts", "player_kezan_life_savings: %s logged in on Kezan at %.1f %.1f %.1f with Life Savings rewarded, moved to the Lost Isles landing",
            player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());

        Position const pos(landing->target_X, landing->target_Y, landing->target_Z, landing->target_Orientation);
        player->Relocate(pos);
        player->SetFallInformation(0, pos.GetPositionZ());
        player->SaveRecallPosition();

        if (player->m_homebindMapId == MAP_KEZAN && IsOnKezan(player->m_homebindX))
            player->SetHomebind(WorldLocation(MAP_KEZAN, pos), AREA_SHIPWRECK_SHORE);
    }

    void OnLogin(Player* player) override
    {
        if (player->HasAura(SPELL_LIFE_SAVINGS_COMPLETE))
            player->RemoveAurasDueToSpell(SPELL_LIFE_SAVINGS_COMPLETE);
    }
};


// ---------------------------------------------------------------------------
// 14113/14153 "Life of the Party": 66912 "Fireworks" (party bar): effect 1 launches one of the three cosmetic firework spells on
// the caster (66917 blue, 66918 green, 66919 red: self-target dummies with the visual). In Legion the effect had no script and
// nothing was seen. The partygoers' needs are SmartAI (they react to effect 0). Ours: the pick at random (MoP's base script).
// ---------------------------------------------------------------------------
class spell_kezan_fireworks : public SpellScript
{
    PrepareSpellScript(spell_kezan_fireworks);

    void HandleFireworks(SpellEffIndex /*effIndex*/)
    {
        static uint32 const fireworks[3] = { 66917, 66918, 66919 }; // blue, green, red
        if (Unit* caster = GetCaster())
            caster->CastSpell(caster, fireworks[urand(0, 2)], true);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_kezan_fireworks::HandleFireworks, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

} // namespace KezanC3

// Registered from AddSC_kezan (one call, so the other C++ sections' registrations merge around it).
static void AddSC_kezan_c_k3()
{
    using namespace KezanC3;
    RegisterSpellScript(spell_447_sabotage_visual);
    RegisterCreatureAI(npc_life_savings_hot_rod);
    RegisterSpellScript(spell_life_savings_hot_rod_knockback);
    RegisterSpellScript(spell_life_savings_yacht_boarding);
    new player_kezan_life_savings();
    RegisterSpellScript(spell_kezan_fireworks);
}
// ===========================================================================
// end C-K3
// ===========================================================================

// ---------------------------------------------------------------------------------------------------------------------
// Waltz Right In (14123): the Keensnout Potbelly pigs (35613) in Gallywix's villa smell a player through Hobart's cap
// only from close by. A deliberate deviation the user decided (2026-12-05): at the normal aggro radius (about 13 yd for a
// level 3 pig and a level 5 player, Creature::GetAttackDistance) two pigs wandering 10 yd make the quest impossible.
// SmartAI cannot do this here: a passive or defensive creature gets no MoveInLineOfSight at all
// (shouldCallMoveInLineOfSight, GridNotifiers.cpp, needs REACT_AGGRESSIVE), so an OOC_LOS row never fires, and an
// aggressive one also pulls at the full radius (SmartAI::MoveInLineOfSight). So the pig stays aggressive (fights back
// when attacked, joins a pack call) and only its notice range is replaced. Only players are noticed; a pet or creature
// walking by is ignored, a pet that attacks it is fought (no strip: a pet has no cap). Its two former SmartAI rows are
// here: Boar Charge on aggro, and the strip of the cap from whoever it engaged.
// ---------------------------------------------------------------------------------------------------------------------
namespace KezanPotbelly
{
    enum PotbellyData
    {
        POTBELLY_SPELL_BOAR_CHARGE      = 3385,
        POTBELLY_SPELL_MOOK_CAP         = 67435,    // Hobart's Ingenious Cap of Mook Foolery
    };

    // The one knob: how near (yd, IsWithinDistInMap, so plus both bounding radii) a player must come to be noticed.
    // canStartAttack still applies the normal radius as well, so the pig never notices from farther than before.
    float const POTBELLY_SPOT_RANGE     = 6.0f;

    struct npc_kezan_keensnout_potbelly : public ScriptedAI
    {
        explicit npc_kezan_keensnout_potbelly(Creature* creature) : ScriptedAI(creature) { }

        void MoveInLineOfSight(Unit* who) override
        {
            if (!who || !who->IsPlayer() || me->getVictim() || me->isInCombat())
                return;

            // canStartAttack: hostility, GM and flags, the Z gap, the normal aggro radius and line of sight
            if (!me->IsWithinDistInMap(who, POTBELLY_SPOT_RANGE) || !me->canStartAttack(who, false))
                return;

            AttackStart(who);
        }

        void EnterCombat(Unit* who) override
        {
            DoCast(me, POTBELLY_SPELL_BOAR_CHARGE);     // as the SmartAI row did: on self, once per fight

            // the mooks (reaction forced to neutral by the cap) turn hostile; spell_area gives the cap back later
            if (who)
                who->RemoveAurasDueToSpell(POTBELLY_SPELL_MOOK_CAP);
        }

        void UpdateAI(uint32 /*diff*/) override
        {
            if (!UpdateVictim())
                return;

            DoMeleeAttackIfReady();
        }
    };
} // namespace KezanPotbelly

static void AddSC_kezan_potbelly()
{
    using namespace KezanPotbelly;
    RegisterCreatureAI(npc_kezan_keensnout_potbelly);
}

void AddSC_kezan()
{
    new npc_defiant_troll;
    //new npc_hot_rod();
    new npc_roling_friends();
    new npc_roling_friends_guard();
    new npc_bilgewater_buccaneer_click();
    new npc_bilgewater_buccaneer();
    new npc_bilgewater_buccaneer_2();
    //new npc_steamwheedle_shark();
    new spell_gen_stop_playing_current_music();
    new spell_gen_radio();
    new spell_great_bank_heist();
    new spell_gen_bank_hacking_spell();
    new npc_hack_bank_controller();
    new go_kajamite_deposit();
    new spell_kezan_gasbot_master();
    new npc_kezan_gasbot();
    new KezanHotRod::npc_hot_rod();
    new KezanHotRod::spell_kezan_hot_rod_knockback();
    new KezanHotRod::player_kezan_homie_followers();
    new KezanHotRod::npc_kezan_hired_looter();
    new KezanFootball::npc_kezan_steamwheedle_shark();
    new KezanFootball::spell_kezan_fourth_and_goal_kick();
    new KezanFootball::player_kezan_football();
    new KezanBoulders::npc_kezan_bazillion_boulder_caster();
    new KezanBoulders::player_kezan_bazillion_boulders();
    AddSC_kezan_c_k3();
    AddSC_kezan_potbelly();
}