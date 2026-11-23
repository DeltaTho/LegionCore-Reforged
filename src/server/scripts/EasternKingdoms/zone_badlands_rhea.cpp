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
// Quest support: 27769 Rhea Revealed, 27770 Lifting the Veil, 27771 Third Sample: Implanted Eggs (Nyxondra beaten into submission),
// 27858 / 27898 Rheastrasza's Gift (Deathwing's camera scene).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "SmartAI.h"
#include "SpellMgr.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "GameObject.h"
#include "SpellScript.h"
#include "SpellAuraEffects.h"
#include "TemporarySummon.h"
#include "Vehicle.h"
#include "WorldSession.h"
#include "zone_hillsbrad_scene.h"
#include <algorithm>
#include <cmath>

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

// Rheastrasza's Gift (below): the Clutch Rhea starts its scene for a holder who took it away from her
static uint32 HeldRheasGift(Player* player);
static void StartRheasGift(Player* player);
Position const RheaClutchSpot = { -6540.0f, -2393.4f, 291.81f };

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
// Rheastrasza's Gift 27858 / 27898 is started by player_badlands_rheas_gift on accept near the Clutch copy; a Gift taken
// elsewhere starts when its holder comes within 30 yd of the Clutch copy (her scan).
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
        bool const clutchCopy = me->GetExactDist2d(RheaClutchSpot.GetPositionX(), RheaClutchSpot.GetPositionY()) < 5.0f;
        for (Player* player : players)
        {
            // A Gift taken away from the hill (a party share elsewhere) plays when its holder comes to the Clutch Rhea (she is
            // hidden from him then: her window ends at the Gift taken); StartRheasGift skips a player already in the scene
            if (clutchCopy && player->IsAlive() && !player->GetVehicle() && HeldRheasGift(player))
                StartRheasGift(player);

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

/*######
## Rheastrasza's Gift (27858 Alliance, 27898 Horde)
######*/

enum RheasGift
{
    QUEST_RHEAS_GIFT_A                          = 27858,    // objective: kill credit 46654 "Wait for Rhea to retrieve the egg"
    QUEST_RHEAS_GIFT_H                          = 27898,

    NPC_RG_RHEA                                 = 46955,    // "Rhea", the actor (no quest flags)
    NPC_RG_MIRROR_IMAGE                         = 46956,    // Player Mirror Image: the player's copy hiding in the bushes
    NPC_RG_DEATHWING                            = 46957,
    NPC_RG_CAMERA                               = 46958,    // RG Event Camera, Vehicle 1230

    GO_RG_DRAGON_EGG                            = 206505,

    // The RG spell block (7.3.5 = 5.4.8). 87434 is personal (SummonProperties 2993, flag 0x10) and lands on its
    // spell_target_position; 87435 is a vehicle summon (3118, Control 4: the caster rides it at once, the camera is his minion)
    SPELL_RG_SUMMON_MIRROR_IMAGE                = 87434,
    SPELL_RG_SUMMON_CAMERA                      = 87435,
    SPELL_RG_MASTER_FORCE_PHASE                 = 87436,    // phase 307 "Rheastrasza's Gift" + triggers 87435
    SPELL_RG_CANCEL_PHASE_AND_TELEPORT          = 87437,    // removes 87436, teleports to the mirror image's spot (the end spell)
    SPELL_RG_MIRROR_IMAGE_AURA                  = 87439,
    // 87433 RG: Summon Rhea and 87442 RG: Summon Deathwing are not cast: the camera summons both actors itself at their
    // spell_target_position spots (SummonActor: personal, despawned with the scene). 87444 / 87446 (the camera's channels to
    // Deathwing and the copy) are not cast either: only their channel object is used (Aim), so no beam is drawn
    SPELL_RG_FLAME_BREATH                       = 87455,    // Deathwing's cosmetic breath, a 3 s channel on himself
    SPELL_RG_HOLD_EGG                           = 87457,
    SPELL_RG_DEATHWING_FLYSITGROUND             = 87458,
    SPELL_RG_EMOTE_STATE_FALL                   = 87462,    // "Cosmetic - Emote State: Fall" (Rhea's end: ours)

    // Vehicle 1230's seats (VehicleSeat 8861 / 8862 / 8865, 7.3.5 = 5.4.8), one CameraMode each (90 / 91 / 94, unchanged):
    //  seat 0, mode 90: looks from the camera at a world point at the back of the cave beside the egg.
    //  seat 1, mode 91: looks at a point 15 yd above the camera's channel object (Deathwing's head).
    //  seat 2, mode 94: looks at the camera's channel object (the player's copy).
    RG_SEAT_DEATHWING                           = 1,
    RG_SEAT_HIDING_PLACE                        = 2,

    // Rhea 46955 (creature_text, 2026_11_30_24)
    TALK_RG_RHEA_LEAVE_THIS                     = 0,    // I'll just leave this right here. (BT 46974, emote 432)
    TALK_RG_RHEA_GET_THE_EGG                    = 1,    // Now to get the egg... (46975)
    TALK_RG_RHEA_LITTLE_BABY                    = 2,    // How's my little baby doing? (46976)
    TALK_RG_RHEA_ITS_YOU                        = 3,    // No... it's... it's you!  NO! (46977)
    TALK_RG_RHEA_MERCY                          = 4,    // Yes.  Just... just show mercy to the egg. (46981)
    // Deathwing 46957
    TALK_RG_DEATHWING_WHELP                     = 0,    // You impetuous little whelp... (46979)
    TALK_RG_DEATHWING_READY                     = 1,    // Are you ready to die, dragon? (46980)
    TALK_RG_DEATHWING_MERCY                     = 2,    // Mercy?! (46982, yell)
    TALK_RG_DEATHWING_NO_MERCY                  = 3,    // THERE IS NO MERCY!  YOU WILL BURN FOR THIS, DRAGON! (46983, yell)

    EVENT_RG_RHEA_WALKS_IN                      = EVENT_SCENE_FIRST,
    EVENT_RG_NOTE,
    EVENT_RG_TO_THE_EGG,
    EVENT_RG_LITTLE_BABY,
    EVENT_RG_PICKS_UP_THE_EGG,
    EVENT_RG_WALKS_OUT,
    EVENT_RG_ITS_YOU,
    EVENT_RG_SHOT_DEATHWING,
    EVENT_RG_WHELP,
    EVENT_RG_READY_TO_DIE,
    EVENT_RG_SHOW_MERCY,
    EVENT_RG_MERCY,
    EVENT_RG_NO_MERCY,
    EVENT_RG_BREATH,
    EVENT_RG_RHEA_FALLS,
    EVENT_RG_BREATH_AGAIN,
    EVENT_RG_FLIES_OFF,
    EVENT_RG_CAMERA_OUT,
    EVENT_RG_SHOT_HIDING_PLACE,
    EVENT_RG_END,

    POINT_RG_WALK                               = 1,
    POINT_RG_CAMERA                             = 2,
    POINT_RG_FLY_OFF                            = 3
};

// The Hidden Clutch copy of Rhea (146972301) stands here; only a Gift taken near her starts the scene
Position const RgClutchRheaSpot = { -6540.0f, -2393.4f, 291.81f };
// The mirror image's spot (87434), where 87437 sets the player down at the end
Position const RgHidingPlace = { -6534.23f, -2388.45f, 295.384f, 4.24962f };
// The camera's summon spot (87435), in the bushes on the hill
Position const RgCameraSpot = { -6534.23f, -2394.83f, 293.107f };
// The static Rhea's Final Note 206504 (25948161), Devastation's ender, just inside the cave
Position const RgStaticNoteSpot = { -6473.92f, -2480.95f, 306.822f };
// The actors' and the egg's spots: the spell_target_position rows of 87433 (Rhea, the cave mouth), 87442 (Deathwing, the
// entrance) and 87460 (the egg, the back of the cave), as both TDBs and MoP have them
Position const RgRheaSpot = { -6482.25f, -2446.47f, 306.276f, 5.10554f };
Position const RgDeathwingSpot = { -6487.35f, -2434.16f, 299.438f, 5.18188f };
Position const RgEggSpot = { -6467.92f, -2481.08f, 305.677f, 1.88223f };

// Rhea's stops in the cave (ours, MoP's, on the vmap floor; she walks there by path finding): beside the note, beside the egg
// and on the way back out, 9 yd in front of the camera, where she sees Deathwing
Position const RgRheaNoteStop = { -6472.8f, -2478.6f, 306.49f };
Position const RgRheaEggStop = { -6469.4f, -2480.4f, 305.66f };
Position const RgRheaSeesDeathwing = { -6472.6f, -2471.0f, 306.25f };

// Deathwing's way off (ours): up from the entrance and away north-west, over the bushes where the player hides ("flies off
// without noticing the player hiding in the bushes outside the cave", 2010-11-30)
Position const RgDeathwingFlyOff[] =
{
    { -6492.0f, -2428.0f, 318.0f },
    { -6515.0f, -2400.0f, 338.0f },
    { -6560.0f, -2350.0f, 355.0f },
    { -6620.0f, -2290.0f, 370.0f }
};

// The actors and the camera are the player's personal summons; the camera carries the player up to 110 yd from the copy.
// Visibility.Distance.Continents is 90 yd here: the actors and the egg are shown from 200 yd
float const RgSearchRange = 200.0f;
float const RgActorSightYd = 200.0f;
// Only a Gift taken this near the Clutch Rhea plays the scene (the copy stands 7.6 yd from her, so every start is within the 40 yd
// of 87439's range and SelectOwnCopy); a login this near the camera spot completes a Gift in progress
float const RgStartRangeYd = 30.0f;
float const RgLoginRangeYd = 150.0f;
// The end spell 87437 sets a player down at the bushes only from this near (on map 0)
float const RgSetDownRangeYd = 300.0f;

static uint32 HeldRheasGift(Player* player)
{
    for (uint32 questId : { uint32(QUEST_RHEAS_GIFT_A), uint32(QUEST_RHEAS_GIFT_H) })
        if (player->GetQuestStatus(questId) == QUEST_STATUS_INCOMPLETE)
            return questId;
    return 0;
}

// "Wait for Rhea to retrieve the egg" (kill credit 46654: quest_objectives 267458 / 266914), once: only while the quest is in
// progress, also to a dead player. 87446's own KILL_CREDIT is never cast (see Aim)
static void CreditRheasGift(Player* player)
{
    if (HeldRheasGift(player))
        player->KilledMonsterCredit(NPC_RHEA);
}

// Set while the scene start clears a leftover master aura, which must not credit the new quest (see the aura script)
static thread_local bool RgClearingLeftover = false;

// Taking the Gift (from the Clutch Rhea, the quest log or a share) plays the scene, only on the Hidden Clutch hill: every Rhea
// copy shares the entry's quest rows, and only the Clutch copy stands where the scene is staged. Taken elsewhere, the quest stays in
// progress and the scene plays when the player comes within 30 yd of the Clutch Rhea (her scan calls this again; ours: retail
// gave the Gift only there). The copy is made first, so that it
// takes the player's looks (a mount or a form included) before the camera's seat dismounts the player; then the master aura
// (phase 307, which no spawn uses: it hides nothing) summons the camera, whose vehicle summon seats the player.
static void StartRheasGift(Player* player)
{
    if (!player->IsInWorld() || player->GetSession()->PlayerLogout() || !HeldRheasGift(player))
        return;

    if (player->GetMapId() != 0 || player->GetExactDist2d(RgClutchRheaSpot.GetPositionX(), RgClutchRheaSpot.GetPositionY()) > RgStartRangeYd)
    {
        TC_LOG_DEBUG("scripts", "player_badlands_rheas_gift: %s holds Rheastrasza's Gift at %.1f %.1f (map %u), away from the Hidden Clutch; "
            "the scene waits until he comes to the Clutch Rhea", player->GetName(), player->GetPositionX(),
            player->GetPositionY(), player->GetMapId());
        return;
    }

    // Already watching; or not able to take a seat (a ghost or on a taxi cannot take a quest from Rhea, but a share can reach one)
    if (!FindOwnSummon(player, NPC_RG_CAMERA, RgSearchRange).IsEmpty() || !player->IsAlive() || player->isInFlight())
        return;

    // On another vehicle (a passenger mount): off it first, as the camera's seat would take the player off it anyway
    if (player->GetVehicle())
        player->ExitVehicle();

    // What is left of an earlier scene of the player's
    for (uint32 entry : { uint32(NPC_RG_MIRROR_IMAGE), uint32(NPC_RG_RHEA), uint32(NPC_RG_DEATHWING) })
    {
        std::list<Creature*> creatures;
        player->GetCreatureListWithEntryInGrid(creatures, entry, RgSearchRange);
        for (Creature* creature : creatures)
            if (creature->isSummon() && creature->ToTempSummon()->GetSummonerGUID() == player->GetGUID())
                creature->DespawnOrUnsummon();
    }
    RgClearingLeftover = true;
    player->RemoveAurasDueToSpell(SPELL_RG_MASTER_FORCE_PHASE);
    RgClearingLeftover = false;

    // The seated player cannot be reached; mobs that followed let go (ours)
    player->CombatStop();

    player->CastSpell(player, SPELL_RG_SUMMON_MIRROR_IMAGE, true);
    player->CastSpell(player, SPELL_RG_MIRROR_IMAGE_AURA, true);
    player->CastSpell(player, SPELL_RG_MASTER_FORCE_PHASE, true);

    // The master aura's trigger is the camera's only summon: should it not have come, it is cast directly; with no camera at all
    // nothing would end the scene, so the quest is completed without it (the chain must not stop here)
    if (FindOwnSummon(player, NPC_RG_CAMERA, RgSearchRange).IsEmpty())
        player->CastSpell(player, SPELL_RG_SUMMON_CAMERA, true);
    if (FindOwnSummon(player, NPC_RG_CAMERA, RgSearchRange).IsEmpty())
    {
        TC_LOG_ERROR("scripts", "player_badlands_rheas_gift: no RG Event Camera for %s; Rheastrasza's Gift is completed without its scene",
            player->GetName());
        CreditRheasGift(player);
        player->RemoveAurasDueToSpell(SPELL_RG_MASTER_FORCE_PHASE);
    }
}

// 46955 Rhea, 46956 Player Mirror Image, 46957 Deathwing (Rheastrasza's Gift)
// Passive and out of reach (npc_hillsbrad_scene_actor); the camera moves and voices them. They stand 60-110 yd from where the
// camera starts and the continent's visibility is 90 yd, so they are shown from 200 yd and keep updating far from players
// (active). Rhea and Deathwing are the camera's actors (despawned with the scene); the copy is the player's own summon (87434)
// and leaves once its player has neither the camera nor the master aura.
struct npc_badlands_rg_actor : public npc_hillsbrad_scene_actor
{
    explicit npc_badlands_rg_actor(Creature* creature) : npc_hillsbrad_scene_actor(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        me->SetReactState(REACT_PASSIVE);
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_IMMUNE_TO_PC | UNIT_FLAG_IMMUNE_TO_NPC);
        me->setActive(true);
        me->SetVisibilityDistanceOverride(RgActorSightYd);

        if (me->GetEntry() == NPC_RG_MIRROR_IMAGE)
            if (Player* player = summoner->ToPlayer())
                _playerGUID = player->GetGUID();
    }

    void EnterEvadeMode() override { }

    void DamageTaken(Unit* /*attacker*/, uint32& damage, DamageEffectType /*dmgType*/) override
    {
        damage = 0;
    }

    void UpdateAI(uint32 diff) override
    {
        if (_playerGUID.IsEmpty())
            return;

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = 1 * IN_MILLISECONDS;

        Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID);
        if (!player || !player->IsInWorld()
            || (!player->HasAura(SPELL_RG_MASTER_FORCE_PHASE) && FindOwnSummon(player, NPC_RG_CAMERA, RgSearchRange).IsEmpty()))
            me->DespawnOrUnsummon();
    }

