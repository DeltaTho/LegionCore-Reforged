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

// Western Plaguelands: the first battle of Andorhal (both factions). Every creature here is in phase 259 (the first battle's
// stage, phase_definitions zone 28 entry 10); summons inherit it.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "Group.h"
#include "Player.h"
#include "ObjectAccessor.h"
#include "TemporarySummon.h"
#include "wpl_sparring.h"

/*######
## The fight in the streets: the Scourge and the soldiers spar until a player joins in; the Opengut Behemoths one-shot soldiers
######*/

// 44315 Desiccated Magus, 44316 Desiccated Spearman, 44326 Andorhal Deathguard, 44328 Andorhal Defender (and the second battle's
// soldiers if scope B gives them this ScriptName): their SmartAI with the 85 % cap of wpl_sparring.h.
struct npc_wpl_andorhal_sparring : public WplSparringAI
{
    explicit npc_wpl_andorhal_sparring(Creature* creature) : WplSparringAI(creature) { }
};

enum OpengutBehemoth
{
    SPELL_OPENGUT_CLEAVE            = 83136     // physical damage + knockback; no source casts it
};

uint32 const OpengutCleaveFirstMin  = 3000;     // "after a few seconds" on each new soldier
uint32 const OpengutCleaveFirstMax  = 5000;
uint32 const OpengutCleaveRepeatMin = 6000;
uint32 const OpengutCleaveRepeatMax = 9000;

// Only creatures nobody plays: soldiers, never players, their pets, guardians, totems or vehicles
static bool IsOpengutCleaveNpcTarget(Unit const* target)
{
    return target && target->IsCreature() && WplSparring::IsNpc(target);
}

// 44562 - Opengut Behemoth
// Retail (a video the user found; Wowhead, The Battle for Andorhal 27159: "the abominations will, after a few seconds, use a
// one-shot ability on horde/alliance NPCs - but never on players"; War Machines 26923: "throwing my deathguards around like
// ragdolls"): a Behemoth fighting a soldier one-shots it. The spell is MoP's inference: Opengut Cleave 83136 ("Inflicts physical
// damage, knocking the target back"), next to Summon Andorhal Deathguard/Defender 83121/83135 in the spell data. Cleave 40504,
// Scourge Hook 50335 and the attacks on the soldiers within 5 yd are its SmartAI rows; the 85 % cap is the sparring AI's.
// MoP's sight filter (fight on sight only what faction 974 hates) is not needed: in phase 259 it sees only the first battle.
struct npc_wpl_opengut_behemoth : public WplSparringAI
{
    explicit npc_wpl_opengut_behemoth(Creature* creature) : WplSparringAI(creature) { }

    void Reset() override
    {
        WplSparringAI::Reset();
        _cleaveVictim.Clear();
        _cleaveTimer = 0;
    }

    void UpdateAI(uint32 diff) override
    {
        WplSparringAI::UpdateAI(diff);

        if (!me->IsAlive() || !me->isInCombat())
            return;

        Unit* victim = me->getVictim();
        if (!IsOpengutCleaveNpcTarget(victim))
        {
            _cleaveVictim.Clear();
            return;
        }

        if (victim->GetGUID() != _cleaveVictim)
        {
            _cleaveVictim = victim->GetGUID();
            _cleaveTimer = urand(OpengutCleaveFirstMin, OpengutCleaveFirstMax);
            return;
        }

        if (_cleaveTimer > diff)
        {
            _cleaveTimer -= diff;
            return;
        }

        if (me->HasUnitState(UNIT_STATE_CASTING) || !me->IsWithinMeleeRange(victim))
            return;

        DoCastVictim(SPELL_OPENGUT_CLEAVE);
        _cleaveTimer = urand(OpengutCleaveRepeatMin, OpengutCleaveRepeatMax);
    }

private:
    ObjectGuid _cleaveVictim;
    uint32 _cleaveTimer = 0;
};

// 83136 - Opengut Cleave
// An NPC target dies on the hit whatever its health and its 85 % cap (Kill bypasses DamageTaken); any other target (none: the
// Behemoth casts it only on NPCs) takes the spell's normal damage and knockback.
class spell_wpl_opengut_cleave : public SpellScript
{
    PrepareSpellScript(spell_wpl_opengut_cleave);

    void HandleDamage(SpellEffIndex effIndex)
    {
        Unit* caster = GetCaster();
        Unit* target = GetHitUnit();
        if (!caster || !target || !target->IsAlive() || !IsOpengutCleaveNpcTarget(target))
            return;

        PreventHitDefaultEffect(effIndex);
        caster->Kill(target, false, GetSpellInfo());
    }

    // No knockback for a corpse
    void HandleKnockBack(SpellEffIndex effIndex)
    {
        if (Unit* target = GetHitUnit())
            if (!target->IsAlive())
                PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_wpl_opengut_cleave::HandleDamage, EFFECT_0, SPELL_EFFECT_SCHOOL_DAMAGE);
        OnEffectHitTarget += SpellEffectFn(spell_wpl_opengut_cleave::HandleKnockBack, EFFECT_1, SPELL_EFFECT_KNOCK_BACK);
    }
};

/*######
## The Endless Flow (26922 Horde, 27161 Alliance): the burning bone piles raise Stickbone Berserkers
######*/

enum EndlessFlow
{
    NPC_STICKBONE_BERSERKER                     = 44329,

    SPELL_HAND_GRENADE                          = 83108,    // the quests' grenades 60678 / 60849
    SPELL_SUMMON_STICKBONE_BERSERKER_MISSILE    = 82875,    // random spot near the caster, triggers 82861 (summon 44329, 40 s)
    SPELL_ENDLESS_FLOW_KILL_CREDIT              = 83109     // credit 44360 to players around, kills berserkers around (conditions)
};

