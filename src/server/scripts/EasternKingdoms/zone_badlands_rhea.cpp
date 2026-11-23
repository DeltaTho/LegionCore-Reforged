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

// Badlands: Rhea and the Red Dragonflight (Rheastrasza, Blam, the Gift and the Final Note).
//
// Quest support: 27769 Rhea Revealed, 27770 Lifting the Veil, 27771 Third Sample: Implanted Eggs (Nyxondra beaten into submission).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SmartAI.h"
#include "SpellMgr.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "zone_hillsbrad_scene.h"
#include <algorithm>

/*######
## Nyxondra (46658): Lifting the Veil 27770's vision and Third Sample: Implanted Eggs 27771
######*/

enum Nyxondra
{
    // creature_text 46658 (Legion's own rows, emotes): "%s slumps down in exhaustion." (BT 46759), "%s appears to be waking up!" (46760)
    TALK_NYXONDRA_SLUMPS                        = 0,
    TALK_NYXONDRA_WAKES                         = 1,

    FACTION_NYXONDRA_SUBDUED                    = 35
};

int32 const NyxondraSubmitPct = 36;                         // ours (MoP): "beat her into submission", at about a third
uint32 const NyxondraSubmissionMs = 15 * IN_MILLISECONDS;   // ours (MoP): she lies down about 15 s
float const NyxondraTextRange = 50.0f;

// 46658 - Nyxondra
// Derived from SmartAI: her Legion rows keep running (the summoned vision's prison bubble 87169 and its credit for Lifting the
// Veil, Flame Breath 8873 in combat).
// - A summoned copy (Rhea's 15 s vision for Lifting the Veil, under Nyxondra's Prison) is a vision only: friendly, passive and
//   unhurt (ours: Legion summoned her with her hostile template faction, so she could be pulled in her 15 s).
// - The captive at her spot (250311) cannot die: at about a third of her health she stops fighting, turns friendly and lies down
//   ("slumps down in exhaustion"), and 15 s later gets up ("appears to be waking up!"), hostile again, and walks home at full
//   health (the evade). Her implanted eggs lie at her spot and are taken while she lies down (Wowhead 2010-11-27 [+15],
//   2011-01-29 [+3] "only reduces her health to 1"; wiki 27771 notes). Legion's SmartAI has no COMBAT_STOP and no MOVE_OFFSET
//   action (MoP 203 / 114 are SET_KD / RISE_UP here), so this is C++.
// Each line goes to the players near her who see her (she is quest-invisible to everyone without 87007).
struct npc_badlands_nyxondra : public SmartAI
{
    explicit npc_badlands_nyxondra(Creature* creature) : SmartAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _vision = true;
        me->setFaction(FACTION_NYXONDRA_SUBDUED);
        me->SetReactState(REACT_PASSIVE);
        SmartAI::IsSummonedBy(summoner);
    }

    void JustRespawned() override
    {
        _subdued = false;
        _wakeTimer = 0;
        SmartAI::JustRespawned();
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->SetReactState(REACT_AGGRESSIVE);
    }

    void AttackStart(Unit* who) override
    {
        if (_vision || _subdued)
            return;
        SmartAI::AttackStart(who);
    }

    void MoveInLineOfSight(Unit* who) override
    {
        if (_vision || _subdued)
            return;
        SmartAI::MoveInLineOfSight(who);
    }

    void DamageTaken(Unit* attacker, uint32& damage, DamageEffectType dmgType) override
    {
        SmartAI::DamageTaken(attacker, damage, dmgType);

        if (_vision || _subdued)
        {
            damage = 0;
            return;
        }

        // Never killed: at most down to 1 hp
        if (damage >= me->GetHealth())
            damage = me->GetHealth() > 1 ? uint32(me->GetHealth() - 1) : 0;

        if (me->HealthBelowPctDamaged(NyxondraSubmitPct, damage))
            Submit(attacker);
    }

    void UpdateAI(uint32 diff) override
    {
        if (_subdued)
        {
            // Lying down, friendly and passive: no SmartAI update, whose victim update would evade her at once. The blow that
            // beat her down may have put its attacker back on her threat list after DamageTaken: out of combat again
            if (me->isInCombat())
            {
                me->CombatStop(true);
                me->DeleteThreatList();
            }

            if (_wakeTimer <= diff)
                Wake();
            else
                _wakeTimer -= diff;
            return;
        }

        SmartAI::UpdateAI(diff);
    }