private:
    ObjectGuid _playerGUID;
    uint32 _checkTimer = 2 * IN_MILLISECONDS;
};

// 46958 - RG Event Camera
// Plays Rheastrasza's Gift once its summoner is seated (the Hillsbrad camera base: rider wait, seat changes, flights, the
// set-down by the end spell 87437 at the bushes). Sourced (comments 2010-11-30 [+19], 2011-07-30 [+8]; wiki 27858 / 27898 /
// 27930 notes; BT 46974-46983 and their emotes; the RG spells): Rhea walks into the cave and leaves her note ("I'll just leave
// this right here."), "Now to get the egg...", takes the egg at the back ("How's my little baby doing?", then Hold Egg 87457),
// walks back towards the exit and sees Deathwing landed at the entrance: "No... it's... it's you! NO!", cowering; the camera
// turns to Deathwing (seat 1); the five-line exchange; Deathwing breathes fire into the cave (87455), turns and flies off; then
// the camera cuts to the player's copy hiding in the bushes (seat 2) and the quest completes.
// Ours (MoP's, user-tested there 2026-11-18): the camera's flights, the walking stops, the timings, Rhea's end (87462 and
// lying down), Deathwing's way off, the egg pick-up emote.
//  t+0 the camera flies up to the cave; Rhea appears in the mouth, the egg lies at the back. t+5.5 Rhea walks in. t+16 the note.
//  t+18.5 to the egg; t+20.5 the egg; t+22.5 she takes it; t+23.5 back towards the exit, Deathwing lands at the entrance.
//  t+26.5 "it's you"; t+28 seat 1; t+29 / 32.5 Deathwing, the camera cranes out of the tunnel; t+35 Rhea; t+37.5 / 39 Deathwing
//  yells; t+40.5 and t+43.5 the breath, t+42.5 Rhea falls; t+46.5 Deathwing flies off; t+48.5 the camera flies down to the
//  bushes; t+54 seat 2; t+57 the end.
// The quest is credited on every way out: the scene's end here; leaving the seat, death, never being seated or the camera
// gone through the end spell or the death that take the master aura off (spell_badlands_rg_master_force_phase), a teleport away
// (any teleport takes the rider off the seat first: the end spell then credits but does not bring him back,
// spell_badlands_rg_cancel_phase_and_teleport) and a logout at the next login (player_badlands_rheas_gift). Abandoning the quest
// during the scene ends it without credit.
struct npc_badlands_rg_camera : public npc_hillsbrad_scene_camera
{
    // No quest id for the base: the Gift has one per faction and a kill-credit objective, credited here and by the master aura
    explicit npc_badlands_rg_camera(Creature* creature) : npc_hillsbrad_scene_camera(creature, 0, SPELL_RG_CANCEL_PHASE_AND_TELEPORT, 2.5f) { }

