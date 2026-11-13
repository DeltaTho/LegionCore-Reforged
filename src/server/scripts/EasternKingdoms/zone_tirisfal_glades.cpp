#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "Vehicle.h"

enum TirisfalRecruitment
{
    NPC_DARNELL                     = 49337,
    NPC_SCARLET_CORPSE              = 49340,

    QUEST_BEYOND_THE_GRAVES         = 25089,
    QUEST_RECRUITMENT               = 26800,

    SPELL_SUMMON_DARNELL            = 91938,
    SPELL_RIDE_VEHICLE_HARDCODED    = 46598,

    SAY_DARNELL_HELLO_AGAIN         = 0,
    SAY_DARNELL_KNOW_THE_WAY        = 1,
    SAY_DARNELL_STILL_HERE          = 2,
    SAY_DARNELL_HERE_HE_IS          = 3,
    SAY_DARNELL_GET_MOVING          = 4,
    SAY_DARNELL_CORPSES_AHEAD       = 5,

    ACTION_DARNELL_UNLOAD           = ACTION_1,     // Deathguard Saltain: the corpses come off his back
    ACTION_DARNELL_LEAVE            = ACTION_2,     // Summon Darnell is gone: he leaves
    ACTION_CORPSE_RELEASE           = ACTION_3,     // the corpse was not picked up: it can be clicked again

    DATA_DARNELL_LEAVING            = 1,
    DATA_DARNELL_FETCHING           = 2,
    DATA_DARNELL_CORPSE             = 3,
    DATA_DARNELL_QUEST              = 4,     // the quest he was summoned for

    POINT_DARNELL_CORPSE            = 49340,
    POINT_DARNELL_GUIDE_FIRST       = 1,        // 1..7: the nodes of DarnellGuidePath

    EVENT_DARNELL_CORPSES_AHEAD     = 1,
    EVENT_DARNELL_FOLLOW            = 2,
    EVENT_DARNELL_FETCH_TIMEOUT     = 3,
    EVENT_DARNELL_GUIDE_START       = 4,
    EVENT_DARNELL_GUIDE_RESUME      = 5,
};

// Beyond the Graves: from Caretaker Caice down to Deathguard Saltain (TDB 4.4.2 / 12.1.0 waypoint path 394697)
static Position const DarnellGuidePath[] =
{
    { 1692.47f, 1653.24f, 130.32f  },
    { 1697.4f,  1653.9f,  128.853f },
    { 1721.26f, 1635.62f, 121.33f  },
    { 1765.12f, 1602.03f, 109.536f },
    { 1798.01f, 1591.83f, 101.371f },
    { 1847.36f, 1587.73f, 93.1582f },
    { 1860.15f, 1601.41f, 94.6695f },
};
static uint32 const DarnellGuidePathSize = sizeof(DarnellGuidePath) / sizeof(DarnellGuidePath[0]);

// The player's Darnell, if he is there and not on his way out
static Creature* GetActiveDarnell(Unit* owner)
{
    for (ObjectGuid const& guid : *owner->GetSummonList(NPC_DARNELL))
        if (Creature* darnell = ObjectAccessor::GetCreature(*owner, guid))
            if (darnell->IsAlive() && darnell->IsAIEnabled && !darnell->AI()->GetData(DATA_DARNELL_LEAVING))
                return darnell;
    return nullptr;
}

// Ours, not sourced: another Darnell of this owner, summoned for the same quest, still in the world (one on his way out). On
// resurrection spell_area can cast, remove and cast Summon Darnell again in one moment: the second one then does not repeat the
// greeting. A Darnell summoned for Recruitment while the Beyond the Graves one is leaving (the hand-in auto-accepts Recruitment in
// the same handler) still greets, and so does one after a relog (the new Player has no summons). A Darnell replacing one that was
// killed (JustDied) is summoned for the same quest and stays silent.
static bool HasOtherDarnellForQuest(Unit* owner, Creature* darnell, uint32 questId)
{
    for (ObjectGuid const& guid : *owner->GetSummonList(NPC_DARNELL))
        if (guid != darnell->GetGUID())
            if (Creature* other = ObjectAccessor::GetCreature(*owner, guid))
                if (other->IsAIEnabled && other->AI()->GetData(DATA_DARNELL_QUEST) == questId)
                    return true;
    return false;
}

static bool HasQuestInLog(Player* player, uint32 questId)
{
    QuestStatus status = player->GetQuestStatus(questId);
    return status == QUEST_STATUS_INCOMPLETE || status == QUEST_STATUS_COMPLETE;
}