private:
    void Submit(Unit* attacker)
    {
        _subdued = true;
        _wakeTimer = NyxondraSubmissionMs;

        me->InterruptNonMeleeSpells(false);
        me->CombatStop(true);
        me->DeleteThreatList();
        me->setFaction(FACTION_NYXONDRA_SUBDUED);    // an invalid target: players and their pets stop
        me->SetReactState(REACT_PASSIVE);
        me->GetMotionMaster()->Clear();
        me->GetMotionMaster()->MoveIdle();
        me->StopMoving();
        me->SetStandState(UNIT_STAND_STATE_SLEEP);
        TalkToWatchers(TALK_NYXONDRA_SLUMPS, attacker);
    }

    void Wake()
    {
        _subdued = false;
        _wakeTimer = 0;

        TalkToWatchers(TALK_NYXONDRA_WAKES, nullptr);
        me->SetStandState(UNIT_STAND_STATE_STAND);
        me->RestoreFaction();
        me->SetReactState(REACT_AGGRESSIVE);
        me->SetFullHealth();
        // Home to her spot (the evade also gives her addon aura, the quest invisibility, back after its aura wipe)
        EnterEvadeMode();
    }

    // The emote to every player near her who sees her, and to the one who beat her down
    void TalkToWatchers(uint8 group, Unit* attacker)
    {
        Player* beater = attacker ? attacker->GetCharmerOrOwnerPlayerOrPlayerItself() : nullptr;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, NyxondraTextRange);
        for (Player* player : players)
            if (player == beater || player->canSeeOrDetect(me))
                TalkToPlayer(me, group, player);

        if (beater && std::find(players.begin(), players.end(), beater) == players.end())
            TalkToPlayer(me, group, beater);
    }

    bool _vision = false;
    bool _subdued = false;
    uint32 _wakeTimer = 0;
};

/*######
## Rhea (46654): Rhea Revealed 27769 and Lifting the Veil 27770
######*/

enum Rhea
{
    QUEST_RHEA_REVEALED                         = 27769,    // objective: kill credit 46654 "Discover Rhea's true identity"
    QUEST_LIFTING_THE_VEIL                      = 27770,    // objective: kill credit 46658 "Witness the final piece of Rhea's studies"

    NPC_RHEA                                    = 46654,
    NPC_NYXONDRA                                = 46658,

    SPELL_SEE_QUEST_INVIS_RHEA_CAMP             = 87006,    // spell_area 2026_11_30_18, areas 5519 and 339
    AREA_RHEAS_CAMP                             = 5519,
    AREA_LETHLOR_RAVINE                         = 339,

    // creature_text 46654 (Legion's numbering; MoP's groups were the other way round)
    TALK_RHEA_LIFT_THE_VEIL                     = 0,        // BT 46757 "I will now remove the fog from your eyes.  Behold, our captive."
    TALK_RHEA_REVEALED                          = 1         // BT 46758 "Deathwing's madness overcomes him ..."
};

uint32 const RheaRevealDelayMs = 7 * IN_MILLISECONDS;       // MoP's (user-tested): her line, then the reveal
uint32 const RheaVisionMs = 15 * IN_MILLISECONDS;           // Legion's row 0: the vision lasts 15 s
uint32 const RheaScanMs = 2 * IN_MILLISECONDS;
float const RheaScanRange = 30.0f;
float const RheaSightRange = 60.0f;
float const RheaVisionSearchRange = 60.0f;
// Legion's row 0 summon spot of the vision (smart_scripts 46654 id 0)
Position const RheaVisionSpot = { -7015.17f, -3919.16f, 263.891f, 5.72521f };