    void UpdateAI(uint32 diff) override
    {
        if (!_ended)
            if (Player* player = ObjectAccessor::GetPlayer(*me, _playerGUID))
                if (player->GetQuestStatus(QUEST_RHEAS_GIFT_A) == QUEST_STATUS_NONE && player->GetQuestStatus(QUEST_RHEAS_GIFT_H) == QUEST_STATUS_NONE)
                {
                    // Abandoned during the scene: nothing left to credit; the end spell sets the player down at the bushes
                    _ended = true;
                    Finish();
                    return;
                }

        npc_hillsbrad_scene_camera::UpdateAI(diff);
    }

protected:
    void Start(Player* player) override
    {
        if (Creature* copy = GetActor(FindOwnSummon(player, NPC_RG_MIRROR_IMAGE, RgSearchRange)))
            _copyGUID = copy->GetGUID();

        if (Creature* rhea = SummonActor(NPC_RG_RHEA, RgRheaSpot))
            _rheaGUID = rhea->GetGUID();

        // The egg at the back of the cave (87460's spot): private to the player, shown from 200 yd, gone after 60 s at the latest
        float const o = RgEggSpot.GetOrientation();
        if (GameObject* egg = me->SummonGameObject(GO_RG_DRAGON_EGG, RgEggSpot.GetPositionX(), RgEggSpot.GetPositionY(), RgEggSpot.GetPositionZ(),
            o, 0.0f, 0.0f, std::sin(o / 2.0f), std::cos(o / 2.0f), 60, player->GetGUID()))
        {
            egg->SetVisibilityDistanceOverride(RgActorSightYd);
            _eggGUID = egg->GetGUID();
        }

        me->setActive(true);
        me->SetSpeed(MOVE_RUN, 2.5f);
        me->SetSpeed(MOVE_FLIGHT, 2.5f);
        // Up the hill and in through the cave mouth to 5 yd above the floor at the start of the tunnel (MoP's RgCameraFlyIn)
        FlyCurve(POINT_RG_CAMERA, {
            { -6531.5f, -2398.0f, 300.0f },
            { -6506.0f, -2424.0f, 313.0f },
            { -6484.0f, -2448.5f, 312.5f },
            { -6473.5f, -2461.5f, 310.5f } }, 6.0f);

        _events.ScheduleEvent(EVENT_RG_RHEA_WALKS_IN, 5500ms);
        _events.ScheduleEvent(EVENT_RG_NOTE, 16s);
        _events.ScheduleEvent(EVENT_RG_TO_THE_EGG, 18500ms);
        _events.ScheduleEvent(EVENT_RG_LITTLE_BABY, 20500ms);
        _events.ScheduleEvent(EVENT_RG_PICKS_UP_THE_EGG, 22500ms);
        _events.ScheduleEvent(EVENT_RG_WALKS_OUT, 23500ms);
        _events.ScheduleEvent(EVENT_RG_ITS_YOU, 26500ms);
        _events.ScheduleEvent(EVENT_RG_SHOT_DEATHWING, 28s);
        _events.ScheduleEvent(EVENT_RG_WHELP, 29s);
        _events.ScheduleEvent(EVENT_RG_READY_TO_DIE, 32500ms);
        _events.ScheduleEvent(EVENT_RG_SHOW_MERCY, 35s);
        _events.ScheduleEvent(EVENT_RG_MERCY, 37500ms);
        _events.ScheduleEvent(EVENT_RG_NO_MERCY, 39s);
        _events.ScheduleEvent(EVENT_RG_BREATH, 40500ms);
        _events.ScheduleEvent(EVENT_RG_RHEA_FALLS, 42500ms);
        _events.ScheduleEvent(EVENT_RG_BREATH_AGAIN, 43500ms);
        _events.ScheduleEvent(EVENT_RG_FLIES_OFF, 46500ms);
        _events.ScheduleEvent(EVENT_RG_CAMERA_OUT, 48500ms);
        _events.ScheduleEvent(EVENT_RG_SHOT_HIDING_PLACE, 54s);
        _events.ScheduleEvent(EVENT_RG_END, 57s);
    }

