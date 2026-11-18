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

// The Hinterlands: Shadra the Venom Queen (26419 Horde / 26532 Alliance) - Shadra rises from the lake when the quest is accepted.
//
// Sourced: the quest texts (26419: "the lake below roils! Shadra is emerging!"; 26532: "She's comin' out of the water right now!
// Gryphon Master Talonaxe is comin' right now with the boys"), Wowhead comments (accepting the quest brings her out of the bottom of
// the lake and the helpers in; "four elite undead which were not attackable by players"; "goes down very easily with the aide of the
// Wildhammer dwarves"; the lookout's option "I'm ready to face Shadra!", broadcast text 50642, brings her out again), the helpers'
// entries (Darkcleric Marnal 43018 and the Deathstalker Bodychoppers 43016; Gryphon Master Talonaxe 43215 and the Wildhammer
// Spirithunters 43213, whose 7.3.5 scaling rows Legion has from a sniff) and Shadra Taunt Aura 82121 (pulses Taunt Pulse 82122,
// limited to Shadra by conditions).
// Ours (MoP 8b46a134): the emergence path (MoP's waypoints of its old static Shadra, a straight walk from the lake bed to the shore),
// one Shadra at a time (a player who accepts while she is out joins that fight), the kill for everyone nearby who holds either quest
// when she dies (the helpers can kill her before a player tapped her), four helpers and a leader on both sides, the spots, the taunt
// aura on the leader from the charge on, Chop/Burn Shadra on the body, and every timing.
// Ours, Legion-only: she and her helpers go once no player holding her side's quest, alive or dead, has been within 150 yd of her
// for 10 s (abandon, failure, logout, release at a distant graveyard); a holder dead within 80 yd gets the kill too; a party-shared accept brings her out too (PlayerScript::OnQuestAccept: Legion has no quest
// ScriptName, and a shared accept reaches no creature hook); one side at a time: the other faction's accept or option does not join
// a fight run by NPCs hostile to it, it brings its own Shadra once that one is gone; the leash (Creature::canCreatureAttack measures
// from the home position, 60 yd, for summons without an owner): her home moves to where she is engaged or reaches the shore, her
// helpers' to hers when they charge, so the fight is not cut short by an evade back into the lake.

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "SmartAI.h"
#include "Player.h"
#include "GossipDef.h"
#include "TemporarySummon.h"
#include "ObjectAccessor.h"
#include "DB2Stores.h"
#include "WorldSession.h"

namespace
{
    enum ShadraEvent
    {
        QUEST_SHADRA_HORDE                  = 26419,
        QUEST_SHADRA_ALLIANCE               = 26532,

        NPC_SHADRA                          = 43007,
        NPC_DEATHSTALKER_LOOKOUT            = 43299,
        NPC_WILDHAMMER_LOOKOUT              = 43298,
        NPC_DARKCLERIC_MARNAL_EVENT         = 43018,
        NPC_DEATHSTALKER_BODYCHOPPER        = 43016,
        NPC_GRYPHON_MASTER_TALONAXE_EVENT   = 43215,
        NPC_WILDHAMMER_SPIRITHUNTER         = 43213,

        SPELL_SHADRA_TAUNT_AURA             = 82121,    // periodic Taunt Pulse 82122, on Shadra only (conditions)
        SPELL_BURN_SHADRA                   = 80753,
        SPELL_CHOP_SHADRA                   = 80755,

        BROADCAST_READY_TO_FACE_SHADRA      = 50642,    // "I'm ready to face Shadra!"
        GOSSIP_ACTION_FACE_SHADRA           = GOSSIP_ACTION_INFO_DEF + 1,

        POINT_SHADRA_SHORE                  = 1,

        DATA_SHADRA_INVOKER                 = 1,
        DATA_SHADRA_TEAM                    = 2,
        DATA_SHADRA_STATE                   = 3,

        ACTION_SHADRA_END                   = 1,

        SHADRA_TEAM_HORDE                   = 1,
        SHADRA_TEAM_ALLIANCE                = 2,

        SHADRA_STATE_GONE                   = 0,        // dead or leaving: not counted
        SHADRA_STATE_BUSY                   = 1,        // walking out of the lake or fighting: a new accept joins her
        SHADRA_STATE_IDLE                   = 2         // out of combat after she came out (an evade): a new accept replaces her
    };