// The pile is on the tower's ground floor: only players this close make it raise berserkers (every static berserker the sniff
// caught at the two towers stood within this range of its pile)
float const AnimusPlayerRange                   = 40.0f;
// "the bones spew them at a rate of about 1 every second until there are 15 or 20 there" (Wowhead, The Endless Flow 27161)
size_t const AnimusMaxBerserkers                = 15;
uint32 const AnimusRaiseInterval                = 1 * IN_MILLISECONDS;
uint32 const AnimusDespawnDelay                 = 2 * IN_MILLISECONDS;  // the burning Shadowflame State shows before it goes
uint32 const BerserkerMissileFlightMs           = 4 * IN_MILLISECONDS;  // 82875 flies at 5 yd/s over a few yards

// Drops berserkers that are gone or dead and missiles that never summoned
static void PruneBerserkers(Creature* me, GuidSet& berserkers, std::vector<uint32>& missiles, bool outOfCombatTimer)
{
    for (auto itr = berserkers.begin(); itr != berserkers.end();)
    {
        Creature* berserker = ObjectAccessor::GetCreature(*me, *itr);
        if (!berserker || !berserker->IsInWorld() || !berserker->IsAlive())
        {
            itr = berserkers.erase(itr);
            continue;
        }

        // 82861's summons get a 40 s TEMPSUMMON_TIMED_DESPAWN that also runs in a fight; it is set after JustSummoned
        // (WorldObject::SummonCreature), so it is changed here: TIMED_OR_DEAD_DESPAWN restarts the timer while they fight
        if (outOfCombatTimer)
            if (TempSummon* summon = berserker->ToTempSummon())
                summon->SetTempSummonType(TEMPSUMMON_TIMED_OR_DEAD_DESPAWN);
        ++itr;
    }

    uint32 const now = getMSTime();
    while (!missiles.empty() && getMSTimeDiff(missiles.front(), now) > BerserkerMissileFlightMs)
        missiles.erase(missiles.begin());
}

// 44360 - Scourge Bone Animus Bunny
// The burning bone pile on the ground floor of each Andorhal tower. While a player is near, it raises a Stickbone Berserker
// about every second until 15 of its own stand; a killed one is replaced at once ("they respawn immediately after you kill
// them"). A Hand Grenade on the pile destroys it: Legion's two SmartAI rows of the pile still run (kill credit 44360 to the
// thrower, Shadowflame State 82880), 83109 gives the credit to the players around and kills the berserkers near it ("Any
// skellies hitting you when you do that die with it"), the idle berserkers go with it, and it is back after its respawn time
// (15 s: "The respawn on the bone pile is about 15 seconds").
struct npc_wpl_scourge_bone_animus : public SmartAI
{
    explicit npc_wpl_scourge_bone_animus(Creature* creature) : SmartAI(creature) { }

    // Also called when the pile comes back (Creature::Respawn)
    void Reset() override
    {
        SmartAI::Reset();
        _destroyed = false;
    }

    void JustSummoned(Creature* summon) override
    {
        SmartAI::JustSummoned(summon);

        if (summon->GetEntry() != NPC_STICKBONE_BERSERKER)
            return;

        _berserkers.insert(summon->GetGUID());
        if (!_missiles.empty())
            _missiles.erase(_missiles.begin());
    }

    void SummonedCreatureDies(Creature* summon, Unit* killer) override
    {
        SmartAI::SummonedCreatureDies(summon, killer);
        _berserkers.erase(summon->GetGUID());
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        SmartAI::SummonedCreatureDespawn(summon);
        _berserkers.erase(summon->GetGUID());
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        // Legion's rows: the thrower's credit and the Shadowflame State
        SmartAI::SpellHit(caster, spell);

        if (!caster || spell->Id != SPELL_HAND_GRENADE || _destroyed || !me->IsAlive() || !me->IsInWorld())
            return;
        _destroyed = true;

        // The credit for the players around and the end of the berserkers around (83109's conditions: players only for the
        // credit, Stickbone Berserkers only for the instakill)
        DoCast(me, SPELL_ENDLESS_FLOW_KILL_CREDIT, true);

        // The idle berserkers go with their pile; those in a fight stay until killed or until their 40 s run out after the
        // fight, and stay counted (the pile comes back as the same creature and must not raise 15 more beside them).
        // Swapped out first: each unsummon calls SummonedCreatureDespawn, which edits the set
        GuidSet berserkers;
        berserkers.swap(_berserkers);
        _missiles.clear();

        GuidSet fighting;
        for (ObjectGuid const& guid : berserkers)
            if (Creature* berserker = ObjectAccessor::GetCreature(*me, guid))
                if (berserker->IsAlive())
                {
                    if (berserker->isInCombat())
                        fighting.insert(guid);
                    else
                        berserker->DespawnOrUnsummon();
                }
        _berserkers.insert(fighting.begin(), fighting.end());

        // Gone after the Shadowflame State has shown for a moment, back its spawntimesecs later (passed explicitly: a plain
        // despawn of a living creature adds the corpse delay, Creature::setDeathState)
        _raiseTimer = AnimusRaiseInterval;
        me->DespawnOrUnsummon(AnimusDespawnDelay, Seconds(std::max<uint32>(me->GetRespawnDelay(), 1)));
    }