    void SceneEvent(uint32 eventId, Player* player) override
    {
        Creature* rhea = GetActor(_rheaGUID);
        Creature* deathwing = GetActor(_deathwingGUID);

        switch (eventId)
        {
            case EVENT_RG_RHEA_WALKS_IN:
                RheaWalksTo(rhea, RgRheaNoteStop);
                break;
            case EVENT_RG_NOTE:
                // The note she leaves is the static Rhea's Final Note, 0.4 yd from 87456's spot: Devastation's ender, in view all
                // scene long (a summoned second note beside it would show two); she puts hers down there (emote 432)
                if (rhea)
                {
                    rhea->SetFacingTo(rhea->GetAngle(RgStaticNoteSpot.GetPositionX(), RgStaticNoteSpot.GetPositionY()));
                    SceneTalk(rhea, TALK_RG_RHEA_LEAVE_THIS);
                }
                break;
            case EVENT_RG_TO_THE_EGG:
                if (rhea)
                    SceneTalk(rhea, TALK_RG_RHEA_GET_THE_EGG);
                RheaWalksTo(rhea, RgRheaEggStop);
                break;
            case EVENT_RG_LITTLE_BABY:
                if (rhea)
                {
                    rhea->SetFacingTo(rhea->GetAngle(RgEggSpot.GetPositionX(), RgEggSpot.GetPositionY()));
                    SceneTalk(rhea, TALK_RG_RHEA_LITTLE_BABY);
                }
                break;
            case EVENT_RG_PICKS_UP_THE_EGG:
                // She lifts the egg (ours: the use emote) and carries it (Hold Egg)
                RemoveEgg();
                if (rhea)
                {
                    rhea->HandleEmoteCommand(EMOTE_ONESHOT_USE_STANDING);
                    rhea->CastSpell(rhea, SPELL_RG_HOLD_EGG, true);
                }
                break;
            case EVENT_RG_WALKS_OUT:
                RheaWalksTo(rhea, RgRheaSeesDeathwing);
                // Deathwing lands at the entrance, behind the camera
                if (Creature* summoned = SummonActor(NPC_RG_DEATHWING, RgDeathwingSpot))
                {
                    _deathwingGUID = summoned->GetGUID();
                    summoned->CastSpell(summoned, SPELL_RG_DEATHWING_FLYSITGROUND, true);
                }
                break;
            case EVENT_RG_ITS_YOU:
                if (rhea)
                {
                    if (deathwing)
                        rhea->SetFacingToObject(deathwing);
                    SceneTalk(rhea, TALK_RG_RHEA_ITS_YOU);
                    rhea->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_STATE_COWER);
                }
                break;
            case EVENT_RG_SHOT_DEATHWING:
                Aim(deathwing);
                ChangeRiderSeat(player, RG_SEAT_DEATHWING);
                break;
            case EVENT_RG_WHELP:
                if (deathwing)
                    SceneTalk(deathwing, TALK_RG_DEATHWING_WHELP);
                // Out of his breath's way, seat 1 still on him: under the tunnel roof's edge, up the open cut in front of his
                // head and over the hill to 28 yd above the hillside south-west of the entrance (MoP's RgCameraCrane)
                me->SetSpeed(MOVE_RUN, 1.5f);
                me->SetSpeed(MOVE_FLIGHT, 1.5f);
                FlyCurve(POINT_RG_CAMERA, {
                    { -6475.0f, -2458.0f, 311.5f },
                    { -6475.5f, -2456.0f, 313.0f },
                    { -6475.5f, -2456.0f, 320.0f },
                    { -6475.5f, -2456.0f, 327.0f },
                    { -6478.0f, -2459.0f, 332.0f },
                    { -6484.0f, -2466.0f, 335.0f },
                    { -6496.0f, -2475.0f, 337.0f },
                    { -6522.0f, -2488.0f, 343.0f } }, 3.0f);
                break;
            case EVENT_RG_READY_TO_DIE:
                if (deathwing)
                    SceneTalk(deathwing, TALK_RG_DEATHWING_READY);
                break;
            case EVENT_RG_SHOW_MERCY:
                if (rhea)
                    SceneTalk(rhea, TALK_RG_RHEA_MERCY);
                break;
            case EVENT_RG_MERCY:
                if (deathwing)
                    SceneTalk(deathwing, TALK_RG_DEATHWING_MERCY);
                break;
            case EVENT_RG_NO_MERCY:
                if (deathwing)
                    SceneTalk(deathwing, TALK_RG_DEATHWING_NO_MERCY);
                break;
            case EVENT_RG_BREATH:
            case EVENT_RG_BREATH_AGAIN:
                if (deathwing)
                    deathwing->CastSpell(deathwing, SPELL_RG_FLAME_BREATH, true);
                break;
            case EVENT_RG_RHEA_FALLS:
                if (rhea)
                {
                    rhea->SetUInt32Value(UNIT_FIELD_EMOTE_STATE, EMOTE_ONESHOT_NONE);
                    rhea->RemoveAurasDueToSpell(SPELL_RG_HOLD_EGG);
                    rhea->CastSpell(rhea, SPELL_RG_EMOTE_STATE_FALL, true);
                    rhea->SetStandState(UNIT_STAND_STATE_DEAD);
                }
                break;
            case EVENT_RG_FLIES_OFF:
                if (deathwing)
                {
                    deathwing->InterruptNonMeleeSpells(false);
                    deathwing->RemoveAurasDueToSpell(SPELL_RG_DEATHWING_FLYSITGROUND);
                    // Flying for the client too: KeepAloft gives him a flight movement of his own (without it
                    // Creature::UpdateMovementFlags takes the flight off again on his next update) and turns gravity off, which
                    // sets the Fly animation tier (Unit::SetDisableGravity), so he lifts off with FlyRun / FlyStand instead of
                    // walking through the air. MoP's means (flags_extra 0x200) is CREATURE_FLAG_EXTRA_PERSONAL_LOOT in Legion
                    KeepAloft(deathwing);
                    deathwing->SetAnimTier(AnimTier::Fly);
                    deathwing->SetSpeed(MOVE_RUN, 2.5f);
                    deathwing->SetSpeed(MOVE_FLIGHT, 2.5f);
                    std::vector<G3D::Vector3> path;
                    path.emplace_back(deathwing->GetPositionX(), deathwing->GetPositionY(), deathwing->GetPositionZ());
                    for (Position const& point : RgDeathwingFlyOff)
                        path.emplace_back(point.GetPositionX(), point.GetPositionY(), point.GetPositionZ());
                    deathwing->GetMotionMaster()->Clear();
                    deathwing->GetMotionMaster()->MoveSmoothFlyPath(POINT_RG_FLY_OFF, path.data(), path.size());
                }
                break;
            case EVENT_RG_CAMERA_OUT:
                // Once he is well up and away: north down the slope, below and behind him, to 4.8 yd above the bushes, 11 yd from
                // the copy (MoP's RgCameraFlyOut)
                me->SetSpeed(MOVE_RUN, 3.0f);
                me->SetSpeed(MOVE_FLIGHT, 3.0f);
                FlyCurve(POINT_RG_CAMERA, {
                    { -6510.0f, -2460.0f, 322.0f },
                    { -6515.0f, -2430.0f, 305.0f },
                    { -6527.0f, -2396.0f, 299.0f } }, 6.0f);
                break;
            case EVENT_RG_SHOT_HIDING_PLACE:
                Aim(GetActor(_copyGUID));
                ChangeRiderSeat(player, RG_SEAT_HIDING_PLACE);
                break;
            case EVENT_RG_END:
                _ended = true;
                CreditRheasGift(player);
                RemoveEgg();
                Finish();
                break;
            default:
                break;
        }
    }