    // MoP's waypoints 312702 (points 1-24), the walk of its old static Shadra from the lake bed to the shore. Legion's static Shadra
    // stood on the same lake bed (-359.1, -2878.7, 60.2) and UWOW's summons came at the same shore (-320.3, -2897.9, 78.1).
    G3D::Vector3 const ShadraEmergePath[] =
    {
        { -358.817f, -2885.98f, 61.4881f }, { -358.109f, -2886.68f, 61.4881f }, { -356.246f, -2887.41f, 62.1131f },
        { -355.315f, -2887.78f, 62.7381f }, { -352.52f,  -2888.88f, 64.1131f }, { -350.656f, -2889.6f,  64.9881f },
        { -347.861f, -2890.7f,  65.7381f }, { -344.135f, -2892.16f, 66.4881f }, { -342.272f, -2892.89f, 67.1131f },
        { -340.408f, -2893.62f, 67.8631f }, { -339.477f, -2893.99f, 68.4881f }, { -336.682f, -2895.08f, 69.7381f },
        { -334.818f, -2895.81f, 70.8631f }, { -333.887f, -2896.18f, 71.8631f }, { -332.955f, -2896.54f, 72.4628f },
        { -332.023f, -2896.91f, 73.7128f }, { -331.092f, -2897.27f, 74.3378f }, { -330.16f,  -2897.64f, 74.9628f },
        { -328.297f, -2898.37f, 75.8378f }, { -326.434f, -2899.1f,  76.9628f }, { -324.57f,  -2899.83f, 77.7128f },
        { -321.775f, -2900.93f, 78.2608f }, { -314.322f, -2903.85f, 78.8858f }, { -312.785f, -2904.45f, 79.0577f }
    };
    size_t const ShadraEmergePathSize = std::extent<decltype(ShadraEmergePath)>::value;
    Position const ShadraSummonPos = { -358.817f, -2885.98f, 61.4881f, 5.90956f };

    // Where MoP had Marnal and four Bodychoppers standing, 16 yd from the Deathstalker Lookout (MoP's lookouts stand where Legion's do)
    Position const MarnalPos = { -275.217f, -2940.7f, 87.9364f, 2.54818f };
    Position const BodychopperPos[] =
    {
        { -271.641f, -2943.36f, 89.2776f, 2.70526f },
        { -271.832f, -2944.78f, 89.6094f, 2.70526f },
        { -270.266f, -2942.79f, 89.4478f, 2.70526f },
        { -270.359f, -2945.01f, 90.0193f, 2.70526f }
    };

    // Behind the Wildhammer Lookout, away from the lake: distance and angle from its facing; Talonaxe first
    float const WildhammerOffsets[5][2] = { { 6.0f, 0.0f }, { 8.0f, -0.6f }, { 8.0f, 0.6f }, { 10.0f, -0.3f }, { 10.0f, 0.3f } };

    float const ShadraSearchRange           = 200.0f;   // the lookouts stand 87-92 yd from the lake bed, 41-49 yd from the shore
    float const ShadraCreditRange           = 80.0f;
    float const ShadraHolderRange           = 150.0f;
    uint32 const ShadraCorpseTime           = 30 * IN_MILLISECONDS;
    uint32 const ShadraIdleDespawn          = 2 * MINUTE * IN_MILLISECONDS;
    uint32 const ShadraEmergeTimeout        = MINUTE * IN_MILLISECONDS;
    uint32 const ShadraNoPlayerDespawn      = 3 * MINUTE * IN_MILLISECONDS;
    uint32 const ShadraNoHolderDespawn      = 10 * IN_MILLISECONDS;
    uint32 const ShadraCheckInterval        = 2 * IN_MILLISECONDS;
    uint32 const ShadraHelperLifetime       = 15 * MINUTE * IN_MILLISECONDS;
    uint32 const ShadraHelperLinger         = 8 * IN_MILLISECONDS;

    uint32 const ShadraHelperEntries[] = { NPC_DARKCLERIC_MARNAL_EVENT, NPC_DEATHSTALKER_BODYCHOPPER, NPC_GRYPHON_MASTER_TALONAXE_EVENT, NPC_WILDHAMMER_SPIRITHUNTER };

    uint32 TeamQuest(uint32 team)
    {
        return team == SHADRA_TEAM_HORDE ? QUEST_SHADRA_HORDE : QUEST_SHADRA_ALLIANCE;
    }