    void UpdateAI(uint32 diff) override
    {
        SmartAI::UpdateAI(diff);

        if (!me->IsAlive() || _destroyed)
            return;

        if (_raiseTimer > diff)
        {
            _raiseTimer -= diff;
            return;
        }
        _raiseTimer = AnimusRaiseInterval;

        PruneBerserkers(me, _berserkers, _missiles, true);
        if (_berserkers.size() + _missiles.size() < AnimusMaxBerserkers && PlayerNearby())
        {
            DoCast(me, SPELL_SUMMON_STICKBONE_BERSERKER_MISSILE, true);
            _missiles.push_back(getMSTime());
        }
    }

private:
    // A living, non-GM player who sees the pile (phase 259) and stands near it
    bool PlayerNearby() const
    {
        std::list<Player*> players;
        me->GetPlayerListInGrid(players, AnimusPlayerRange);
        for (Player* player : players)
            if (player->IsAlive() && !player->isGameMaster() && player->InSamePhase(me))
                return true;
        return false;
    }

    GuidSet _berserkers;
    std::vector<uint32> _missiles;
    uint32 _raiseTimer = AnimusRaiseInterval;
    bool _destroyed = false;
};

/*######
## Araj the Summoner (26925 Horde, 27164 Alliance)
######*/

enum ArajTheSummoner
{
    SPELL_ARAJ_FROSTBOLT                        = 9672,
    SPELL_ARAJ_FROST_NOVA                       = 75062,
    SPELL_ARAJ_SUMMON_BERSERKERS                = 83701,    // dummy on himself, "server-side script" (Wowhead)
    SPELL_ARAJ_PHYLACTERY                       = 18661,    // summons Araj's Phylactery 177241 (the shard 17114) for 300 s

    EVENT_ARAJ_FROSTBOLT                        = 1,
    EVENT_ARAJ_SUMMON_BERSERKERS
};

// Ours (as MoP): no source gives the size of a batch. Comments speak of a "batch" of skeletons one grenade kills, and a retail
// video shows a small group: three per cast. A batch lives 40 s and the next comes 50-65 s later, so the cap of six is only a
// safety net
uint32 const ArajBerserkersPerCast              = 3;
size_t const ArajMaxBerserkers                  = 6;
float const ArajFrostNovaRange                  = 8.0f;

// 1852 - Araj the Summoner
// The TDB (4.4.2 and 12.1.0) SmartAI: Frostbolt every 3.4-4.7 s standing still while the target is in range and sight
// (SMARTCAST_COMBAT_MOVE), Frost Nova within 8 yd every 15-25 s, Summon Berserkers 83701 after 18-23 s and then every 50-65 s,
// Araj's Phylactery on death. 83701 is a bare dummy, so here it fires Summon Stickbone Berserker: Missile 82875 (the zone's only
// spell that summons a berserker). "When you fight Araj he/she will summon skeletons periodically", "when his first batch of
// Berserkers were summoned, I tossed a grenade, killing them all" (Wowhead 27164). The berserkers join his fight and outlive him
// ("it's looting before he respawns, with all those skeletons beating on you", 26925); they go with him only when he evades.
// Only his own summons reach this JustSummoned (82861's summoner is whoever cast 82875), so the bone piles' berserkers are never
// counted or despawned here. The phylactery appears only when he dies ("After you kill him, wait for 5-10 seconds for the
// phylactery to spawn"; Spell::CheckCast lets a triggered cast from a dead caster through).
struct npc_wpl_araj_the_summoner : public ScriptedAI
{
    explicit npc_wpl_araj_the_summoner(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        _events.Reset();
        _missiles.clear();
        _frostNovaTimer = 0;
        _combatMove = true;
    }

    void EnterCombat(Unit* /*who*/) override
    {
        _events.ScheduleEvent(EVENT_ARAJ_FROSTBOLT, 0);
        _events.ScheduleEvent(EVENT_ARAJ_SUMMON_BERSERKERS, urand(18000, 23000));
    }

    // A new target while he stands keeps him standing until the next Frostbolt checks the range again, as in SmartAI
    void AttackStart(Unit* who) override
    {
        if (_combatMove)
            ScriptedAI::AttackStart(who);
        else
            AttackStartNoMove(who);
    }

    void SpellHit(Unit* caster, SpellInfo const* spell) override
    {
        if (caster != me || spell->Id != SPELL_ARAJ_SUMMON_BERSERKERS)
            return;

        PruneBerserkers(me, _berserkers, _missiles, false);
        size_t const standing = _berserkers.size() + _missiles.size();
        if (standing >= ArajMaxBerserkers)
            return;

        uint32 const count = std::min<uint32>(ArajBerserkersPerCast, uint32(ArajMaxBerserkers - standing));
        for (uint32 i = 0; i < count; ++i)
        {
            DoCast(me, SPELL_SUMMON_STICKBONE_BERSERKER_MISSILE, true);
            _missiles.push_back(getMSTime());
        }
    }

    void JustSummoned(Creature* summon) override
    {
        if (summon->GetEntry() != NPC_STICKBONE_BERSERKER)
            return;

        if (!_missiles.empty())
            _missiles.erase(_missiles.begin());

        // A missile still flying when he evaded or died lands after it: that berserker joins nothing
        if (me->IsInEvadeMode() || !me->isInCombat())
        {
            if (me->IsInEvadeMode())
                summon->DespawnOrUnsummon();
            return;
        }

        _berserkers.insert(summon->GetGUID());

        if (Unit* victim = me->getVictim())
            if (summon->IsAIEnabled)
                summon->AI()->AttackStart(victim);
    }

    void SummonedCreatureDies(Creature* summon, Unit* /*killer*/) override
    {
        _berserkers.erase(summon->GetGUID());
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _berserkers.erase(summon->GetGUID());
    }

    void EnterEvadeMode() override
    {
        // Swapped out first: each unsummon calls SummonedCreatureDespawn, which edits the set
        GuidSet berserkers;
        berserkers.swap(_berserkers);
        for (ObjectGuid const& guid : berserkers)
            if (Creature* berserker = ObjectAccessor::GetCreature(*me, guid))
                if (berserker->IsAlive())
                    berserker->DespawnOrUnsummon();
        _missiles.clear();

        ScriptedAI::EnterEvadeMode();
    }

