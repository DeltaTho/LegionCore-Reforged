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

/* Northern Barrens, Ratchet: the Limpet Mine's blast (14038), the Baron's ambush on Gazlowe's Fortune (14050) */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "GameObjectAI.h"
#include "GameObject.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "TemporarySummon.h"
#include "SpellScript.h"
#include <unordered_map>

/*######
## Love it or Limpet (14038): the Limpet Mine's blast hurts only its planter
######*/

enum NorthernBarrensLimpetMine
{
    NPC_LIMPET_MINE                 = 34767,
};

// 66168 Explosion, cast by the Limpet Mine 34767 (summoned for the planter by event 21873, smart_scripts list 3476700)
// What the player sees: if he has not swum off when the countdown ends, the planter takes the blast (200-300 damage within
// 25 yd). Sourced: 66168 (7.3.5 SpellEffect: effect 1 SCHOOL_DAMAGE, TARGET_UNIT_DEST_AREA_ENTRY, radius index 20), Wowhead
// 14038 comments 2010-12-16 [+9] "swim away", 2013-05-10 [+10].
// Ours: the target choice. TARGET_CHECK_ENTRY with no source-13 conditions takes every unit in the radius
// (WorldObjectSpellTargetCheck falls to its default), so other players, a second planter or the mine itself were hit; the
// dossier (D-F F-2) asks for the participants only. No condition can name the summoner of a plain summon (RELATION_OWNED_BY
// reads UNIT_FIELD_SUMMONED_BY, which a summon without properties never gets), so the targets are filtered here to the mine's
// summoner. 66168 cast by anything else keeps its targets.
class spell_northern_barrens_limpet_mine_explosion : public SpellScript
{
    PrepareSpellScript(spell_northern_barrens_limpet_mine_explosion);

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* caster = GetCaster();
        if (!caster || caster->GetEntry() != NPC_LIMPET_MINE || !caster->ToTempSummon())
            return;

        ObjectGuid const planter = caster->ToTempSummon()->GetSummonerGUID();
        targets.remove_if([planter](WorldObject* object) { return !object || object->GetGUID() != planter; });
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_northern_barrens_limpet_mine_explosion::FilterTargets, EFFECT_1, TARGET_UNIT_DEST_AREA_ENTRY);
    }
};

/*######
## Gazlowe's Fortune (14050): the Baron's ambush at the Curious Pirate Landmark
######*/

enum NorthernBarrensGazlowesFortune
{
    QUEST_GAZLOWES_FORTUNE          = 14050,

    NPC_AMBUSH_BARON_LONGSHORE      = 346700,   // Legion's ambush copy of the Baron (faction 14, no quest flags)
    NPC_AMBUSH_SOUTHSEA_CUTTHROAT   = 338300,   // Legion's ambush copy of the Cutthroat (kill credit 34779 for 887)

    SAY_BARON_HOLD_IT               = 0,        // creature_text 346700/0, BT 35060 "Hold it, $r! ..."
};

// Legion's own summon spots (smart_scripts 195206 source 1 ids 0-1, which this script replaces): the Baron 23 yd south-east of
// the landmark, the cutthroat 23 yd south-west of it.
static Position const AmbushBaronPos      = { -1157.04f, -3627.97f, 96.212f, 1.644f };
static Position const AmbushCutthroatPos  = { -1172.67f, -3624.67f, 94.153f, 0.839f };

// Sourced: running away, they "don't follow long" and vanish (Wowhead 14050 comment 2014-07-31 [+1]). Ours: 15 s out of combat.
static constexpr uint32 AmbushOutOfCombatDespawnMs = 15 * IN_MILLISECONDS;

// 195206 Curious Pirate Landmark (chest, lock 43 "Digging", loot 195206 with Gazlowe's Treasure Chest 46833)
// What the player sees (sourced: Wowhead 14050 beta comment [+12], comments 2010-11-30 [+6], 2011-03-08 [+3], 2011-08-06 and
// 2014-07-31 [+1], the wiki, BT 35060 with emote 5, the hand-in text "Oh, the Baron tried to stop you, did he?"): digging up
// the treasure brings Baron Longshore and a Southsea Cutthroat running in; the Baron yells "Hold it, <race>! I promised told ye
// where the treasure is, but never promised ye could keep it!" and both attack the digger. Running off, they give up after a
// while and vanish. The chest opens as before.
// Legion before: the chest's SmartAI summoned both copies on GOSSIP_HELLO with NOT_REPEATABLE, which a gameobject never resets
// (SmartGameObjectAI::Reset is not called), so the ambush came once per grid load (a reload rebuilds the AI) for whoever clicked first, quest or not,
// on the click before the "Digging" cast; the copies attacked any player within 30 yd for five minutes.
// Now: sprung when the chest is opened (Spell::SendLoot -> GossipHello with isUse true; the click's CMSG_GAMEOBJ_REPORT_USE
// calls it with isUse false), only for a digger with 14050 in progress, one ambush per digger at a time (a second digger gets
// his own); both copies attack him and the Baron's yell names his race. They vanish 15 s after leaving combat.
// Ours: the per-digger lock, the 15 s, the opener as the only target. Legion's copies, spots and yell text are kept.
struct go_northern_barrens_curious_pirate_landmark : public GameObjectAI
{
    go_northern_barrens_curious_pirate_landmark(GameObject* gameObject) : GameObjectAI(gameObject) { }

    bool GossipHello(Player* player, bool isUse) override
    {
        if (isUse && player->GetQuestStatus(QUEST_GAZLOWES_FORTUNE) == QUEST_STATUS_INCOMPLETE && !AmbushAlive(player->GetGUID()))
            Ambush(player);
        return false;   // the chest opens as before
    }

private:
    bool AmbushAlive(ObjectGuid const& digger)
    {
        // drop every digger whose ambush is gone, so the map stays small
        for (auto itr = _ambushers.begin(); itr != _ambushers.end();)
        {
            bool alive = false;
            for (ObjectGuid const& guid : itr->second)
                if (Creature* ambusher = ObjectAccessor::GetCreature(*go, guid))
                    if (ambusher->IsAlive())
                    {
                        alive = true;
                        break;
                    }

            if (alive)
                ++itr;
            else
                itr = _ambushers.erase(itr);
        }

        return _ambushers.find(digger) != _ambushers.end();
    }

    void Ambush(Player* player)
    {
        GuidVector& ambushers = _ambushers[player->GetGUID()];

        if (TempSummon* baron = go->SummonCreature(NPC_AMBUSH_BARON_LONGSHORE, AmbushBaronPos, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, AmbushOutOfCombatDespawnMs))
        {
            ambushers.push_back(baron->GetGUID());
            baron->AI()->Talk(SAY_BARON_HOLD_IT, player->GetGUID());
            baron->AI()->AttackStart(player);
        }

        if (TempSummon* cutthroat = go->SummonCreature(NPC_AMBUSH_SOUTHSEA_CUTTHROAT, AmbushCutthroatPos, TEMPSUMMON_TIMED_DESPAWN_OUT_OF_COMBAT, AmbushOutOfCombatDespawnMs))
        {
            ambushers.push_back(cutthroat->GetGUID());
            cutthroat->AI()->AttackStart(player);
        }

        if (ambushers.empty())
            _ambushers.erase(player->GetGUID());
    }

    std::unordered_map<ObjectGuid, GuidVector> _ambushers;   // per digger
};

void AddSC_northern_barrens_s9()
{
    RegisterSpellScript(spell_northern_barrens_limpet_mine_explosion);
    RegisterGameObjectAI(go_northern_barrens_curious_pirate_landmark);
}