    // DespawnOrUnsummon does nothing to a helper already leaving (JustDied gives them 8 s, m_despawn set): UnSummon takes it at once
    void UnsummonHelper(Creature* helper)
    {
        if (TempSummon* summon = helper->ToTempSummon())
            summon->UnSummon();
        else
            helper->DespawnOrUnsummon();
    }

    uint32 LookoutQuest(Creature* lookout)
    {
        return lookout->GetEntry() == NPC_DEATHSTALKER_LOOKOUT ? QUEST_SHADRA_HORDE : QUEST_SHADRA_ALLIANCE;
    }

    // Brings Shadra out of the lake for the player, unless she is out already (walking out or fighting: the player joins in).
    // The lookout decides the side: Marnal's Deathstalkers at the Deathstalker Lookout, Talonaxe's Wildhammers at the Wildhammer one.
    void StartShadra(Player* player, Creature* lookout)
    {
        if (!player->IsInWorld() || !player->IsAlive() || !lookout->IsInWorld())
            return;

        bool const horde = lookout->GetEntry() == NPC_DEATHSTALKER_LOOKOUT;
        uint32 const team = horde ? SHADRA_TEAM_HORDE : SHADRA_TEAM_ALLIANCE;

        // Out already: her side's players join that fight; the other side's wait for it to end (its helpers are hostile to them)
        // and bring their own Shadra afterwards with the lookout's option
        std::list<Creature*> shadras;
        lookout->GetCreatureListWithEntryInGrid(shadras, NPC_SHADRA, ShadraSearchRange);
        for (Creature* shadra : shadras)
        {
            if (!shadra->IsAIEnabled || shadra->AI()->GetData(DATA_SHADRA_STATE) != SHADRA_STATE_BUSY)
                continue;

            if (shadra->AI()->GetData(DATA_SHADRA_TEAM) != team)
                TC_LOG_DEBUG("scripts", "Hinterlands: %s waits, the other side's Shadra is out", player->GetName());
            return;
        }

        // Idle after an evade: she and her helpers go, and a new Shadra comes
        for (Creature* shadra : shadras)
            if (shadra->IsAIEnabled && shadra->AI()->GetData(DATA_SHADRA_STATE) == SHADRA_STATE_IDLE)
                shadra->AI()->DoAction(ACTION_SHADRA_END);

        // Helpers lingering after the last fight would fight the other side's
        std::list<Creature*> helpers;
        for (uint32 entry : ShadraHelperEntries)
            lookout->GetCreatureListWithEntryInGridAppend(helpers, entry, ShadraSearchRange);
        for (Creature* helper : helpers)
            if (helper->isSummon() && helper->IsInWorld())
                UnsummonHelper(helper);

        TempSummon* shadra = lookout->SummonCreature(NPC_SHADRA, ShadraSummonPos, TEMPSUMMON_CORPSE_TIMED_DESPAWN, ShadraCorpseTime);
        if (!shadra || !shadra->IsAIEnabled)
            return;

        TC_LOG_DEBUG("scripts", "Hinterlands: Shadra emerges for %s (%s)", player->GetName(), horde ? "Horde" : "Alliance");
        shadra->AI()->SetGUID(player->GetGUID(), DATA_SHADRA_INVOKER);
        shadra->AI()->SetData(DATA_SHADRA_TEAM, team);
    }
}

// 43007 - Shadra, summoned by a lookout; her spells stay in her SmartAI rows
struct npc_hinterlands_shadra : public SmartAI
{
    explicit npc_hinterlands_shadra(Creature* creature) : SmartAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        SmartAI::IsSummonedBy(summoner);