private:
    void RheaWalksTo(Creature* rhea, Position const& stop)
    {
        if (!rhea)
            return;

        rhea->SetWalk(true);
        rhea->SetSpeed(MOVE_WALK, 1.8f);
        rhea->GetMotionMaster()->Clear();
        rhea->GetMotionMaster()->MovePoint(POINT_RG_WALK, stop);
    }

    // Seats 1 and 2 (CameraModes 91 / 94) look at the camera's channel object (7.3.5: UNIT_DYNAMIC_FIELD_CHANNEL_OBJECTS); no
    // channel spell, so no beam is drawn from the eye to the subject (MoP's 87444 drew a blue one)
    void Aim(Unit* target)
    {
        me->ClearDynamicValue(UNIT_DYNAMIC_FIELD_CHANNEL_OBJECTS);
        if (target)
            me->AddChannelObject(target->GetGUID());
    }

    void RemoveEgg()
    {
        if (GameObject* egg = ObjectAccessor::GetGameObject(*me, _eggGUID))
            egg->Delete();
        _eggGUID.Clear();
    }

    ObjectGuid _rheaGUID;
    ObjectGuid _deathwingGUID;
    ObjectGuid _copyGUID;
    ObjectGuid _eggGUID;
    bool _ended = false;
};

// 27858 / 27898 - Rheastrasza's Gift: the start, the logout and the login. Legion has no QuestScript: the start comes from
// PlayerScript::OnQuestAccept, called at the end of Player::AddQuestAndCheckCompletion for every quest giver (creature, item,
// object, a player's share; Player.cpp:19206), a moment later, outside the quest code that took it.
// A player who logs out during the scene is saved, with the quest in progress, somewhere on the camera's way between the bushes
// and the cave, up to 50 yd above the hill: OnLogout (map thread, after the save, still seated or holding the master aura)
// remembers him for the Hillsbrad set-down (zone_hillsbrad_scene: OnLoadFromDB relocates him to the bushes before he enters the
// map). OnLogin removes the saved master aura (Aura::CanBeSaved keeps a plain phase aura; Legion has no
// spell_custom_attribute) and completes the quest of a living player near the camera spot (ours, as MoP).
// A player teleported to another map during the scene is normally done by the end spell (effect 0 only, see 87437's script);
// should the master aura still be on him on arrival (the end spell failed), it is removed then, which credits the quest.
class player_badlands_rheas_gift : public PlayerScript
{
public:
    player_badlands_rheas_gift() : PlayerScript("player_badlands_rheas_gift") { }

