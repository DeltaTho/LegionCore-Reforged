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

/* Northern Barrens, Crossroads hunters and druids: Echeyakee's tame credit (881), Tonga's eagle and the summit scene (13988) */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SpellScript.h"
#include "Player.h"
#include "Pet.h"
#include "QuestDef.h"
#include "ObjectAccessor.h"
#include "TemporarySummon.h"
#include "MotionMaster.h"
#include "GameObject.h"
#include "../../EasternKingdoms/Zones/zone_hillsbrad_scene.h"   // TalkToPlayer: a line to one player only
#include <cmath>
#include <vector>

/*######
## Echeyakee (881): a tamed Echeyakee counts as conquered
######*/

enum NorthernBarrensEcheyakee
{
    QUEST_ECHEYAKEE         = 881,
    NPC_ECHEYAKEE           = 3475,
};

// 13481 - Tame Beast (the effect spell 1515's periodic aura triggers when the tame channel completes; Spell::EffectTameCreature)
// What the player sees (sourced: the 881 log text "Slay or subdue him"; Wowhead 881 comments 2010-11-24 [+47], 2011-01-04,
// 2011-03-05, 2011-05-26, 2011-06-04 that taming him counted - some 2011 replies say it did not, the quest text decides): a
// hunter who tames Echeyakee with Echeyakee (881) in progress gets "Conquer Echeyakee" done, as a kill would, and keeps him as
// his pet; his group gets nothing for a tame. Only a tame that really made a pet counts: the hunter had no pet before the effect
// (EffectTameCreature returns at once with a pet out) and has a pet of entry 3475 after it. Every other tame is untouched.
// Ours: the hook point (a SpellScript rather than a core edit). Effects run in DoSpellHitOnUnit after BeforeHit, OnHit follows
// them in DoAllEffectOnTarget (Spell.cpp ~2893, ~3153).
class spell_northern_barrens_tame_echeyakee : public SpellScript
{
    PrepareSpellScript(spell_northern_barrens_tame_echeyakee);

    void RecordTarget()
    {
        _hadPet = !GetCaster()->GetPetGUID().IsEmpty();
        Creature* target = GetHitCreature();
        _isEcheyakee = target && target->GetEntry() == NPC_ECHEYAKEE;
    }

    void CreditTame()
    {
        if (_hadPet || !_isEcheyakee)
            return;

        Player* player = GetCaster()->ToPlayer();
        if (!player || player->GetQuestStatus(QUEST_ECHEYAKEE) != QUEST_STATUS_INCOMPLETE)
            return;

        Pet* pet = player->GetPet();
        if (!pet || pet->GetEntry() != NPC_ECHEYAKEE)
            return;

        player->KilledMonsterCredit(NPC_ECHEYAKEE);
    }

    void Register() override
    {
        BeforeHit += SpellHitFn(spell_northern_barrens_tame_echeyakee::RecordTarget);
        OnHit += SpellHitFn(spell_northern_barrens_tame_echeyakee::CreditTame);
    }

private:
    bool _hadPet = true;
    bool _isEcheyakee = false;
};

/*######
## A Growing Problem (13988): Tonga's Eyes 34615 at Thunderhead Summit
######*/

enum NorthernBarrensGrowingProblem
{
    QUEST_A_GROWING_PROBLEM         = 13988,
    NPC_TONGAS_SPIRIT               = 34623,
    NPC_SUMMIT_CREDIT               = 34631,   // "Tonga's Eyes Taken to Summit" (objective 264777)
    GO_THUNDERHEAD_SUMMIT           = 195146,  // the summit circle (type 8 focus, radius 10), guid 32485

    TALK_EAGLE_CALLS_OUT            = 0,       // BT 34863 "Tonga's eagle calls out, then circles toward the peak." (emote)
    TALK_SPIRIT_WELL_DONE           = 0,       // BT 34864 (Legion's row)
    TALK_SPIRIT_DEVASTATION         = 1,       // BT 34865
    TALK_SPIRIT_SOUTH               = 2,       // BT 34866
    TALK_SPIRIT_FLORA               = 3,       // BT 34867
    TALK_SPIRIT_INVESTIGATE         = 4,       // BT 34868

