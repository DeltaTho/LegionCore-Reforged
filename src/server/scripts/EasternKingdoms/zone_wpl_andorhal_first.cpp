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

void AddSC_wpl_andorhal_first()
{
    RegisterCreatureAI(npc_wpl_andorhal_sparring);
    RegisterCreatureAI(npc_wpl_opengut_behemoth);
    RegisterSpellScript(spell_wpl_opengut_cleave);
    RegisterCreatureAI(npc_wpl_scourge_bone_animus);
    RegisterCreatureAI(npc_wpl_araj_the_summoner);
}