        me->setActive(true);    // the fight goes on, and her timers run, when nobody stands near
        me->SetWalk(true);
        me->GetMotionMaster()->MoveSmoothPath(POINT_SHADRA_SHORE, ShadraEmergePath, ShadraEmergePathSize, true);
    }

    void SetGUID(ObjectGuid const& guid, int32 id) override
    {
        if (id == DATA_SHADRA_INVOKER)
            _invokerGUID = guid;
        else
            SmartAI::SetGUID(guid, id);
    }

    void SetData(uint32 id, uint32 value) override
    {
        if (id != DATA_SHADRA_TEAM)
        {
            SmartAI::SetData(id, value);
            return;
        }

        if (_team)
            return;

        _team = value;
        if (value == SHADRA_TEAM_HORDE)
        {
            SummonHelper(NPC_DARKCLERIC_MARNAL_EVENT, MarnalPos);
            for (Position const& pos : BodychopperPos)
                SummonHelper(NPC_DEATHSTALKER_BODYCHOPPER, pos);
        }
        else if (Creature* lookout = me->FindNearestCreature(NPC_WILDHAMMER_LOOKOUT, ShadraSearchRange))
        {
            for (uint8 i = 0; i < 5; ++i)
            {
                Position pos = lookout->GetNearPosition(WildhammerOffsets[i][0], float(M_PI) + WildhammerOffsets[i][1]);
                lookout->UpdateGroundPositionZ(pos.GetPositionX(), pos.GetPositionY(), pos.m_positionZ);
                pos.SetOrientation(lookout->GetOrientation());
                SummonHelper(i ? NPC_WILDHAMMER_SPIRITHUNTER : NPC_GRYPHON_MASTER_TALONAXE_EVENT, pos);
            }
        }
    }

    uint32 GetData(uint32 id) const override
    {
        if (id == DATA_SHADRA_TEAM)
            return _team;
        if (id != DATA_SHADRA_STATE)
            return SmartAI::GetData(id);

        if (_ending || !me->IsAlive())
            return SHADRA_STATE_GONE;
        return (!_emerged || me->isInCombat()) ? SHADRA_STATE_BUSY : SHADRA_STATE_IDLE;
    }

    void DoAction(int32 const action) override
    {
        if (action == ACTION_SHADRA_END)
            End();
        else
            SmartAI::DoAction(action);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        SmartAI::MovementInform(type, id);

        if (type == EFFECT_MOTION_TYPE && id == POINT_SHADRA_SHORE)
            Emerged();
    }

    // Attacked on her way out (the walk is then replaced and never informs): she is out and fights where she stands. Her leash is
    // measured from her home, the lake-bed summon spot until now: it moves here, and the helpers get the same home when they are
    // released just after (ReleaseHelpers), so they reach her and drop a target when she does
    void EnterCombat(Unit* who) override
    {
        SmartAI::EnterCombat(who);
        if (!_emerged)
        {
            _emerged = true;
            me->SetHomePosition(me->GetPosition());
        }
        ReleaseHelpers();
    }

    void JustDied(Unit* killer) override
    {
        SmartAI::JustDied(killer);

        // The helpers may have killed her untapped: everyone nearby who holds her side's quest gets the kill (the tapper's group
        // has it from the core already)
        for (Player* player : HoldersInRange(ShadraCreditRange))
            player->KilledMonsterCredit(NPC_SHADRA, me->GetGUID());

        // "subdue and harvest her body", then they leave
        for (ObjectGuid const& guid : _helperGUIDs)
        {
            Creature* helper = ObjectAccessor::GetCreature(*me, guid);
            if (!helper || !helper->IsAlive())
                continue;

            if (helper->GetEntry() == NPC_DEATHSTALKER_BODYCHOPPER)
                helper->CastSpell(me, SPELL_CHOP_SHADRA, true);
            else if (helper->GetEntry() == NPC_DARKCLERIC_MARNAL_EVENT)
                helper->CastSpell(me, SPELL_BURN_SHADRA, true);
            helper->DespawnOrUnsummon(ShadraHelperLinger);
        }
        _helperGUIDs.clear();
    }

    void UpdateAI(uint32 diff) override
    {
        SmartAI::UpdateAI(diff);

        if (_ending || !me->IsAlive())
            return;

        // Nobody holding her side's quest near her any more (abandoned, failed, logged out, released far away): she and her helpers go
        if (_checkTimer <= diff)
        {
            _checkTimer = ShadraCheckInterval;
            if (AnyHolderNear())
                _noHolderTimer = 0;
            else if ((_noHolderTimer += ShadraCheckInterval) >= ShadraNoHolderDespawn)
            {
                End();
                return;
            }

            // A leader who evaded lost the taunt aura with his other auras
            if (_emerged && me->isInCombat())
                ApplyTaunt();
        }
        else
            _checkTimer -= diff;

        if (!_emerged)
        {
            // The walk ended without its inform
            if (_emergeTimer <= diff)
                Emerged();
            else
                _emergeTimer -= diff;
            return;
        }

        if (me->isInCombat())
        {
            _idleTimer = 0;

            // A fight with no player in it (the helpers' taunt holds her, or she fights a helper alone) ends after a while
            if (ThreatListHasPlayer())
                _noPlayerTimer = 0;
            else if ((_noPlayerTimer += diff) >= ShadraNoPlayerDespawn)
                End();
            return;
        }

        _noPlayerTimer = 0;

        // Nobody fights her (players gone, helpers dead, after an evade): she and her helpers go
        _idleTimer += diff;
        if (_idleTimer >= ShadraIdleDespawn)
            End();
    }