    EVENT_EYES_CHECK                = 1,
    EVENT_EYES_SPIRIT,
    EVENT_EYES_LINE_1,
    EVENT_EYES_LINE_2,
    EVENT_EYES_LINE_3,
    EVENT_EYES_LINE_4,
    EVENT_EYES_LINE_5,
    EVENT_EYES_LAND,
    EVENT_EYES_END,

    POINT_EYES_CIRCLE               = 1,
    POINT_EYES_LAND                 = 2,
};

static constexpr float EYES_TRIGGER_RANGE   = 10.0f;   // the eagle itself at the banner (the focus radius)
static constexpr float EYES_CIRCLE_RADIUS   = 8.0f;
static constexpr float EYES_CIRCLE_HEIGHT   = 7.0f;
static constexpr uint32 EYES_CIRCLE_POINTS  = 6;
static constexpr float EYES_ABORT_RANGE     = 80.0f;
static constexpr float EYES_FOLLOW_DIST     = 2.5f;
// Where Legion's summit row had the spirit appear (smart_scripts 195146 id 1's position, 2.4 yd from the banner)
static Position const TongasSpiritPos = { -1480.68f, -3294.02f, 210.76f, 0.0f };

// What the player sees (sourced: Wowhead 13988 comments 2010-07-07 beta, 2011-01-14 [+20], 2012-02-19 [+214] and replies,
// 2013-04-04 [+9], 2014-02-09; broadcast texts 34863-34868; a 5.4.8 video in MoP's research: the eagle flies with the player,
// the spirit appears beside the circle, the objective completes within ~10 s of it): Tonga's eagle (from the totem 46782,
// 65751) follows the player; when it reaches the summit circle (totems and banner, GO 195146) with the quest in progress it
// calls out (an emote to its owner), flies one circle round the banner, and a ghostly Tonga appears at the circle; "Tonga's
// Eyes Taken to Summit" completes for the eagle's owner as he appears; Tonga speaks his five lines 4.5 s apart, the eagle lands
// by the spirit and both go.
// Ours: the circle's size, height and timing, the line spacing, the lines and the spirit private to the owner (a public
// spirit per scene would stand on the summit for everyone), the eagle passive and immune, the eagle leaving as soon as 13988
// is no longer in the log (abandoned or handed in), the scene ending if the owner dies or goes more than 80 yd away.
// Credit to the owner only (KilledMonsterCredit), not 65773 (a KILL_CREDIT2 the group shares).
struct npc_northern_barrens_tonga_eyes : public ScriptedAI
{
    npc_northern_barrens_tonga_eyes(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        if (!summoner->IsPlayer())
            return;

        _ownerGUID = summoner->GetGUID();

        // One eagle per player (W3 W6: a totem used while an eagle was out left two, and both played the scene). The newer
        // one replaces the older, unless the older is in the middle of its scene: then the newer one goes and the scene
        // finishes. SummonProperties 821 slot 6 does not evict an older summon itself (TempSummon::InitStats, canUnsummon).
        // Ours: which of the two stays.
        GuidList const eagles = *summoner->GetSummonList(me->GetEntry());   // a copy: the list changes as summons leave
        for (ObjectGuid const& guid : eagles)
        {
            if (guid == me->GetGUID())
                continue;
            Creature* other = ObjectAccessor::GetCreature(*me, guid);
            if (!other || other->IsDespawn())
                continue;
            npc_northern_barrens_tonga_eyes* otherAI = CAST_AI(npc_northern_barrens_tonga_eyes, other->AI());
            if (!otherAI || otherAI->_ended)
                continue;
            if (otherAI->_inScene)
            {
                _ended = true;
                me->DespawnOrUnsummon(100);   // not at once: the summoning spell still handles this creature after InitSummon
                return;
            }
            otherAI->End();
        }

        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->GetMotionMaster()->MoveFollow(summoner, EYES_FOLLOW_DIST, float(M_PI) * 0.75f);
        _events.Reset();
        _events.ScheduleEvent(EVENT_EYES_CHECK, 1000);
    }