    void OnQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() != QUEST_RHEAS_GIFT_A && quest->GetQuestId() != QUEST_RHEAS_GIFT_H)
            return;

        player->AddDelayedEvent(1, [player]()
        {
            StartRheasGift(player);
        });
    }

    void OnLogout(Player* player) override
    {
        uint32 questId = HeldRheasGift(player);
        if (!questId)
            return;

        Unit* base = player->GetVehicleBase();
        if ((base && base->GetEntry() == NPC_RG_CAMERA) || player->HasAura(SPELL_RG_MASTER_FORCE_PHASE))
            RememberSetDown(player, questId, WorldLocation(0, RgHidingPlace.GetPositionX(), RgHidingPlace.GetPositionY(),
                RgHidingPlace.GetPositionZ(), RgHidingPlace.GetOrientation()));
    }

    void OnLogin(Player* player) override
    {
        player->AddDelayedEvent(1, [player]()
        {
            if (!player->IsInWorld() || player->GetVehicle())
                return;

            player->RemoveAurasDueToSpell(SPELL_RG_MASTER_FORCE_PHASE);

            if (player->GetMapId() == 0 && player->IsAlive()
                && player->GetExactDist2d(RgCameraSpot.GetPositionX(), RgCameraSpot.GetPositionY()) <= RgLoginRangeYd)
                CreditRheasGift(player);
        });
    }

    void OnMapChanged(Player* player) override
    {
        if (!player->HasAura(SPELL_RG_MASTER_FORCE_PHASE))
            return;

        player->AddDelayedEvent(500, [player]()
        {
            if (player->IsInWorld() && !player->GetVehicle() && FindOwnSummon(player, NPC_RG_CAMERA, RgSearchRange).IsEmpty())
                player->RemoveAurasDueToSpell(SPELL_RG_MASTER_FORCE_PHASE);
        });
    }
};