// 49337 - Darnell. Summoned by Summon Darnell (91938) for Beyond the Graves and Recruitment, personal to the player.
// Recruitment: the player points at a Scarlet Corpse, Darnell walks to it and puts it on his back (6 seats).
struct npc_darnel_q26800 : public ScriptedAI
{
    npc_darnel_q26800(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    EventMap events;
    ObjectGuid ownerGuid;
    ObjectGuid corpseGuid;
    bool leaving = false;
    uint32 summonQuest = 0;
    uint32 guideNode = 0;       // Beyond the Graves: the node he is running to (POINT_DARNELL_GUIDE_FIRST..), 0 when not guiding

    Player* GetOwnerPlayer() const
    {
        return ObjectAccessor::GetPlayer(*me, ownerGuid);
    }

    void FollowOwner()
    {
        if (Player* owner = GetOwnerPlayer())
        {
            me->GetMotionMaster()->Clear(false);
            me->GetMotionMaster()->MoveFollow(owner, me->GetFollowDistance(), me->GetFollowAngle());
        }
    }

    // Lets go of a corpse he was sent to and did not pick up
    void ReleaseCorpse()
    {
        if (corpseGuid.IsEmpty())
            return;

        if (Creature* corpse = ObjectAccessor::GetCreature(*me, corpseGuid))
            if (corpse->IsAIEnabled)
                corpse->AI()->DoAction(ACTION_CORPSE_RELEASE);

        corpseGuid.Clear();
        events.CancelEvent(EVENT_DARNELL_FETCH_TIMEOUT);
    }

    void Reset() override
    {
        // evade: he goes back to following his owner (CreatureAI::EnterEvadeMode), so a fetch is over; a guide run he was on
        // goes on from the node he was running to (ours: a mob attacking him mid-run would otherwise end it)
        ReleaseCorpse();
        if (guideNode)
            events.ScheduleEvent(EVENT_DARNELL_GUIDE_RESUME, 2000);
    }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
            return;

        ownerGuid = player->GetGUID();
        summonQuest = HasQuestInLog(player, QUEST_RECRUITMENT) ? QUEST_RECRUITMENT : QUEST_BEYOND_THE_GRAVES;
        bool greet = !HasOtherDarnellForQuest(player, me, summonQuest);

        // TDB 4.4.2 / 12.1.0 action lists 4933700 (Beyond the Graves) and 4933701 (Recruitment)
        if (HasQuestInLog(player, QUEST_RECRUITMENT))
        {
            if (greet)
            {
                Talk(SAY_DARNELL_GET_MOVING, ownerGuid);
                events.ScheduleEvent(EVENT_DARNELL_CORPSES_AHEAD, 6000);
            }
        }
        else
        {
            if (greet)
                Talk(SAY_DARNELL_HELLO_AGAIN, ownerGuid);

            // he leads the way only from Caice's terrace; summoned anywhere else (a relog on the way) he just follows
            if (HasQuestInLog(player, QUEST_BEYOND_THE_GRAVES) && me->GetDistance(DarnellGuidePath[0]) < 30.0f)
                events.ScheduleEvent(EVENT_DARNELL_GUIDE_START, 4000);
        }
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id != DATA_DARNELL_CORPSE || leaving || !corpseGuid.IsEmpty())
            return;

        Creature* corpse = ObjectAccessor::GetCreature(*me, guid);
        if (!corpse)
            return;