private:
    void SummonHelper(uint32 entry, Position const& pos)
    {
        if (TempSummon* helper = me->SummonCreature(entry, pos, TEMPSUMMON_TIMED_DESPAWN, ShadraHelperLifetime))
            _helperGUIDs.push_back(helper->GetGUID());
    }

    bool HoldsQuest(Player* player) const
    {
        return _team && player->GetQuestStatus(TeamQuest(_team)) == QUEST_STATUS_INCOMPLETE;
    }

    // Dead players count: GetPlayerListInGrid takes living ones only, and a holder lying dead by her (or running back as a ghost)
    // should find her when he is back on his feet. One who released at a distant graveyard, logged out or left is not in range.
    std::vector<Player*> HoldersInRange(float range) const
    {
        std::vector<Player*> holders;
        Map::PlayerList const& players = me->GetMap()->GetPlayers();
        for (Map::PlayerList::const_iterator itr = players.begin(); itr != players.end(); ++itr)
            if (Player* player = itr->getSource())
                if (player->IsInWorld() && me->IsWithinDistInMap(player, range) && HoldsQuest(player))
                    holders.push_back(player);
        return holders;
    }

    bool AnyHolderNear() const
    {
        return !HoldersInRange(ShadraHolderRange).empty();
    }

    bool ThreatListHasPlayer()
    {
        for (HostileReference* ref : me->getThreatManager().getThreatList())
            if (ref->getUnitGuid().IsPlayer())
                return true;
        return false;
    }

    // The leader (Marnal or Talonaxe, summoned first) taunts her once the helpers charge: the pulse reaches 100 yd without line of
    // sight and would pull her off the lake bed before she is out
    void ApplyTaunt()
    {
        if (!_helpersReleased || _helperGUIDs.empty())
            return;

        if (Creature* leader = ObjectAccessor::GetCreature(*me, _helperGUIDs.front()))
            if (leader->IsAlive() && !leader->HasAura(SPELL_SHADRA_TAUNT_AURA))
                leader->AddAura(SPELL_SHADRA_TAUNT_AURA, leader);
    }

    void Emerged()
    {
        if (_emerged)
            return;

        _emerged = true;
        _idleTimer = 0;

        Player* invoker = ObjectAccessor::GetPlayer(*me, _invokerGUID);
        if (invoker && (!invoker->IsAlive() || !me->IsWithinDistInMap(invoker, ShadraCreditRange)))
            invoker = nullptr;

        // The one who brought her out taps her
        if (invoker && !me->hasLootRecipient())
            me->SetLootRecipient(invoker);

        // Her leash centre moves from the lake bed (where the summon put her home) to the shore: the helpers' leader stands 90-100
        // yd from the lake bed, beyond the 60 yd she would chase him from there
        me->SetHomePosition(me->GetPosition());

        // She goes for the helpers' leader
        if (!me->isInCombat())
        {
            Unit* target = nullptr;
            if (!_helperGUIDs.empty())
                target = ObjectAccessor::GetCreature(*me, _helperGUIDs.front());
            if (!target || !target->IsAlive())
                target = invoker;
            if (target)
                AttackStart(target);
        }

        ReleaseHelpers();
    }

    void ReleaseHelpers()
    {
        if (_helpersReleased)
            return;

        _helpersReleased = true;
        for (ObjectGuid const& guid : _helperGUIDs)
        {
            Creature* helper = ObjectAccessor::GetCreature(*me, guid);
            if (!helper || !helper->IsAlive() || !helper->IsAIEnabled)
                continue;

            // Their leash centre moves from their spots (about 100 yd from the lake bed) to hers: Emerged and EnterCombat have just
            // moved it (the shore, or where she was first hit) and it does not move again, so she and they drop the same targets.
            // From the shore the leader's spot is 52 yd, the Bodychoppers' 55-57, the lookouts 41-49: inside the 60 yd ThreatRadius
            helper->SetHomePosition(me->GetHomePosition());
            helper->AI()->AttackStart(me);
        }
        ApplyTaunt();
    }

    void End()
    {
        if (_ending)
            return;

        _ending = true;
        for (ObjectGuid const& guid : _helperGUIDs)
            if (Creature* helper = ObjectAccessor::GetCreature(*me, guid))
                UnsummonHelper(helper);
        _helperGUIDs.clear();
        me->DespawnOrUnsummon();
    }

    ObjectGuid _invokerGUID;
    GuidVector _helperGUIDs;
    bool _emerged = false;
    bool _helpersReleased = false;
    bool _ending = false;
    uint32 _team = 0;
    uint32 _idleTimer = 0;
    uint32 _emergeTimer = ShadraEmergeTimeout;
    uint32 _noPlayerTimer = 0;
    uint32 _noHolderTimer = 0;
    uint32 _checkTimer = ShadraCheckInterval;
};