// 46654 - Rhea (every copy: her camp in Lethlor Ravine, Dragon's Mouth, New Kargath and the Hidden Clutch hill)
// Derived from SmartAI: Legion's row 0 (Lifting the Veil accepted -> the 15 s vision of Nyxondra under her prison bubble, which
// credits the players within 50 yd) keeps running.
// - Lifting the Veil accepted: she says "I will now remove the fog from your eyes. Behold, our captive." (wiki 27770 notes; the
//   line was in Legion's creature_text, never said).
// - Rhea Revealed accepted: she says "Deathwing's madness overcomes him ..." (wiki 27769 notes; likewise never said) and 7 s
//   later the player is credited ("discover her true identity"). The credit hides her (her quest invisibility window ends at
//   27769 complete) and the phase definition 3/10 shows Rheastrasza 46655 where she stood. Before this nothing could credit
//   27769: Rheastrasza's own SmartAI credit searches players by phase mask and stood in a mask nobody had.
// - Every 2 s, a player within 30 yd who sees her, alive, holding either quest in progress with nothing running for it, gets
//   the same (27770: the running vision credits the player at once, else a new vision is summoned as row 0 does), so a quest
//   taken by a party share, or a credit lost to a relog, completes at her.
// Lines go to the player only (TalkToPlayer): Legion's creature_text has no personal range and she is quest-invisible to
// everyone outside her window. Ours (as MoP): the per-player timers and the 30 yd scan.
// Rheastrasza's Gift 27858 / 27898 is started by player_badlands_rheas_gift, however it was taken.
struct npc_badlands_rhea : public SmartAI
{
    explicit npc_badlands_rhea(Creature* creature) : SmartAI(creature) { }

    void sQuestAccept(Player* player, Quest const* quest) override
    {
        SmartAI::sQuestAccept(player, quest);

        switch (quest->GetQuestId())
        {
            case QUEST_RHEA_REVEALED:
                BeginReveal(player);
                break;
            case QUEST_LIFTING_THE_VEIL:
                // Legion's row 0 has just summoned the vision, whose rows credited the player
                TalkToPlayer(me, TALK_RHEA_LIFT_THE_VEIL, player);
                _visions.push_back({ player->GetGUID(), RheaVisionMs });
                break;
            default:
                break;
        }
    }

    void UpdateAI(uint32 diff) override
    {
        SmartAI::UpdateAI(diff);

        for (auto itr = _reveals.begin(); itr != _reveals.end();)
        {
            if (itr->Timer > diff)
            {
                itr->Timer -= diff;
                ++itr;
                continue;
            }

            if (Player* player = ObjectAccessor::GetPlayer(*me, itr->PlayerGUID))
                if (player->GetQuestStatus(QUEST_RHEA_REVEALED) == QUEST_STATUS_INCOMPLETE)
                    player->KilledMonsterCredit(NPC_RHEA);
            itr = _reveals.erase(itr);
        }

        for (auto itr = _visions.begin(); itr != _visions.end();)
        {
            if (itr->Timer > diff)
            {
                itr->Timer -= diff;
                ++itr;
            }
            else
                itr = _visions.erase(itr);
        }

        if (_scanTimer > diff)
        {
            _scanTimer -= diff;
            return;
        }
        _scanTimer = RheaScanMs;

        std::list<Player*> players;
        me->GetPlayerListInGrid(players, RheaSightRange);
        for (Player* player : players)
            RestoreCampSight(player);

        players.clear();
        me->GetPlayerListInGrid(players, RheaScanRange);
        for (Player* player : players)
        {
            if (!player->IsAlive() || !player->canSeeOrDetect(me))
                continue;

            if (player->GetQuestStatus(QUEST_RHEA_REVEALED) == QUEST_STATUS_INCOMPLETE && !Pending(_reveals, player))
                BeginReveal(player);

            if (player->GetQuestStatus(QUEST_LIFTING_THE_VEIL) == QUEST_STATUS_INCOMPLETE && !Pending(_visions, player))
                ShowVision(player);
        }
    }

private:
    struct PlayerTimer
    {
        ObjectGuid PlayerGUID;
        uint32 Timer;
    };