        corpseGuid = guid;
        events.CancelEvent(EVENT_DARNELL_FOLLOW);
        events.ScheduleEvent(EVENT_DARNELL_FETCH_TIMEOUT, 20000);    // ours, not sourced: he gives up after 20 s
        me->GetMotionMaster()->Clear(false);
        me->GetMotionMaster()->MovePoint(POINT_DARNELL_CORPSE, corpse->GetPositionX(), corpse->GetPositionY(), corpse->GetPositionZ());
    }

    uint32 GetData(uint32 id) const override
    {
        switch (id)
        {
            case DATA_DARNELL_LEAVING:
                return leaving ? 1 : 0;
            case DATA_DARNELL_QUEST:
                return summonQuest;
            case DATA_DARNELL_FETCHING:
                return corpseGuid.IsEmpty() ? 0 : 1;
            default:
                return 0;
        }
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type != POINT_MOTION_TYPE)
            return;

        if (id == POINT_DARNELL_CORPSE)
        {
            PickUpCorpse();
            events.ScheduleEvent(EVENT_DARNELL_FOLLOW, 1000);
            return;
        }

        if (id < POINT_DARNELL_GUIDE_FIRST || id >= POINT_DARNELL_GUIDE_FIRST + DarnellGuidePathSize)
            return;

        // TDB: line 2 at node 5, line 3 at node 7 (the last one, beside Saltain)
        uint32 node = id - POINT_DARNELL_GUIDE_FIRST + 1;
        if (node == 5)
            Talk(SAY_DARNELL_STILL_HERE, ownerGuid);

        if (node == DarnellGuidePathSize)
        {
            guideNode = 0;
            Talk(SAY_DARNELL_HERE_HE_IS, ownerGuid);
            events.ScheduleEvent(EVENT_DARNELL_FOLLOW, 4000);
            return;
        }

        guideNode = id + 1;
        me->GetMotionMaster()->MovePoint(id + 1, DarnellGuidePath[node]);
    }

    // The corpse goes on his back as a copy only his owner sees, the corpse on the ground goes away (and comes back on
    // its respawn timer for the next player), and the owner gets the credit, once per corpse.
    void PickUpCorpse()
    {
        Creature* corpse = ObjectAccessor::GetCreature(*me, corpseGuid);
        corpseGuid.Clear();
        events.CancelEvent(EVENT_DARNELL_FETCH_TIMEOUT);

        if (!corpse)
            return;

        Player* owner = GetOwnerPlayer();
        Vehicle* vehicle = me->GetVehicleKit();
        if (!owner || !vehicle || !corpse->IsAlive() || me->GetDistance(corpse) > 5.0f
            || owner->GetQuestStatus(QUEST_RECRUITMENT) != QUEST_STATUS_INCOMPLETE || !vehicle->GetAvailableSeatCount())
        {
            if (corpse->IsAIEnabled)
                corpse->AI()->DoAction(ACTION_CORPSE_RELEASE);
            return;
        }

        if (TempSummon* carried = me->SummonCreature(NPC_SCARLET_CORPSE, corpse->GetPosition(), TEMPSUMMON_MANUAL_DESPAWN, 0, 0, ownerGuid))
        {
            carried->CastSpell(me, SPELL_RIDE_VEHICLE_HARDCODED, true);
            owner->KilledMonsterCredit(NPC_SCARLET_CORPSE);
            corpse->DespawnOrUnsummon();
        }
        else if (corpse->IsAIEnabled)
            corpse->AI()->DoAction(ACTION_CORPSE_RELEASE);
    }

    void DoAction(int32 const action) override
    {
        switch (action)
        {
            case ACTION_DARNELL_UNLOAD:
                if (Vehicle* vehicle = me->GetVehicleKit())
                    vehicle->RemoveAllPassengers();
                break;
            case ACTION_DARNELL_LEAVE:
                if (leaving)
                    break;
                leaving = true;
                ReleaseCorpse();
                me->DespawnOrUnsummon(100);
                break;
            default:
                break;
        }
    }

    void PassengerBoarded(Unit* who, int8 /*seatId*/, bool apply) override
    {
        // a corpse that comes off his back (turn-in, or Darnell going away) goes
        if (!apply && who->ToCreature())
            who->ToCreature()->DespawnOrUnsummon(2000);
    }

    // Not sourced: if he is killed, the player gets a new Darnell at once instead of losing him until the next login.
    void JustDied(Unit* /*killer*/) override
    {
        ReleaseCorpse();
        leaving = true;

        if (Player* owner = GetOwnerPlayer())
        {
            owner->RemoveAurasDueToSpell(SPELL_SUMMON_DARNELL);
            owner->CastSpell(owner, SPELL_SUMMON_DARNELL, true);
        }
    }

    void UpdateAI(uint32 diff) override
    {
        events.Update(diff);

        while (uint32 eventId = events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_DARNELL_CORPSES_AHEAD:
                    Talk(SAY_DARNELL_CORPSES_AHEAD, ownerGuid);
                    break;
                case EVENT_DARNELL_FOLLOW:
                    FollowOwner();
                    break;
                case EVENT_DARNELL_FETCH_TIMEOUT:
                    ReleaseCorpse();
                    FollowOwner();
                    break;
                case EVENT_DARNELL_GUIDE_START:
                    Talk(SAY_DARNELL_KNOW_THE_WAY, ownerGuid);
                    me->SetWalk(false);
                    me->GetMotionMaster()->Clear(false);
                    guideNode = POINT_DARNELL_GUIDE_FIRST;
                    me->GetMotionMaster()->MovePoint(POINT_DARNELL_GUIDE_FIRST, DarnellGuidePath[0]);
                    break;
                case EVENT_DARNELL_GUIDE_RESUME:
                    if (!guideNode)
                        break;
                    if (me->isInCombat())
                    {
                        events.ScheduleEvent(EVENT_DARNELL_GUIDE_RESUME, 2000);
                        break;
                    }
                    me->SetWalk(false);
                    me->GetMotionMaster()->Clear(false);
                    me->GetMotionMaster()->MovePoint(guideNode, DarnellGuidePath[guideNode - POINT_DARNELL_GUIDE_FIRST]);
                    break;
                default:
                    break;
            }
        }
    }
};