// 87437 - RG: Cancel Phase and Teleport (the scene's end spell, cast by the Hillsbrad base's Finish 300 ms after the rider is off
// the camera, wherever he is by then)
// Effect 0 (remove 87436: the rider shown again, the quest credited) always; effect 1 (teleport to the bushes, 7.3.5
// TELEPORT_L by spell_target_position on map 0) only for a living player on map 0 within 300 yd of the bushes. Any teleport
// takes the rider off the seat first (Player::SafeTeleport -> ExitVehicle), so without this a GM .tele / .summon, a summon or a
// scripted teleport during the scene would bring him back to the Clutch hill, from another map too. MoP guarded the same with
// its 300 yd check. Nothing else casts 87437.
class spell_badlands_rg_cancel_phase_and_teleport : public SpellScript
{
    PrepareSpellScript(spell_badlands_rg_cancel_phase_and_teleport);

    void HandleTeleport(SpellEffIndex effIndex)
    {
        Unit* target = GetHitUnit();
        if (!target || !target->IsAlive() || target->GetMapId() != 0 || target->GetExactDist(&RgHidingPlace) > RgSetDownRangeYd)
            PreventHitDefaultEffect(effIndex);
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_badlands_rg_cancel_phase_and_teleport::HandleTeleport, EFFECT_1, SPELL_EFFECT_TELEPORT_L);
    }
};