    void JustDied(Unit* /*killer*/) override
    {
        _events.Reset();
        me->InterruptNonMeleeSpells(false);
        DoCast(me, SPELL_ARAJ_PHYLACTERY, true);
    }

    void UpdateAI(uint32 diff) override
    {
        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (_frostNovaTimer > diff)
            _frostNovaTimer -= diff;
        else
            _frostNovaTimer = 0;

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        if (!_frostNovaTimer && me->IsWithinDistInMap(me->getVictim(), ArajFrostNovaRange))
        {
            DoCast(me, SPELL_ARAJ_FROST_NOVA);
            _frostNovaTimer = urand(15000, 25000);
            return;
        }

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_ARAJ_FROSTBOLT:
                    UpdateCombatMove(me->getVictim());
                    DoCastVictim(SPELL_ARAJ_FROSTBOLT);
                    _events.ScheduleEvent(EVENT_ARAJ_FROSTBOLT, urand(3400, 4700));
                    break;
                case EVENT_ARAJ_SUMMON_BERSERKERS:
                    DoCast(me, SPELL_ARAJ_SUMMON_BERSERKERS);
                    _events.ScheduleEvent(EVENT_ARAJ_SUMMON_BERSERKERS, urand(50000, 65000));
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    // SMARTCAST_COMBAT_MOVE as SmartAI does it: stand while the target is in Frostbolt range and sight, otherwise chase it
    void UpdateCombatMove(Unit* victim)
    {
        SpellInfo const* frostbolt = sSpellMgr->GetSpellInfo(SPELL_ARAJ_FROSTBOLT);
        if (!victim || !frostbolt)
            return;

        bool const move = me->GetDistance(victim) > frostbolt->GetMaxRange(false) || !me->IsWithinLOSInMap(victim);
        if (move == _combatMove)
            return;

        _combatMove = move;
        if (move)
            me->GetMotionMaster()->MoveChase(victim);
        else
        {
            me->StopMoving();
            me->GetMotionMaster()->Clear();
            me->GetMotionMaster()->MoveIdle();
        }
    }

    EventMap _events;
    GuidSet _berserkers;
    std::vector<uint32> _missiles;
    uint32 _frostNovaTimer = 0;
    bool _combatMove = true;
};

/*######
## Scholomancer (26924 Horde, 27162 Alliance): Darkmaster Gandling, Koltira and Thassarian
######*/

// Sourced: 7.3.5 DB2 86797 summons the Shadow Prison 46558 (Vehicle 1204, one seat, no exit; 15 s), 86780 "Imprisons the
// target. Surrounded by a shadowy prison." (stun, 15 s); the lines are BroadcastText 45042-45056 (in that order), 45281 / 45044 /
// 46677 Gandling's; the spots where Koltira and Thassarian end up are the sniffed TDB rows 328338 / 328339 (Legion's statics
// 137902 / 137903, removed: the scene brings them). Wowhead 27162: "When you get Gandling to about 50% hp, he will lift you in
// the air, and Koltira and Thassarian will come and finish him off, after he teleports away, Koltira and Thassarian will have
// the following conversation: ..." (Koltira whispering the agreement to a Horde player); "After Gandling disappears, Thassarian
// whispered me to not tell anyone of their 'secret agreement'" (Alliance); 2011-03-15 "he does a strangle levitate as
// Thassarian and Koltira come".
// Ours (as MoP): the scene runs on Gandling (shared: every player near him sees it); the timings, the heights, where the death
// knights come from, the laughs given to Koltira, credit at the moment of the prison, the teleport visuals, and Gandling hidden
// (not despawned) until the death knights leave, so the scene keeps its director.
enum Scholomancer
{
    QUEST_SCHOLOMANCER_HORDE        = 26924,
    QUEST_SCHOLOMANCER_ALLIANCE     = 27162,

    NPC_KOLTIRA_DEATHWEAVER         = 44452,
    NPC_THASSARIAN                  = 44453,
    NPC_DARKMASTER_GANDLING         = 44323,
    NPC_GANDLING_SHADOW_PRISON      = 46558,

    SPELL_GANDLING_SHADOW_BOLT      = 79932,
    SPELL_GANDLING_SHADOW_ERUPTION  = 86845,    // periodic trigger of 86846 around himself
    SPELL_GANDLING_SHADOW_PRISON    = 86780,
    SPELL_TELEPORT_VISUAL_EVIL      = 52233,
    SPELL_DK_TELEPORT_VISUAL        = 51347,

    DISPLAY_INVISIBLE               = 11686,    // the prison's first model (its second, 1126, is not for players to see)

    // Darkmaster Gandling 44323
    SAY_GANDLING_FORFEIT            = 4,        // Your life is forfeit. (Legion's row)
    SAY_GANDLING_AGGRO              = 5,        // Prepare to die, $r!
    SAY_GANDLING_ENOUGH             = 6,        // Enough of this.  The Cult of the Damned doesn't need Andorhal...

    // Koltira Deathweaver 44452 (group 8, the accept line, is said by its SmartAI)
    SAY_KOLTIRA_BATTLE_CRY          = 1,        // For the Horde!
    SAY_KOLTIRA_HEARD_CORRECTLY     = 2,
    EMOTE_KOLTIRA_LAUGH             = 3,
    SAY_KOLTIRA_NOT_TODAY           = 4,
    SAY_KOLTIRA_GO_EASY             = 5,
    EMOTE_KOLTIRA_LAUGH_2           = 6,
    WHISPER_KOLTIRA_AGREEMENT       = 7,