    void Reset() override { }
    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }

    // Out of the scene an evade only sends it back to its owner
    void EnterEvadeMode() override
    {
        if (_inScene)
            return;
        if (Player* owner = GetOwnerPlayer())
            me->GetMotionMaster()->MoveFollow(owner, EYES_FOLLOW_DIST, float(M_PI) * 0.75f);
    }

    Player* GetOwnerPlayer() const
    {
        return ObjectAccessor::GetPlayer(*me, _ownerGUID);
    }

    Creature* GetSpirit() const
    {
        return ObjectAccessor::GetCreature(*me, _spiritGUID);
    }

    void SayTo(Creature* speaker, uint8 group)
    {
        if (speaker)
            if (Player* owner = GetOwnerPlayer())
                TalkToPlayer(speaker, group, owner);
    }

    void StartScene(GameObject* summit)
    {
        _inScene = true;
        Position const center = summit->GetPosition();
        SayTo(me, TALK_EAGLE_CALLS_OUT);

        // One circle round the banner, starting on the eagle's side of it
        float const start = summit->GetAngle(me);
        _circle.clear();
        for (uint32 i = 1; i <= EYES_CIRCLE_POINTS; ++i)
        {
            float const angle = Position::NormalizeOrientation(start + float(i) * 2.0f * float(M_PI) / float(EYES_CIRCLE_POINTS));
            _circle.emplace_back(center.GetPositionX() + EYES_CIRCLE_RADIUS * std::cos(angle),
                center.GetPositionY() + EYES_CIRCLE_RADIUS * std::sin(angle), center.GetPositionZ() + EYES_CIRCLE_HEIGHT);
        }
        _nextPoint = 0;

        me->GetMotionMaster()->Clear();
        me->SetCanFly(true);
        me->SetDisableGravity(true);
        MoveNextCirclePoint();
    }

    void MoveNextCirclePoint()
    {
        if (_nextPoint >= _circle.size())
        {
            _events.ScheduleEvent(EVENT_EYES_SPIRIT, 200);
            return;
        }
        Position const& pos = _circle[_nextPoint];
        me->GetMotionMaster()->MovePoint(POINT_EYES_CIRCLE, pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), false);
    }

    void MovementInform(uint32 type, uint32 id) override
    {
        if (type == POINT_MOTION_TYPE && id == POINT_EYES_CIRCLE && _inScene && !_ended)
        {
            ++_nextPoint;
            MoveNextCirclePoint();
        }
    }

    void SummonSpiritAndCredit()
    {
        Player* owner = GetOwnerPlayer();
        if (!owner)
        {
            End();
            return;
        }

        Position pos = TongasSpiritPos;
        pos.SetOrientation(pos.GetAngle(owner));
        // private to the owner (viewerGuid); 60 s at most whatever happens to the eagle
        if (TempSummon* spirit = me->SummonCreature(NPC_TONGAS_SPIRIT, pos, TEMPSUMMON_TIMED_DESPAWN, 60000, 0, _ownerGUID))
        {
            _spiritGUID = spirit->GetGUID();
            spirit->SetReactState(REACT_PASSIVE);
            spirit->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        }

        if (owner->GetQuestStatus(QUEST_A_GROWING_PROBLEM) == QUEST_STATUS_INCOMPLETE)
            owner->KilledMonsterCredit(NPC_SUMMIT_CREDIT);

        _events.ScheduleEvent(EVENT_EYES_LINE_1, 2000);
        _events.ScheduleEvent(EVENT_EYES_LINE_2, 6500);
        _events.ScheduleEvent(EVENT_EYES_LINE_3, 11000);
        _events.ScheduleEvent(EVENT_EYES_LINE_4, 15500);
        _events.ScheduleEvent(EVENT_EYES_LINE_5, 20000);
        _events.ScheduleEvent(EVENT_EYES_LAND, 25000);
        _events.ScheduleEvent(EVENT_EYES_END, 29000);
    }

    void UnsummonSpirit()
    {
        if (Creature* spirit = GetSpirit())
            if (TempSummon* summon = spirit->ToTempSummon())
                summon->UnSummon();
        _spiritGUID.Clear();
    }

    // Every end: the spirit and the eagle go
    void End()
    {
        if (_ended)
            return;
        _ended = true;
        _events.Reset();
        UnsummonSpirit();
        me->DespawnOrUnsummon();
    }

    void JustDied(Unit* /*killer*/) override
    {
        UnsummonSpirit();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_ended)
            return;

        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_EYES_CHECK:
                {
                    _events.ScheduleEvent(EVENT_EYES_CHECK, 1000);
                    Player* owner = GetOwnerPlayer();
                    if (!owner || !owner->IsInWorld())
                    {
                        End();
                        return;
                    }

                    if (_inScene)
                    {
                        // The scene is the owner's: it stops if he leaves or dies
                        if (!owner->IsAlive() || owner->GetMapId() != me->GetMapId() || owner->GetDistance(me) > EYES_ABORT_RANGE)
                        {
                            End();
                            return;
                        }
                        break;
                    }

                    QuestStatus const status = owner->GetQuestStatus(QUEST_A_GROWING_PROBLEM);
                    if (status == QUEST_STATUS_NONE || status == QUEST_STATUS_REWARDED)
                    {
                        End();   // abandoned, or a totem used after the turn-in
                        return;
                    }

                    if (status == QUEST_STATUS_INCOMPLETE && owner->IsAlive())
                        if (GameObject* summit = me->FindNearestGameObject(GO_THUNDERHEAD_SUMMIT, EYES_TRIGGER_RANGE))
                            StartScene(summit);
                    break;
                }
                case EVENT_EYES_SPIRIT:
                    SummonSpiritAndCredit();
                    break;
                case EVENT_EYES_LINE_1:
                    SayTo(GetSpirit(), TALK_SPIRIT_WELL_DONE);
                    break;
                case EVENT_EYES_LINE_2:
                    SayTo(GetSpirit(), TALK_SPIRIT_DEVASTATION);
                    break;
                case EVENT_EYES_LINE_3:
                    SayTo(GetSpirit(), TALK_SPIRIT_SOUTH);
                    break;
                case EVENT_EYES_LINE_4:
                    SayTo(GetSpirit(), TALK_SPIRIT_FLORA);
                    break;
                case EVENT_EYES_LINE_5:
                    SayTo(GetSpirit(), TALK_SPIRIT_INVESTIGATE);
                    break;
                case EVENT_EYES_LAND:
                    // The eagle comes down beside the spirit ("landed with the spirit", 2012-02-19 replies)
                    if (Creature* spirit = GetSpirit())
                    {
                        Position land = spirit->GetNearPosition(2.0f, float(M_PI) / 2.0f);
                        me->GetMotionMaster()->MovePoint(POINT_EYES_LAND, land.GetPositionX(), land.GetPositionY(), spirit->GetPositionZ(), false);
                    }
                    break;
                case EVENT_EYES_END:
                    End();
                    return;
                default:
                    break;
            }
            if (_ended)
                return;
        }
    }