// 49340 - Scarlet Corpse. Clicking it casts Select Scarlet Corpse (91942, npc_spellclick_spells, only while Recruitment is
// in the log): the player points at it and sends Darnell there. A summoned Scarlet Corpse is one Darnell carries.
struct npc_scarlet_corpse_q26800 : public ScriptedAI
{
    npc_scarlet_corpse_q26800(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    bool used = false;
    uint32 releaseTimer = 0;
    uint32 carriedCheckTimer = 0;

    void Reset() override
    {
        if (me->isSummon())
            return;

        used = false;
        releaseTimer = 0;
    }

    void IsSummonedBy(Unit* /*summoner*/) override
    {
        used = true;
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->RemoveAura(92230);
        carriedCheckTimer = 3000;
    }

    void OnSpellClick(Unit* who) override
    {
        if (used || me->isSummon())
            return;

        Player* player = who->ToPlayer();
        if (!player || player->GetQuestStatus(QUEST_RECRUITMENT) != QUEST_STATUS_INCOMPLETE)
            return;

        Creature* darnell = GetActiveDarnell(player);
        if (!darnell || darnell->AI()->GetData(DATA_DARNELL_FETCHING))
            return;

        // Reserved for this Darnell until he picks it up or gives up (ours, not sourced): for 30 s at most the corpse cannot be
        // clicked by any player, since the spellclick flag is the spawn's, shared by everyone.
        used = true;
        releaseTimer = 30000;
        me->RemoveFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);

        player->HandleEmoteCommand(EMOTE_ONESHOT_POINT);
        darnell->AI()->SetGUID(me->GetGUID(), DATA_DARNELL_CORPSE);
    }

    void DoAction(int32 const action) override
    {
        if (action != ACTION_CORPSE_RELEASE || me->isSummon() || !used)
            return;

        used = false;
        releaseTimer = 0;
        me->SetFlag(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
    }

    void UpdateAI(uint32 diff) override
    {
        if (releaseTimer)
        {
            if (releaseTimer <= diff)
                DoAction(ACTION_CORPSE_RELEASE);
            else
                releaseTimer -= diff;
        }

        // a carried corpse that is no longer on Darnell's back goes
        if (carriedCheckTimer)
        {
            if (carriedCheckTimer <= diff)
            {
                carriedCheckTimer = 2000;
                if (!me->GetVehicle())
                {
                    carriedCheckTimer = 0;
                    me->DespawnOrUnsummon();
                }
            }
            else
                carriedCheckTimer -= diff;
        }
    }
};

// 1740
struct npc_deathguard_saltain : public ScriptedAI
{
    npc_deathguard_saltain(Creature* creature) : ScriptedAI(creature)
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void OnQuestReward(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_RECRUITMENT)
        {
            auto cList = player->GetSummonList(NPC_DARNELL);
            for (GuidList::const_iterator iter = cList->begin(); iter != cList->end(); ++iter)
            {
                if (auto darnel = ObjectAccessor::GetCreature(*player, (*iter)))
                {
                    if (darnel->IsAIEnabled)
                        darnel->AI()->DoAction(ACTION_DARNELL_UNLOAD);
                }
            }
        }
    }

};

// 91938 - Summon Darnell. spell_area casts it on accepting Beyond the Graves or Recruitment, on login and on entering
// Deathknell or Tirisfal while one of them is in the log; the quest's SourceSpellID and Caretaker Caice's SmartAI (2307/0/0, on accepting
// Beyond the Graves) cast it too (Deathguard Saltain's SmartAI row 1740/0/0, on accepting Recruitment, never runs: his C++ AI
// npc_deathguard_saltain replaces SmartAI).
// Legion does not unsummon an earlier summon of the same slot (TempSummon::InitStats), so only one Darnell is made.
class spell_summon_darnel_q26800 : public SpellScript
{
    PrepareSpellScript(spell_summon_darnel_q26800);