    // Thassarian 44453 (group 3, the accept line, is said by its SmartAI)
    SAY_THASSARIAN_BATTLE_CRY       = 1,        // For the Alliance!
    SAY_THASSARIAN_RUMORS           = 4,
    SAY_THASSARIAN_COME_TO_THAT     = 5,
    SAY_THASSARIAN_SAME             = 6,
    SAY_THASSARIAN_BROTHERS         = 7,
    SAY_THASSARIAN_EVENTUALLY       = 8,
    SAY_THASSARIAN_LOOK_FORWARD     = 9,
    WHISPER_THASSARIAN_AGREEMENT    = 10,

    EVENT_GANDLING_SHADOW_BOLT      = 1,
    EVENT_GANDLING_SHADOW_ERUPTION,

    // The scene, in order
    SCENE_PRISON                    = 1,
    SCENE_STRIKE,
    SCENE_ENOUGH,
    SCENE_TELEPORT,
    SCENE_VANISH,
    SCENE_RUMORS,
    SCENE_HEARD_CORRECTLY,
    SCENE_LAUGH,
    SCENE_COME_TO_THAT,
    SCENE_NOT_TODAY,
    SCENE_SAME,
    SCENE_BROTHERS,
    SCENE_EVENTUALLY,
    SCENE_GO_EASY,
    SCENE_LAUGH_2,
    SCENE_LOOK_FORWARD,
    SCENE_WHISPER,
    SCENE_DK_TELEPORT,
    SCENE_END,

    POINT_DK_STRIKE                 = 1,
    POINT_DK_TALK                   = 2
};

// Where the death knights stand to talk (sniffed: TDB 4.4.2 / 12.1.0 guids 328338 and 328339, facing each other)
Position const KoltiraTalkSpot      = { 1288.65f, -1536.47f, 58.7686f, 1.18098f };
Position const ThassarianTalkSpot   = { 1291.0f,  -1530.75f, 58.7618f, 4.32258f };

uint8 const GandlingPrisonPct       = 50;       // "about 50% hp"
float const GandlingFighterRange    = 60.0f;
float const ShadowPrisonHeight      = 6.0f;     // the sniffed prison hung about 7 yd over the square
uint32 const ShadowPrisonLifetime   = 25 * IN_MILLISECONDS;
uint32 const SceneActorLifetime     = 150 * IN_MILLISECONDS;

static bool IsShadowPrisonPassenger(Unit const* unit)
{
    Unit const* base = unit ? unit->GetVehicleBase() : nullptr;
    return base && base->GetEntry() == NPC_GANDLING_SHADOW_PRISON;
}

static bool HasScholomancerOpen(Player const* player)
{
    return player->GetQuestStatus(QUEST_SCHOLOMANCER_HORDE) == QUEST_STATUS_INCOMPLETE
        || player->GetQuestStatus(QUEST_SCHOLOMANCER_ALLIANCE) == QUEST_STATUS_INCOMPLETE;
}

// 44323 - Darkmaster Gandling
// Can't be killed: at half health he imprisons everyone fighting him (credit for them and their group), Koltira and Thassarian
// come to finish him, he leaves, they talk and leave, and only then does he despawn (respawn from his spawntimesecs) for the
// next player. NPC damage stops at 51 %, so nothing but players starts the scene.
struct npc_wpl_darkmaster_gandling : public ScriptedAI
{
    explicit npc_wpl_darkmaster_gandling(Creature* creature) : ScriptedAI(creature), _summons(creature) { }

    void Reset() override
    {
        SetCombatMovement(false);
        _events.Reset();
        _scene.Reset();
        _sceneStarted = false;
        _witnesses.clear();
        _prisoners.clear();
        _summons.DespawnAll();
        _koltiraGUID.Clear();
        _thassarianGUID.Clear();
        _strikes = 0;
        me->SetVisible(true);
        me->SetReactState(REACT_AGGRESSIVE);
        me->RemoveFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_PACIFIED | UNIT_FLAG_NOT_SELECTABLE);
    }

    void EnterCombat(Unit* /*who*/) override
    {
        Talk(SAY_GANDLING_AGGRO);
        _events.ScheduleEvent(EVENT_GANDLING_SHADOW_BOLT, urand(1500, 3000));
        _events.ScheduleEvent(EVENT_GANDLING_SHADOW_ERUPTION, 12 * IN_MILLISECONDS);
    }

    void EnterEvadeMode() override
    {
        if (_sceneStarted)
            return;
        ScriptedAI::EnterEvadeMode();
    }

    void AttackStart(Unit* who) override
    {
        if (_sceneStarted)
            return;
        ScriptedAI::AttackStart(who);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (_sceneStarted || !who)
            return;

        // Back after his respawn, he leaves alone the players who already have their credit and still stand there
        if (Player* player = who->ToPlayer())
            for (uint32 questId : { uint32(QUEST_SCHOLOMANCER_HORDE), uint32(QUEST_SCHOLOMANCER_ALLIANCE) })
            {
                QuestStatus const status = player->GetQuestStatus(questId);
                if (status == QUEST_STATUS_COMPLETE || status == QUEST_STATUS_REWARDED)
                    return;
            }

        ScriptedAI::MoveInLineOfSight(who);
    }