private:
    EventMap _events;
    ObjectGuid _ownerGUID;
    ObjectGuid _spiritGUID;
    std::vector<Position> _circle;
    size_t _nextPoint = 0;
    bool _inScene = false;
    bool _ended = false;
};

// Tonga's Spirit 34623, the actor of the eagle's summit scene
// What the player should see: the ghostly Tonga goes when the eagle goes, whatever ends it. The eagle's own End() unsummons
// him; this covers the ends that bypass the eagle's script: SummonProperties 821 flag 0x8 unsummons the eagle 100 ms after
// its owner dies (Unit.cpp, the tempSummonList loop), and TempSummon::UnSummon runs no AI hook of the eagle, so the spirit
// (summoned by the eagle, no properties) stood for the rest of his 60 s (walk W3 W5). Ours: the 0.5 s check.
struct npc_northern_barrens_tonga_spirit : public ScriptedAI
{
    npc_northern_barrens_tonga_spirit(Creature* creature) : ScriptedAI(creature) { }

    void Reset() override
    {
        me->SetReactState(REACT_PASSIVE);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 500;

        TempSummon* summon = me->ToTempSummon();
        if (!summon || summon->IsDespawn())
            return;

        // The summoner is the eagle; once it is despawning or gone from the map, so is the spirit
        Unit* eagle = summon->GetSummoner();
        if (!eagle || !eagle->IsAlive() || (eagle->ToCreature() && eagle->ToCreature()->IsDespawn()))
            summon->UnSummon();
    }

private:
    uint32 _checkTimer = 500;
};

void AddSC_northern_barrens_s6()
{
    RegisterSpellScript(spell_northern_barrens_tame_echeyakee);
    RegisterCreatureAI(npc_northern_barrens_tonga_eyes);
    RegisterCreatureAI(npc_northern_barrens_tonga_spirit);
}