    void HandleSummon(SpellEffIndex effIndex)
    {
        if (Unit* caster = GetCaster())
            if (GetActiveDarnell(caster))
                PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_summon_darnel_q26800::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
    }
};

// Darnell goes when the aura goes: the quest is handed in or abandoned, the player is a ghost, or leaves Tirisfal
class spell_summon_darnel_q26800_aura : public AuraScript
{
    PrepareAuraScript(spell_summon_darnel_q26800_aura);

    void OnRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        if (auto caster = GetCaster())
        {
            auto cList = caster->GetSummonList(NPC_DARNELL);
            for (GuidList::const_iterator iter = cList->begin(); iter != cList->end(); ++iter)
            {
                if (auto darnel = ObjectAccessor::GetCreature(*caster, (*iter)))
                {
                    if (darnel->IsAIEnabled)
                        darnel->AI()->DoAction(ACTION_DARNELL_LEAVE);
                    else
                        darnel->DespawnOrUnsummon(100);
                }
            }
        }
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(spell_summon_darnel_q26800_aura::OnRemove, EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

enum TirisfalDaughtersEmbrace
{
    NPC_LILIAN_VOSS_GUARDIAN        = 66185,
};

// 73306 - Summon Lilian Voss (Guardian). Lieutenant Sanders casts it on accepting A Daughter's Embrace, and spell_area casts it on
// accepting, on login and on entering Tirisfal while the quest is incomplete (her action list is the quest's only credit, and she is
// not saved). Legion does not unsummon an earlier summon of the same slot, so: a live Lilian near the player stays and no second one
// comes; one who died or was left behind is sent away and replaced.
class spell_summon_lilian_voss_guardian : public SpellScript
{
    PrepareSpellScript(spell_summon_lilian_voss_guardian);

    void HandleSummon(SpellEffIndex effIndex)
    {
        Unit* caster = GetCaster();
        if (!caster)
            return;

        // Ours: no Lilian for a dead owner. Her death row (66185/0/4) recasts this triggered, and a triggered cast passes a dead
        // caster: if she dies in the update right after her owner, she would come back at the corpse and follow the ghost. The
        // aura is taken off again (RemoveDeadOwnerAura), so the cast after the resurrection (UpdateZone) is not skipped: the
        // Ghost aura's own removal casts this while the player is not yet alive (Player::ResurrectPlayer).
        if (!caster->IsAlive())
        {
            PreventHitDefaultEffect(effIndex);
            return;
        }

        bool keep = false;
        std::list<Creature*> stale;
        for (ObjectGuid const& guid : *caster->GetSummonList(NPC_LILIAN_VOSS_GUARDIAN))
        {
            if (Creature* lilian = ObjectAccessor::GetCreature(*caster, guid))
            {
                if (!keep && lilian->IsAlive() && lilian->IsWithinDistInMap(caster, 50.0f))
                    keep = true;
                else
                    stale.push_back(lilian);
            }
        }

        if (keep)
        {
            PreventHitDefaultEffect(effIndex);
            return;
        }

        for (Creature* lilian : stale)
            lilian->DespawnOrUnsummon();
    }

    void RemoveDeadOwnerAura()
    {
        if (Unit* caster = GetCaster())
            if (!caster->IsAlive())
                caster->RemoveAurasDueToSpell(GetSpellInfo()->Id);
    }

    void Register() override
    {
        OnEffectHit += SpellEffectFn(spell_summon_lilian_voss_guardian::HandleSummon, EFFECT_0, SPELL_EFFECT_SUMMON);
        AfterHit += SpellHitFn(spell_summon_lilian_voss_guardian::RemoveDeadOwnerAura);
    }
};

void AddSC_tirisfal_glades()
{
    RegisterCreatureAI(npc_darnel_q26800);
    RegisterCreatureAI(npc_scarlet_corpse_q26800);
    RegisterCreatureAI(npc_deathguard_saltain);
    RegisterSpellAndAuraScriptPair(spell_summon_darnel_q26800, spell_summon_darnel_q26800_aura);
    RegisterSpellScript(spell_summon_lilian_voss_guardian);
}