    void JustSummoned(Creature* summon) override
    {
        _summons.Summon(summon);

        // The scene's death knights are actors: no quest marker, no gossip, nobody fights them. Cleared here, right after the
        // summon enters the map (Map::SummonCreature -> InitSummon), before anything else touches it.
        if (summon->GetEntry() == NPC_KOLTIRA_DEATHWEAVER || summon->GetEntry() == NPC_THASSARIAN)
        {
            summon->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_NONE);
            summon->SetUInt32Value(UNIT_FIELD_NPC_FLAGS + 1, 0);
            summon->SetReactState(REACT_PASSIVE);
            summon->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        }
    }

    void SummonedCreatureDespawn(Creature* summon) override
    {
        _summons.Despawn(summon);
    }

    // Only players take him to the prison; the soldiers fighting around him can't (they would start the scene for nobody)
    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        if (_sceneStarted)
        {
            damage = 0;
            return;
        }

        if (WplSparring::IsNpc(attacker))
        {
            WplSparring::CapNpcDamage(me, attacker, damage, GandlingPrisonPct + 1);
            return;
        }

        if (me->HealthBelowPctDamaged(GandlingPrisonPct, damage))
        {
            if (damage >= me->GetHealth())
                damage = uint32(me->GetHealth() - 1);

            // Not from inside the damage code: the prison stops combat and seats players
            _sceneStarted = true;
            _scene.ScheduleEvent(SCENE_PRISON, 0);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        if (_sceneStarted)
        {
            _scene.Update(diff);
            while (uint32 eventId = _scene.ExecuteEvent())
                RunScene(eventId);
            return;
        }

        if (!UpdateVictim())
            return;

        _events.Update(diff);

        if (me->HasUnitState(UNIT_STATE_CASTING))
            return;

        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_GANDLING_SHADOW_BOLT:
                    DoCastVictim(SPELL_GANDLING_SHADOW_BOLT);
                    _events.ScheduleEvent(EVENT_GANDLING_SHADOW_BOLT, urand(3100, 3500));
                    break;
                case EVENT_GANDLING_SHADOW_ERUPTION:
                    DoCast(me, SPELL_GANDLING_SHADOW_ERUPTION);
                    _events.ScheduleEvent(EVENT_GANDLING_SHADOW_ERUPTION, 14 * IN_MILLISECONDS);
                    break;
                default:
                    break;
            }

            if (me->HasUnitState(UNIT_STATE_CASTING))
                return;
        }

        DoMeleeAttackIfReady();
    }