// 43299 - Deathstalker Lookout (26419), 43298 - Wildhammer Lookout (26532): accepting the quest brings Shadra out; "I'm ready to face
// Shadra!" while the lookout's quest is in the log brings her again (after a death, a logout, an evade, the other side's fight, or
// an accept that reached no hook).
// No AI of its own: the lookouts keep their AIName.
class npc_hinterlands_shadra_lookout : public CreatureScript
{
public:
    npc_hinterlands_shadra_lookout() : CreatureScript("npc_hinterlands_shadra_lookout") { }

    bool OnQuestAccept(Player* player, Creature* creature, Quest const* quest) override
    {
        if (quest->GetQuestId() == LookoutQuest(creature))
            StartShadra(player, creature);
        return false;
    }

    bool OnGossipHello(Player* player, Creature* creature) override
    {
        if (player->GetQuestStatus(LookoutQuest(creature)) != QUEST_STATUS_INCOMPLETE)
            return false;

        player->PrepareGossipMenu(creature, creature->GetCreatureTemplate()->GossipMenuId, true);
        if (BroadcastTextEntry const* text = sBroadcastTextStore.LookupEntry(BROADCAST_READY_TO_FACE_SHADRA))
            player->PlayerTalkClass->GetGossipMenu().AddMenuItem(-1, GossipOptionNpc::None,
                DB2Manager::GetBroadcastTextValue(text, player->GetSession()->GetSessionDbLocaleIndex(), player->getGender()),
                GOSSIP_SENDER_MAIN, GOSSIP_ACTION_FACE_SHADRA, "", 0);
        player->SendPreparedGossip(creature);
        return true;
    }

    // The option is checked again here: a select packet can name an action the menu never offered
    bool OnGossipSelect(Player* player, Creature* creature, uint32 /*sender*/, uint32 action) override
    {
        if (action != GOSSIP_ACTION_FACE_SHADRA)
            return false;

        player->PlayerTalkClass->SendCloseGossip();
        if (player->GetQuestStatus(LookoutQuest(creature)) == QUEST_STATUS_INCOMPLETE)
            StartShadra(player, creature);
        return true;
    }
};

// Every accept that goes through Player::AddQuestAndCheckCompletion with a giver: a party-shared accept (the sharer is the giver)
// reaches this hook and no creature hook. An accept at the lookout reaches both; the second finds her already out and joins.
class player_hinterlands_shadra_the_venom_queen : public PlayerScript
{
public:
    player_hinterlands_shadra_the_venom_queen() : PlayerScript("player_hinterlands_shadra_the_venom_queen") { }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        uint32 lookoutEntry;
        switch (quest->GetQuestId())
        {
            case QUEST_SHADRA_HORDE:    lookoutEntry = NPC_DEATHSTALKER_LOOKOUT; break;
            case QUEST_SHADRA_ALLIANCE: lookoutEntry = NPC_WILDHAMMER_LOOKOUT; break;
            default: return;
        }

        if (Creature* lookout = player->FindNearestCreature(lookoutEntry, ShadraSearchRange))
            StartShadra(player, lookout);
    }
};

void AddSC_hinterlands_shadra()
{
    RegisterCreatureAI(npc_hinterlands_shadra);
    new npc_hinterlands_shadra_lookout();
    new player_hinterlands_shadra_the_venom_queen();
}