// 87439 - RG: Mirror Image Aura
// The player's copy takes the player's looks (effect 0, CLONE_CASTER; its misc 3 is ignored by HandleAuraCloneCaster) and
// weapons: effects 1 and 2 are script effects whose values are Copy Weapon 41055 and Copy Off-hand Weapon 45206, which the
// player casts on the copy. The conditions name only the entry (TARGET_UNIT_NEARBY_ENTRY); the target is the caster's own copy,
// never another player's standing on the same spot.
class spell_badlands_rg_mirror_image : public SpellScript
{
    PrepareSpellScript(spell_badlands_rg_mirror_image);

    void SelectOwnCopy(WorldObject*& target)
    {
        target = nullptr;
        if (Player* player = GetCaster()->ToPlayer())
            if (Creature* own = ObjectAccessor::GetCreature(*player, FindOwnSummon(player, NPC_RG_MIRROR_IMAGE, 40.0f)))
                target = own;
    }

    void HandleCopyWeapon(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);
        if (Unit* target = GetHitUnit())
            GetCaster()->CastSpell(target, uint32(GetEffectValue()), true);
    }

    void Register() override
    {
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_badlands_rg_mirror_image::SelectOwnCopy, EFFECT_0, TARGET_UNIT_NEARBY_ENTRY);
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_badlands_rg_mirror_image::SelectOwnCopy, EFFECT_1, TARGET_UNIT_NEARBY_ENTRY);
        OnObjectTargetSelect += SpellObjectTargetSelectFn(spell_badlands_rg_mirror_image::SelectOwnCopy, EFFECT_2, TARGET_UNIT_NEARBY_ENTRY);
        OnEffectHitTarget += SpellEffectFn(spell_badlands_rg_mirror_image::HandleCopyWeapon, EFFECT_1, SPELL_EFFECT_SCRIPT_EFFECT);
        OnEffectHitTarget += SpellEffectFn(spell_badlands_rg_mirror_image::HandleCopyWeapon, EFFECT_2, SPELL_EFFECT_SCRIPT_EFFECT);
    }
};

// 87436 - RG: Master Force Phase/Invis
// The scene's master aura: phase 307 (which no spawn uses) and the camera's summon; the "Invis" half is not in the data. The
// player rides the camera, a personal summon nobody else's client knows, so to everyone else the rider would hang in the air or
// fly about on nothing; the player's own copy (also personal) stands in the bushes for him. While the aura lasts the rider is
// hidden from everyone else the server-side way, as a GM is (as spell_hillsbrad_scene_camera_ride), which leaves the rider's own
// sight alone. Ours: another player on the hill sees him vanish when he takes the Gift and reappear at the bushes 6 yd away.
// Every way the scene ends takes the aura off (the end spell 87437, death, the map change and login hooks), so its removal is
// also the quest's credit for every exit the camera does not see itself (leaving the seat, dying, never being seated): the
// quest still in progress, the player still playing. A removal during the logout is skipped (the login credits) and so is the
// start's clearing of a leftover aura.
class spell_badlands_rg_master_force_phase : public AuraScript
{
    PrepareAuraScript(spell_badlands_rg_master_force_phase);

    void AfterApply(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player || !player->IsVisible())
            return;

        _hidden = true;
        player->SetVisible(false);
    }

    void AfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetTarget()->ToPlayer();
        if (!player)
            return;

        if (_hidden)
        {
            _hidden = false;
            player->SetVisible(true);
        }

        if (RgClearingLeftover || !player->IsInWorld() || !player->GetSession() || player->GetSession()->PlayerLogout())
            return;

        CreditRheasGift(player);
    }

    void Register() override
    {
        AfterEffectApply += AuraEffectApplyFn(spell_badlands_rg_master_force_phase::AfterApply, EFFECT_0, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
        AfterEffectRemove += AuraEffectRemoveFn(spell_badlands_rg_master_force_phase::AfterRemove, EFFECT_0, SPELL_AURA_PHASE, AURA_EFFECT_HANDLE_REAL);
    }

    bool _hidden = false;
};

void AddSC_badlands_rhea()
{
    RegisterCreatureAI(npc_badlands_nyxondra);
    RegisterCreatureAI(npc_badlands_rhea);
    RegisterCreatureAI(npc_badlands_rg_actor);
    RegisterCreatureAI(npc_badlands_rg_camera);
    new player_badlands_rheas_gift();
    RegisterSpellScript(spell_badlands_rg_cancel_phase_and_teleport);
    RegisterSpellScript(spell_badlands_rg_mirror_image);
    RegisterAuraScript(spell_badlands_rg_master_force_phase);
}