private:
    void RunScene(uint32 eventId)
    {
        Creature* koltira = ObjectAccessor::GetCreature(*me, _koltiraGUID);
        Creature* thassarian = ObjectAccessor::GetCreature(*me, _thassarianGUID);

        switch (eventId)
        {
            case SCENE_PRISON:
                Imprison();
                _scene.ScheduleEvent(SCENE_STRIKE, 5 * IN_MILLISECONDS);
                break;
            case SCENE_STRIKE:
                for (Creature* dk : { koltira, thassarian })
                {
                    if (!dk)
                        continue;
                    dk->SetFacingToObject(me);
                    dk->HandleEmoteCommand(EMOTE_ONESHOT_ATTACK1H);
                }
                if (++_strikes < 4)
                    _scene.ScheduleEvent(SCENE_STRIKE, 2 * IN_MILLISECONDS);
                else
                    _scene.ScheduleEvent(SCENE_ENOUGH, 1 * IN_MILLISECONDS);
                break;
            case SCENE_ENOUGH:
                Talk(SAY_GANDLING_ENOUGH);
                _scene.ScheduleEvent(SCENE_TELEPORT, 3 * IN_MILLISECONDS);
                break;
            case SCENE_TELEPORT:
                me->CastSpell(me, SPELL_TELEPORT_VISUAL_EVIL, true);
                ReleasePrisoners();
                _scene.ScheduleEvent(SCENE_VANISH, 1 * IN_MILLISECONDS);
                break;
            case SCENE_VANISH:
                me->SetVisible(false);
                for (std::pair<Creature*, Position const*> dk : { std::make_pair(koltira, &KoltiraTalkSpot), std::make_pair(thassarian, &ThassarianTalkSpot) })
                {
                    if (!dk.first)
                        continue;
                    dk.first->SetWalk(true);
                    dk.first->GetMotionMaster()->MovePoint(POINT_DK_TALK, *dk.second);
                }
                _scene.ScheduleEvent(SCENE_RUMORS, 6 * IN_MILLISECONDS);
                break;
            case SCENE_RUMORS:
                FaceEachOther(koltira, thassarian);
                Say(thassarian, SAY_THASSARIAN_RUMORS);
                _scene.ScheduleEvent(SCENE_HEARD_CORRECTLY, 5 * IN_MILLISECONDS);
                break;
            case SCENE_HEARD_CORRECTLY:
                Say(koltira, SAY_KOLTIRA_HEARD_CORRECTLY);
                _scene.ScheduleEvent(SCENE_LAUGH, 5 * IN_MILLISECONDS);
                break;
            case SCENE_LAUGH:
                Say(koltira, EMOTE_KOLTIRA_LAUGH);
                if (koltira)
                    koltira->HandleEmoteCommand(EMOTE_ONESHOT_LAUGH);
                _scene.ScheduleEvent(SCENE_COME_TO_THAT, 3 * IN_MILLISECONDS);
                break;
            case SCENE_COME_TO_THAT:
                Say(thassarian, SAY_THASSARIAN_COME_TO_THAT);
                _scene.ScheduleEvent(SCENE_NOT_TODAY, 4 * IN_MILLISECONDS);
                break;
            case SCENE_NOT_TODAY:
                Say(koltira, SAY_KOLTIRA_NOT_TODAY);
                _scene.ScheduleEvent(SCENE_SAME, 7 * IN_MILLISECONDS);
                break;
            case SCENE_SAME:
                Say(thassarian, SAY_THASSARIAN_SAME);
                _scene.ScheduleEvent(SCENE_BROTHERS, 4 * IN_MILLISECONDS);
                break;
            case SCENE_BROTHERS:
                Say(thassarian, SAY_THASSARIAN_BROTHERS);
                _scene.ScheduleEvent(SCENE_EVENTUALLY, 7 * IN_MILLISECONDS);
                break;
            case SCENE_EVENTUALLY:
                Say(thassarian, SAY_THASSARIAN_EVENTUALLY);
                _scene.ScheduleEvent(SCENE_GO_EASY, 7 * IN_MILLISECONDS);
                break;
            case SCENE_GO_EASY:
                Say(koltira, SAY_KOLTIRA_GO_EASY);
                _scene.ScheduleEvent(SCENE_LAUGH_2, 4 * IN_MILLISECONDS);
                break;
            case SCENE_LAUGH_2:
                Say(koltira, EMOTE_KOLTIRA_LAUGH_2);
                if (koltira)
                    koltira->HandleEmoteCommand(EMOTE_ONESHOT_LAUGH);
                _scene.ScheduleEvent(SCENE_LOOK_FORWARD, 3 * IN_MILLISECONDS);
                break;
            case SCENE_LOOK_FORWARD:
                Say(thassarian, SAY_THASSARIAN_LOOK_FORWARD);
                _scene.ScheduleEvent(SCENE_WHISPER, 4 * IN_MILLISECONDS);
                break;
            case SCENE_WHISPER:
                // Each side's commander swears his own players to silence
                for (ObjectGuid const& guid : _witnesses)
                {
                    Player* player = ObjectAccessor::GetPlayer(*me, guid);
                    if (!player || !player->IsWithinDistInMap(me, 100.0f))
                        continue;

                    if (player->GetTeam() == HORDE)
                    {
                        if (koltira)
                            koltira->AI()->Talk(WHISPER_KOLTIRA_AGREEMENT, player->GetGUID());
                    }
                    else if (thassarian)
                        thassarian->AI()->Talk(WHISPER_THASSARIAN_AGREEMENT, player->GetGUID());
                }
                _scene.ScheduleEvent(SCENE_DK_TELEPORT, 4 * IN_MILLISECONDS);
                break;
            case SCENE_DK_TELEPORT:
                for (Creature* dk : { koltira, thassarian })
                {
                    if (!dk)
                        continue;
                    dk->CastSpell(dk, SPELL_DK_TELEPORT_VISUAL, true);
                    dk->DespawnOrUnsummon(1 * IN_MILLISECONDS);
                }
                _scene.ScheduleEvent(SCENE_END, 2 * IN_MILLISECONDS);
                break;
            case SCENE_END:
                _summons.DespawnAll();
                // Back after his spawntimesecs (a plain despawn of a living creature adds the corpse delay); Reset() on the
                // respawn makes him whole, visible and attackable again
                me->DespawnOrUnsummon(0, Seconds(std::max<uint32>(me->GetRespawnDelay(), 1)));
                break;
            default:
                break;
        }
    }

    // Everyone fighting him (pets count for their owner) goes into a Shadow Prison; they and their group get the credit
    void Imprison()
    {
        me->InterruptNonMeleeSpells(true);
        _events.Reset();

        GuidSet fighters;
        for (HostileReference* ref : me->getThreatManager().getThreatList())
            if (Unit* target = ref->getTarget())
                if (Player* player = target->GetCharmerOrOwnerPlayerOrPlayerItself())
                    if (player->IsAlive() && player->IsInWorld() && player->IsWithinDistInMap(me, GandlingFighterRange))
                        fighters.insert(player->GetGUID());

        // Leave the fight before the flags (CombatStop also stops the players' swings at him)
        me->CombatStop(true);
        me->DeleteThreatList();
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_NPC | UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_PACIFIED | UNIT_FLAG_NOT_SELECTABLE);

        Talk(SAY_GANDLING_FORFEIT);

        for (ObjectGuid const& guid : fighters)
        {
            Player* player = ObjectAccessor::GetPlayer(*me, guid);
            if (!player)
                continue;

            // Witnesses: whoever this credit reaches (the fighter and the group members in reward range) with the quest open
            if (Group* group = player->GetGroup())
            {
                group->ForEachMemberInMap(me->GetMap(), [this](Player* member)
                {
                    if (member->IsInWorld() && member->IsAtGroupRewardDistance(me) && HasScholomancerOpen(member))
                        _witnesses.insert(member->GetGUID());
                });
            }
            else if (HasScholomancerOpen(player))
                _witnesses.insert(player->GetGUID());

            player->RewardPlayerAndGroupAtEvent(NPC_DARKMASTER_GANDLING, me);

            if (player->IsOnVehicle() || player->isInFlight())
                continue;

            player->RemoveAurasByType(SPELL_AURA_MOUNTED);
            Position pos = player->GetPosition();
            pos.m_positionZ += ShadowPrisonHeight;
            if (TempSummon* prison = me->SummonCreature(NPC_GANDLING_SHADOW_PRISON, pos, TEMPSUMMON_TIMED_DESPAWN, ShadowPrisonLifetime))
            {
                player->EnterVehicle(prison, 0, true);     // the prison puts the Shadow Prison stun on the player once seated
                _prisoners.insert(player->GetGUID());
            }
        }

        _koltiraGUID = SummonDeathKnight(NPC_KOLTIRA_DEATHWEAVER, KoltiraTalkSpot, SAY_KOLTIRA_BATTLE_CRY);
        _thassarianGUID = SummonDeathKnight(NPC_THASSARIAN, ThassarianTalkSpot, SAY_THASSARIAN_BATTLE_CRY);
    }

    // They come running from beyond their talking spots, shout, and close in on him
    ObjectGuid SummonDeathKnight(uint32 entry, Position const& talkSpot, uint8 battleCry)
    {
        float const angle = me->GetAngle(&talkSpot);
        float x = talkSpot.GetPositionX() + 15.0f * std::cos(angle);
        float y = talkSpot.GetPositionY() + 15.0f * std::sin(angle);
        float z = talkSpot.GetPositionZ();
        me->UpdateGroundPositionZ(x, y, z);

        TempSummon* dk = me->SummonCreature(entry, x, y, z, Position::NormalizeOrientation(angle + float(M_PI)), TEMPSUMMON_TIMED_DESPAWN, SceneActorLifetime);
        if (!dk)
            return ObjectGuid::Empty;

        if (dk->IsAIEnabled)
            dk->AI()->Talk(battleCry);
        dk->SetWalk(false);
        Position strike;
        me->GetNearPoint2D(strike.m_positionX, strike.m_positionY, 2.5f, angle);
        strike.m_positionZ = me->GetPositionZ();
        dk->GetMotionMaster()->MovePoint(POINT_DK_STRIKE, strike);
        return dk->GetGUID();
    }

    // Let them out while the prisons are still in the world (set down under them), then remove what is left
    void ReleasePrisoners()
    {
        for (ObjectGuid const& guid : _prisoners)
            if (Player* player = ObjectAccessor::GetPlayer(*me, guid))
                if (IsShadowPrisonPassenger(player))
                    player->ExitVehicle();
        _prisoners.clear();

        GuidList prisons = _summons;
        for (ObjectGuid const& guid : prisons)
            if (Creature* prison = ObjectAccessor::GetCreature(*me, guid))
                if (prison->GetEntry() == NPC_GANDLING_SHADOW_PRISON)
                    prison->DespawnOrUnsummon();
    }

    static void Say(Creature* speaker, uint8 group)
    {
        if (speaker && speaker->IsAIEnabled)
            speaker->AI()->Talk(group);
    }

    static void FaceEachOther(Creature* a, Creature* b)
    {
        if (!a || !b)
            return;
        a->SetFacingToObject(b);
        b->SetFacingToObject(a);
    }

    EventMap _events;
    EventMap _scene;
    SummonList _summons;
    GuidSet _witnesses;
    GuidSet _prisoners;
    ObjectGuid _koltiraGUID;
    ObjectGuid _thassarianGUID;
    uint8 _strikes = 0;
    bool _sceneStarted = false;
};