    static bool Pending(std::list<PlayerTimer> const& timers, Player* player)
    {
        for (PlayerTimer const& timer : timers)
            if (timer.PlayerGUID == player->GetGUID())
                return true;
        return false;
    }

    void BeginReveal(Player* player)
    {
        if (player->GetQuestStatus(QUEST_RHEA_REVEALED) != QUEST_STATUS_INCOMPLETE || Pending(_reveals, player))
            return;

        TalkToPlayer(me, TALK_RHEA_REVEALED, player);
        _reveals.push_back({ player->GetGUID(), RheaRevealDelayMs });
    }

    // Lifting the Veil for a player who missed the accept's vision: the vision running now is witnessed at once; otherwise one is
    // summoned as Legion's row 0 does, and its own rows credit the players within 50 yd
    void ShowVision(Player* player)
    {
        TalkToPlayer(me, TALK_RHEA_LIFT_THE_VEIL, player);
        _visions.push_back({ player->GetGUID(), RheaVisionMs });

        std::list<Creature*> visions;
        me->GetCreatureListWithEntryInGrid(visions, NPC_NYXONDRA, RheaVisionSearchRange);
        for (Creature* vision : visions)
        {
            if (vision->IsAlive() && vision->isSummon())
            {
                player->KilledMonsterCredit(NPC_NYXONDRA);
                return;
            }
        }

        // The vision's own credit reaches 50 yd from its spot, and a player on the far side of Rhea can stand 64 yd from it:
        // he witnesses it from where he stands, beside her
        me->SummonCreature(NPC_NYXONDRA, RheaVisionSpot, TEMPSUMMON_TIMED_OR_DEAD_DESPAWN, RheaVisionMs);
        player->KilledMonsterCredit(NPC_NYXONDRA);
    }

    // Her camp's detection (See Quest Invis 10, 87006) given back to a player inside its window who lost it to Legion's keyed
    // spell_area rule (Player::SetQuestUpdate re-checks only the rows keyed on the quest that changed: abandoning Second Sample
    // 27766 before the reveal fits none of the 27766 rows and takes the aura off although the main row still fits). Without it
    // she stays hidden until the player changes subzone. Only the spell_area rows of the player's area for 87006 decide.
    void RestoreCampSight(Player* player)
    {
        uint32 const area = player->GetAreaId();
        if ((area != AREA_RHEAS_CAMP && area != AREA_LETHLOR_RAVINE) || player->HasAura(SPELL_SEE_QUEST_INVIS_RHEA_CAMP))
            return;

        SpellAreaForAreaMapBounds bounds = sSpellMgr->GetSpellAreaForAreaMapBounds(area);
        for (SpellAreaForAreaMap::const_iterator itr = bounds.first; itr != bounds.second; ++itr)
        {
            if (itr->second->spellId == SPELL_SEE_QUEST_INVIS_RHEA_CAMP && itr->second->IsFitToRequirements(player, player->GetZoneId(), area))
            {
                player->CastSpell(player, SPELL_SEE_QUEST_INVIS_RHEA_CAMP, true);
                return;
            }
        }
    }

    std::list<PlayerTimer> _reveals;
    std::list<PlayerTimer> _visions;
    uint32 _scanTimer = RheaScanMs;
};

void AddSC_badlands_rhea()
{
    RegisterCreatureAI(npc_badlands_nyxondra);
    RegisterCreatureAI(npc_badlands_rhea);
}