// 46558 - Shadow Prison (Gandling's): holds one player in the air until Gandling lets go. While held the player is stunned
// (86780) and takes no damage (the Scourge around the square keeps fighting; Legion has no UnitScript, so the prison gives its
// passenger a damage immunity keyed on 86780, runtime only: never saved, gone at logout).
struct npc_wpl_gandling_shadow_prison : public ScriptedAI
{
    explicit npc_wpl_gandling_shadow_prison(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        me->SetDisplayId(DISPLAY_INVISIBLE);
        me->setFaction(35);         // the template's 14 is hostile to players: nobody may attack the prison
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->SetDisableGravity(true);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void PassengerBoarded(Unit* passenger, int8 /*seatId*/, bool apply) override
    {
        if (apply)
        {
            _boarded = true;
            passenger->ApplySpellImmune(SPELL_GANDLING_SHADOW_PRISON, IMMUNITY_DAMAGE, SPELL_SCHOOL_MASK_ALL, true);
            passenger->AddAura(SPELL_GANDLING_SHADOW_PRISON, passenger);
            return;
        }

        // Released, logged out or teleported: the prison goes (delayed: not from inside the vehicle code)
        passenger->ApplySpellImmune(SPELL_GANDLING_SHADOW_PRISON, IMMUNITY_DAMAGE, SPELL_SCHOOL_MASK_ALL, false);
        passenger->RemoveAurasDueToSpell(SPELL_GANDLING_SHADOW_PRISON);
        me->DespawnOrUnsummon(100);
    }

    // Set the player down on the ground under the prison
    void CalcExitVehiclePos(Position& pos) override
    {
        float x = me->GetPositionX(), y = me->GetPositionY(), z = me->GetPositionZ();
        me->UpdateGroundPositionZ(x, y, z);
        pos.Relocate(x, y, z, me->GetOrientation());
    }

    void UpdateAI(uint32 diff) override
    {
        if (_boarded)
            return;

        // Nobody got in
        if (_emptyTimer > diff)
        {
            _emptyTimer -= diff;
            return;
        }
        _boarded = true;
        me->DespawnOrUnsummon();
    }

private:
    uint32 _emptyTimer = 3 * IN_MILLISECONDS;
    bool _boarded = false;
};

// 86780 - Shadow Prison (Gandling's): only while held in a Shadow Prison 46558 (the aura is saved at logout, the prison is not)
class spell_wpl_gandling_shadow_prison : public AuraScript
{
    PrepareAuraScript(spell_wpl_gandling_shadow_prison);

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (Unit* owner = GetUnitOwner())
            if (owner->IsPlayer() && !IsShadowPrisonPassenger(owner))
                Remove();
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_wpl_gandling_shadow_prison::AfterApply, EFFECT_0, SPELL_AURA_MOD_STUN, AURA_EFFECT_HANDLE_REAL);
    }
};

void AddSC_wpl_andorhal_first()
{
    RegisterCreatureAI(npc_wpl_andorhal_sparring);
    RegisterCreatureAI(npc_wpl_opengut_behemoth);
    RegisterSpellScript(spell_wpl_opengut_cleave);
    RegisterCreatureAI(npc_wpl_scourge_bone_animus);
    RegisterCreatureAI(npc_wpl_araj_the_summoner);
    RegisterCreatureAI(npc_wpl_darkmaster_gandling);
    RegisterCreatureAI(npc_wpl_gandling_shadow_prison);
    RegisterAuraScript(spell_wpl_gandling_shadow_prison);
}
