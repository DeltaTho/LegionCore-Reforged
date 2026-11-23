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

// Badlands: the Titans (Dustwind Dig, the Trove of the Watchers, the golems and the excavation boards).

/* Tomb of the Watchers (area 5526): The Warden's Game (27693 / 27885) and The Sentinel's Game (27709 / 27886).
   Ported from MoP 5.4.8 510ab47b (play-tested there), translated to Legion's runtime.

   Both boards are laid out when the Game is accepted at its slab (auto-accepted at the Pawn hand-in there), are seen only by
   the player who placed the statue (the wiki: "visible only to the player") and last 20 minutes (the summon spells' duration).
   Solving one completes the quest, handed in from the log.

   The Warden's Game. Sourced: 86343 Summon Controller (46339 on the stone slab, spell_target_position) with its 20-minute
   marker aura on the player, 86368 Teleport Effect, 86394 Despawn All Summons (feign death: the statues fall); eight jade
   statues 46344 round an empty centre, all facing out; clicking any statue makes it jump to the empty square, any distance,
   keeping its facing; solved when all face the centre, i.e. each stands on the square opposite its start (comments; 12
   clicks). Ours: the 2.4 yd squares, the statues summoned directly by the controller at the squares (86342 is the DB2's
   summon; same entry).

   The Sentinel's Game. Sourced: 86429 Summon Start Pawn (the red statue 46397 on the marble slab, facing 4.71, with the
   marker aura), the nine stone statues 46395 and the red statue 46398 in the far alcove at the points of 86431 / 86546-86553 /
   86430, 86432 Beam, 86555 Despawn All Summons; every statue, the placed one too, turns through three facings on a click; a
   statue under the beam passes it on in its own facing; one statue is never used and it is the first one the beam touches;
   when the beam reaches the alcove statue, all fall over (comments, wiki). Ours (MoP's, internal notes titans.md
   9.1 on the MoP side, checked by brute force over all 3^10 boards there): the facings, one path S-P3-P2-P9-P8-P5-P4-P7-P6-C,
   13 clicks, every click a clockwise turn; the beam drawn as 86432's channel from each statue to the next.

   Ours for both: the slab starts the board on quest accept and offers "Place the statue down on the slab." (BroadcastText
   47074) while the Game is in the log and no board is out (after a logout, the 20-minute expiry or leaving the tomb). The
   board ends on abandon, on the owner's logout or map change, at the expiry, when a new board of the same player replaces it,
   and falls over when the quest is completed some other way (a GM command).

   Legion runtime (dossier C E-1 on the Legion side):
   - Seen by the owner only: the marker spells' SummonProperties 2841 has the personal flag 0x10, so the board's master is in
     its summoner's personal visibility list (Map::SummonCreature); the master summons every other piece with the owner's guid
     as viewerGuid. A summon spell cast by a personal creature would be seen by nobody, so the pieces are not spell summons.
   - SummonProperties 2841 is Control 1 (ally): Spell::EffectSummonType gives the master the player as owner and the player's
     faction. The pieces summoned by the script keep their template faction (35 by this section's SQL; UWOW had 2401, an
     Alliance player faction, hostile to Horde owners).
   - CreatureAI has no Unsummoned hook: the master polls its owner and quest every second, and every piece polls its master.
     A player's plain summons outlive his logout here, so the owner-gone check ends the board.
   - The marker aura is never saved (every SPELL_EFFECT_SUMMON spell is SPELL_ATTR0_CU_CANT_BE_SAVED_IN_DB, SpellMgr.cpp), so
     after a relog the slab's restart option (no marker) shows at once.
   - The clicks: Unit::HandleSpellClick calls CreatureAI::OnSpellClick(clicker) with or without npc_spellclick_spells rows;
     the script sets UNIT_NPC_FLAG_SPELLCLICK on its own pieces (no row: Player::canSeeSpellClickOn shows the flag).
   - A locked slab (lock 43) is clicked through EffectOpenLock -> GameObjectAI::GossipHello(player, true); unlocked it goes
     GameObject::Use -> GameObjectAI::GossipUse. Both fix the marker before the menu and its conditions are built.
   - The beam: 7.3.5 channel fields (UNIT_FIELD_CHANNEL_SPELL, its SpellXSpellVisual and the channel object list). */

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "ScriptedGossip.h"
#include "GameObject.h"
#include "GameObjectAI.h"
#include "GossipDef.h"
#include "MotionMaster.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "PlayerDefines.h"
#include "SpellAuras.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "TemporarySummon.h"
#include "Timer.h"
#include <algorithm>
#include <cmath>
#include <initializer_list>
#include <utility>
#include <vector>

enum BadlandsTitanGames
{
    QUEST_WARDENS_GAME_A            = 27693,
    QUEST_WARDENS_GAME_H            = 27885,
    QUEST_SENTINELS_GAME_A          = 27709,
    QUEST_SENTINELS_GAME_H          = 27886,

    NPC_WARDENS_GAME_CONTROLLER     = 46339,
    NPC_WARDENS_PAWN                = 46344,
    NPC_SENTINELS_PAWN              = 46395,
    NPC_SENTINELS_START_PAWN        = 46397,
    NPC_SENTINELS_COMPLETE_PAWN     = 46398,

    GO_STONE_SLAB                   = 206335,
    GO_MARBLE_SLAB                  = 206336,

    SPELL_WARDENS_SUMMON_CONTROLLER = 86343,
    SPELL_WARDENS_TELEPORT_EFFECT   = 86368,
    SPELL_WARDENS_DESPAWN_ALL       = 86394,
    SPELL_SENTINELS_SUMMON_START    = 86429,
    SPELL_SENTINELS_BEAM            = 86432,
    SPELL_SENTINELS_DESPAWN_ALL     = 86555,

    GOSSIP_MENU_MARBLE_SLAB         = 12171,
    GOSSIP_MENU_STONE_SLAB          = 12172,
};

uint32 const GameDurationMs     = 20 * MINUTE * IN_MILLISECONDS;   // 86343 / 86429 and every game summon: 1200000 ms
uint32 const GameFallMs         = 3000;                            // 86394 / 86555 feign death
uint32 const GameCheckMs        = 1000;
float const GameBoardSearchRange = 150.0f;

// Where the board masters stand when the summon spell cannot be cast (spell_target_position of 86343 / 86429)
Position const WardensControllerPos = { -6964.45f, -3445.20f, 201.065f, 3.11646f };
Position const SentinelsStartPos    = { -6895.69f, -3375.16f, 202.281f, 4.71162f };

struct TitanGame
{
    uint32 questA;
    uint32 questH;
    uint32 creditEntry;     // the objective's creature (KilledMonsterCredit)
    uint32 boardEntry;      // the board's master, summoned by the marker spell
    uint32 markerSpell;     // summons the master and marks the player for 20 minutes
    uint32 fallSpell;
    Position const* fallbackPos;
};

TitanGame const WardensGame   = { QUEST_WARDENS_GAME_A,   QUEST_WARDENS_GAME_H,   NPC_WARDENS_GAME_CONTROLLER, NPC_WARDENS_GAME_CONTROLLER,
                                  SPELL_WARDENS_SUMMON_CONTROLLER, SPELL_WARDENS_DESPAWN_ALL,   &WardensControllerPos };
TitanGame const SentinelsGame = { QUEST_SENTINELS_GAME_A, QUEST_SENTINELS_GAME_H, NPC_SENTINELS_COMPLETE_PAWN, NPC_SENTINELS_START_PAWN,
                                  SPELL_SENTINELS_SUMMON_START,    SPELL_SENTINELS_DESPAWN_ALL, &SentinelsStartPos };

static bool HasGameIncomplete(Player* player, TitanGame const& game)
{
    return player->GetQuestStatus(game.questA) == QUEST_STATUS_INCOMPLETE || player->GetQuestStatus(game.questH) == QUEST_STATUS_INCOMPLETE;
}

static bool HasGameDone(Player* player, TitanGame const& game)
{
    for (uint32 questId : { game.questA, game.questH })
    {
        QuestStatus status = player->GetQuestStatus(questId);
        if (status == QUEST_STATUS_COMPLETE || status == QUEST_STATUS_REWARDED)
            return true;
    }
    return false;
}

// The board's master: the Warden's controller, the Sentinel's start statue. It owns the other pieces and every end path.
struct npc_badlands_titan_board : public ScriptedAI
{
    npc_badlands_titan_board(Creature* creature, TitanGame const& game) : ScriptedAI(creature), _game(game) { }

    virtual void SetupBoard() = 0;
    virtual void PieceClicked(Creature* piece, Player* clicker) = 0;
    virtual void BeforeFall() { }

    void IsSummonedBy(Unit* summoner) override
    {
        Player* player = summoner->ToPlayer();
        if (!player)
        {
            _ended = true;
            me->DespawnOrUnsummon();
            return;
        }

        _ownerGUID = player->GetGUID();
        _startTime = getMSTime();
        me->SetReactState(REACT_PASSIVE);
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, 0);
        // Ours (dossier C U-2): the summon spells require the tomb (area group 2778 = 5526), and TempSummon::CheckLocation
        // unsummons the master 2 s after it finds itself outside it, without any end path. Should the slab's point compute to
        // another area in Legion's map data, every board would vanish at once; the board ends with its owner instead (UpdateAI).
        if (TempSummon* summon = me->ToTempSummon())
            summon->SetRequiredAreas(0);
        SetupBoard();
        TC_LOG_DEBUG("scripts", "Badlands titans: board %u laid out for %s", me->GetEntry(), player->GetName());
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_done || _ended || _ownerGUID.IsEmpty())
            return;

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = GameCheckMs;

        // The owner logged out, changed map or left the board far behind (his summons stay on the map in Legion). A dead owner
        // keeps his board while he is in the Badlands: the nearest graveyard (Badlands South, about 205 yd from the Sentinel's
        // start, 149 yd from the Warden's controller) is outside the range, and the board survives a death on MoP (test sheet)
        Player* owner = ObjectAccessor::GetPlayer(*me, _ownerGUID);
        bool const ownerDead = owner && (!owner->IsAlive() || owner->HasFlag(PLAYER_FIELD_PLAYER_FLAGS, PLAYER_FLAGS_GHOST));
        if (!owner || !owner->IsInMap(me) || (ownerDead ? owner->GetZoneId() != me->GetZoneId() : !owner->IsWithinDistInMap(me, GameBoardSearchRange)))
        {
            Abort();
            return;
        }

        if (HasGameIncomplete(owner, _game))
            return;

        // Completed some other way (a GM command): the statues fall as if solved here. Abandoned: gone at once.
        if (HasGameDone(owner, _game))
            Fall();
        else
            Abort();
    }

    // Ends the board now (abandon, replaced by a new board, owner gone)
    void Abort()
    {
        End();
        me->DespawnOrUnsummon();
    }

    ObjectGuid const& GetOwnerGUID() const { return _ownerGUID; }
    bool IsPlaying() const { return !_done && !_ended; }

    // The marker means "a board is out" for the slab's restart option, but its required area (the tomb, area 5526) can strip it
    // when the player walks out, and a death can strip it too. The slab puts it back, for the board's remaining time, when the
    // player comes back to a board that is still out (go_badlands_titan_slab).
    void RestoreMarker(Player* player)
    {
        if (!IsPlaying() || !IsOwner(player) || player->HasAura(_game.markerSpell))
            return;
        uint32 age = GetMSTimeDiffToNow(_startTime);
        if (age + 1000 >= GameDurationMs)
            return;
        if (Aura* marker = player->AddAura(_game.markerSpell, player))
        {
            marker->SetMaxDuration(int32(GameDurationMs - age));
            marker->SetDuration(int32(GameDurationMs - age));
            _markerRemoved = false;
        }
    }

protected:
    Player* GetBoardOwner() const { return ObjectAccessor::GetPlayer(*me, _ownerGUID); }
    bool IsOwner(Player* player) const { return player && player->GetGUID() == _ownerGUID; }

    // A piece of this board, seen by the owner only, living as long as the board
    TempSummon* SummonPiece(uint32 entry, Position const& pos)
    {
        uint32 age = GetMSTimeDiffToNow(_startTime);
        uint32 life = age < GameDurationMs ? GameDurationMs - age : 1000;
        TempSummon* piece = me->SummonCreature(entry, pos, TEMPSUMMON_TIMED_DESPAWN, life, 0, _ownerGUID);
        if (piece)
            _pieces.push_back(piece->GetGUID());
        else
            TC_LOG_ERROR("scripts", "Badlands titans: board %u could not summon piece %u", me->GetEntry(), entry);
        return piece;
    }

    void Solved()
    {
        if (!IsPlaying())
            return;

        if (Player* owner = GetBoardOwner())
            if (HasGameIncomplete(owner, _game))
                owner->KilledMonsterCredit(_game.creditEntry);
        Fall();
    }

    // "The jade statue becomes one again" / "The red statue falls over"
    void Fall()
    {
        if (!IsPlaying())
            return;
        _done = true;

        RemoveMarker();
        BeforeFall();
        PlayEnd();
    }

    // Every piece feigns death (the despawn spell's aura), then all go. The Warden's board merges instead.
    virtual void PlayEnd()
    {
        for (ObjectGuid const& guid : _pieces)
            if (Creature* piece = ObjectAccessor::GetCreature(*me, guid))
            {
                me->AddAura(_game.fallSpell, piece);
                piece->DespawnOrUnsummon(GameFallMs);
            }
        if (FallsItself())
            me->AddAura(_game.fallSpell, me);
        me->DespawnOrUnsummon(GameFallMs + 200);
    }

    virtual bool FallsItself() const { return false; }

private:
    void End()
    {
        if (_ended)
            return;
        _ended = true;

        for (ObjectGuid const& guid : _pieces)
            if (Creature* piece = ObjectAccessor::GetCreature(*me, guid))
                piece->DespawnOrUnsummon();
        _pieces.clear();
        RemoveMarker();
    }

    // Not touched while the player is being removed from the world: it is not saved anyway
    void RemoveMarker()
    {
        if (_markerRemoved)
            return;
        _markerRemoved = true;

        if (Player* owner = GetBoardOwner())
            if (owner->IsInWorld() && !owner->IsDuringRemoveFromWorld())
                owner->RemoveAurasDueToSpell(_game.markerSpell);
    }

    TitanGame const& _game;
    ObjectGuid _ownerGUID;
    GuidVector _pieces;
    uint32 _checkTimer = GameCheckMs;
    uint32 _startTime = 0;
    bool _done = false;
    bool _ended = false;
    bool _markerRemoved = false;
};

static npc_badlands_titan_board* BoardAI(Creature* master)
{
    if (!master || !master->IsAIEnabled)
        return nullptr;
    return dynamic_cast<npc_badlands_titan_board*>(master->AI());
}

// The board of this player (its master is his and still playing), if one is out near him
static Creature* FindBoardOf(Player* player, uint32 boardEntry)
{
    std::list<Creature*> masters;
    player->GetCreatureListWithEntryInGrid(masters, boardEntry, GameBoardSearchRange);
    for (Creature* master : masters)
    {
        if (!master->IsAlive() || !master->IsInWorld())
            continue;
        if (npc_badlands_titan_board* ai = BoardAI(master))
            if (ai->IsPlaying() && ai->GetOwnerGUID() == player->GetGUID())
                return master;
    }
    return nullptr;
}

// 46344 Warden's Pawn, 46395 Sentinel's Pawn (stone), 46398 Sentinel's Pawn (alcove): pieces of a board. A click goes to the
// board; a piece whose board is gone goes too.
struct npc_badlands_titan_game_piece : public ScriptedAI
{
    npc_badlands_titan_game_piece(Creature* creature) : ScriptedAI(creature) { }

    void IsSummonedBy(Unit* summoner) override
    {
        _boardGUID = summoner->GetGUID();
        me->SetReactState(REACT_PASSIVE);
        // The alcove statue is not turned; the others are clicked (no npc_spellclick_spells row: the AI takes the click)
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, me->GetEntry() == NPC_SENTINELS_COMPLETE_PAWN ? 0 : UNIT_NPC_FLAG_SPELLCLICK);
    }

    void OnSpellClick(Unit* clicker) override
    {
        Player* player = clicker->ToPlayer();
        if (!player)
            return;

        if (npc_badlands_titan_board* ai = BoardAI(ObjectAccessor::GetCreature(*me, _boardGUID)))
            ai->PieceClicked(me, player);
    }

    void AttackStart(Unit* /*who*/) override { }
    void MoveInLineOfSight(Unit* /*who*/) override { }
    void EnterEvadeMode() override { }

    void UpdateAI(uint32 diff) override
    {
        if (_boardGUID.IsEmpty())
            return;

        if (_checkTimer > diff)
        {
            _checkTimer -= diff;
            return;
        }
        _checkTimer = GameCheckMs;

        Creature* board = ObjectAccessor::GetCreature(*me, _boardGUID);
        if (!board || !board->IsAlive() || !board->IsInWorld())
            me->DespawnOrUnsummon();
    }

private:
    ObjectGuid _boardGUID;
    uint32 _checkTimer = GameCheckMs;
};

/* The Warden's Game board: squares 0-8 of a 3x3 board on the stone slab, 4 the centre. Pawn p starts on square p (p != 4)
   facing out, and belongs on square 8 - p, where the same facing points at the centre.
   State: _square[s] = pawn on square s, or -1 (exactly one empty square). Click on pawn p: p moves to the empty square, facing
   kept. Solved: _square[8 - p] == p for every pawn (then the centre is empty). Every arrangement is reachable from every other
   (MoP research: 362880 states, the solution 12 clicks from the start), so no click can leave the board unsolvable. */
enum WardensGameEvents
{
    EVENT_WARDEN_SPLIT_2 = 1,
    EVENT_WARDEN_SPLIT_4,
    EVENT_WARDEN_SPLIT_8,
    EVENT_WARDEN_MERGE_CORNERS,
    EVENT_WARDEN_MERGE_ACROSS,
    EVENT_WARDEN_MERGE_LAST,
    EVENT_WARDEN_MERGED,
};

float const WardenSquareSpacing = 2.4f;      // ours: the slab model is about 7.2 yd across
float const StoneSlabOrientation = 6.23083f; // the stone slab's spawn (Legion guid 5803): the board's rows run along the slab

struct npc_badlands_wardens_game_controller : public npc_badlands_titan_board
{
    npc_badlands_wardens_game_controller(Creature* creature) : npc_badlands_titan_board(creature, WardensGame) { }

    void SetupBoard() override
    {
        me->SetFlag(UNIT_FIELD_FLAGS, UNIT_FLAG_NOT_SELECTABLE);
        _centre = me->GetPosition();

        for (int8 square = 0; square < 9; ++square)
        {
            _square[square] = -1;
            if (square != 4)
            {
                Position pos = SquarePosition(square);
                _pawnFacing[square] = Position::NormalizeOrientation(std::atan2(pos.GetPositionY() - _centre.GetPositionY(), pos.GetPositionX() - _centre.GetPositionX()));
            }
        }

        // "You see the statue split into two, then four, then eight identical statues in a square formation"
        _events.ScheduleEvent(EVENT_WARDEN_SPLIT_2, 500);
        _events.ScheduleEvent(EVENT_WARDEN_SPLIT_4, 1700);
        _events.ScheduleEvent(EVENT_WARDEN_SPLIT_8, 2900);
    }

    void UpdateAI(uint32 diff) override
    {
        _events.Update(diff);
        while (uint32 eventId = _events.ExecuteEvent())
        {
            switch (eventId)
            {
                case EVENT_WARDEN_SPLIT_2: SplitTo({ 1, 7 }); break;
                case EVENT_WARDEN_SPLIT_4: SplitTo({ 3, 5 }); break;
                case EVENT_WARDEN_SPLIT_8: SplitTo({ 0, 2, 6, 8 }); _ready = true; break;
                case EVENT_WARDEN_MERGE_CORNERS: MergeFrom({ 0, 2, 6, 8 }); break;
                case EVENT_WARDEN_MERGE_ACROSS: MergeFrom({ 3, 5 }); break;
                case EVENT_WARDEN_MERGE_LAST: MergeFrom({ 1, 7 }); break;
                case EVENT_WARDEN_MERGED: Merged(); return;
                default: break;
            }
        }

        npc_badlands_titan_board::UpdateAI(diff);
    }

    void PieceClicked(Creature* piece, Player* clicker) override
    {
        if (!IsPlaying() || !_ready || !IsOwner(clicker))
            return;

        int8 pawn = -1;
        for (int8 p = 0; p < 9; ++p)
            if (p != 4 && _pawnGUID[p] == piece->GetGUID())
                pawn = p;

        int8 empty = -1, from = -1;
        for (int8 square = 0; square < 9; ++square)
        {
            if (_square[square] == -1)
                empty = square;
            else if (_square[square] == pawn)
                from = square;
        }
        if (pawn < 0 || empty < 0 || from < 0)
            return;

        Position dest = SquarePosition(empty);
        piece->CastSpell(dest.GetPositionX(), dest.GetPositionY(), dest.GetPositionZ(), SPELL_WARDENS_TELEPORT_EFFECT, true);
        piece->NearTeleportTo(dest.GetPositionX(), dest.GetPositionY(), dest.GetPositionZ(), _pawnFacing[pawn]);
        _square[empty] = pawn;
        _square[from] = -1;

        for (int8 p = 0; p < 9; ++p)
            if (p != 4 && _square[8 - p] != p)
                return;

        Solved();
    }

private:
    // Pawns appear on these squares (pawn p starts on square p), each with the jump's visual
    void SplitTo(std::initializer_list<int8> squares)
    {
        if (!IsPlaying())
            return;

        for (int8 square : squares)
        {
            Position pos = SquarePosition(square);
            pos.SetOrientation(_pawnFacing[square]);
            TempSummon* pawn = SummonPiece(NPC_WARDENS_PAWN, pos);
            if (!pawn)
                continue;
            _pawnGUID[square] = pawn->GetGUID();
            _square[square] = square;
            pawn->CastSpell(pos.GetPositionX(), pos.GetPositionY(), pos.GetPositionZ(), SPELL_WARDENS_TELEPORT_EFFECT, true);
        }
    }

    // "The jade statue becomes one again": the reverse of the split, eight -> four -> two -> one on the centre square, which
    // then fades (the despawn spell's aura)
    void PlayEnd() override
    {
        _events.Reset();
        _events.ScheduleEvent(EVENT_WARDEN_MERGE_CORNERS, 600);
        _events.ScheduleEvent(EVENT_WARDEN_MERGE_ACROSS, 1800);
        _events.ScheduleEvent(EVENT_WARDEN_MERGE_LAST, 3000);
        _events.ScheduleEvent(EVENT_WARDEN_MERGED, 3600);
    }

    // The pawns on these squares jump into the centre; all but the last one go there
    void MergeFrom(std::initializer_list<int8> squares)
    {
        bool last = *squares.begin() == 1;
        for (int8 square : squares)
        {
            int8 pawn = _square[square];
            Creature* piece = pawn >= 0 ? ObjectAccessor::GetCreature(*me, _pawnGUID[pawn]) : nullptr;
            if (!piece)
                continue;
            piece->CastSpell(_centre.GetPositionX(), _centre.GetPositionY(), _centre.GetPositionZ(), SPELL_WARDENS_TELEPORT_EFFECT, true);
            piece->NearTeleportTo(_centre.GetPositionX(), _centre.GetPositionY(), _centre.GetPositionZ(), _pawnFacing[pawn]);
            if (last && _lastPawn.IsEmpty())
                _lastPawn = piece->GetGUID();
            else
                piece->DespawnOrUnsummon(300);
        }
    }

    void Merged()
    {
        if (Creature* piece = ObjectAccessor::GetCreature(*me, _lastPawn))
        {
            me->AddAura(SPELL_WARDENS_DESPAWN_ALL, piece);
            piece->DespawnOrUnsummon(1500);
        }
        me->DespawnOrUnsummon(1700);
    }

    Position SquarePosition(int8 square) const
    {
        float row = float(square / 3 - 1), col = float(square % 3 - 1);
        float c = std::cos(StoneSlabOrientation), s = std::sin(StoneSlabOrientation);
        // row along the slab's facing, column to its left
        float dx = WardenSquareSpacing * (row * c - col * s);
        float dy = WardenSquareSpacing * (row * s + col * c);
        return { _centre.GetPositionX() + dx, _centre.GetPositionY() + dy, _centre.GetPositionZ(), 0.0f };
    }

    EventMap _events;
    Position _centre;
    int8 _square[9] = { };
    ObjectGuid _pawnGUID[9];
    ObjectGuid _lastPawn;
    float _pawnFacing[9] = { };
    bool _ready = false;
};

/* The Sentinel's Game board: statue 0 = S, the placed red statue (the board's master), 1-9 = P1-P9 (the points of 86431,
   86546-86553), 10 = C, the red statue in the far alcove (86430). Statues 0-9 each have three facings, turned clockwise
   (decreasing orientation) by a click: _facing[s] in 0..2.
   The beam: from S along its facing to the next statue, on from there along that statue's facing, and so on; it stops on a
   facing that hits nothing, on a statue already lit, or on C (solved). SentinelNext holds that geometry worked out once for
   every statue and facing (MoP research, from the same points and facings: only S has two facings that hit a statue (P1, a
   dead end, at the start; P3), every other statue on the path exactly one, P1 none). 13 clicks solve it. */
uint8 const SentinelStatues = 11;
uint8 const SentinelTurnable = 10;
int8 const SentinelComplete = 10;

Position const SentinelPoints[SentinelStatues] =
{
    { -6895.69f, -3375.16f, 202.281f },     // S  86429
    { -6896.56f, -3395.07f, 202.283f },     // P1 86431
    { -6901.71f, -3402.51f, 202.284f },     // P2 86546
    { -6903.38f, -3377.21f, 202.283f },     // P3 86547
    { -6923.67f, -3386.31f, 202.285f },     // P4 86548
    { -6934.82f, -3399.87f, 202.284f },     // P5 86549
    { -6946.33f, -3376.19f, 202.285f },     // P6 86550
    { -6940.76f, -3377.07f, 202.285f },     // P7 86551
    { -6921.41f, -3404.87f, 202.285f },     // P8 86552
    { -6912.45f, -3405.39f, 202.285f },     // P9 86553
    { -6943.04f, -3372.44f, 202.281f },     // C  86430
};

float const SentinelFacings[SentinelTurnable][3] =
{
    { 4.7116f, 3.4021f, 0.5236f },  // S:  P1 (sniffed start facing), P3, wall
    { 0.0000f, 4.5029f, 2.3038f },  // P1: wall, wall, wall
    { 6.2483f, 3.4036f, 2.0595f },  // P2: wall, P9, wall
    { 1.1170f, 4.7783f, 2.1642f },  // P3: wall, P2, wall
    { 0.8378f, 4.4331f, 2.6459f },  // P4: wall, wall, P7
    { 4.5029f, 3.4208f, 0.8826f },  // P5: wall, wall, P4
    { 4.2586f, 1.9199f, 0.8506f },  // P6: wall, wall, C
    { 0.8029f, 4.2237f, 2.9849f },  // P7: wall, wall, P6
    { 5.6549f, 2.7847f, 1.3265f },  // P8: wall, P5, wall
    { 5.9341f, 3.0836f, 1.6755f },  // P9: wall, P8, wall
};
float const SentinelCompleteFacing = 4.67235f;  // spell_target_position of 86430: faces the same wall as the start (comments)

int8 const SentinelNext[SentinelTurnable][3] =
{
    {  1,  3, -1 },
    { -1, -1, -1 },
    { -1,  9, -1 },
    { -1,  2, -1 },
    { -1, -1,  7 },
    { -1, -1,  4 },
    { -1, -1, 10 },
    { -1, -1,  6 },
    { -1,  5, -1 },
    { -1,  8, -1 },
};

uint32 const SentinelFirstBeamMs = 1000;    // the client has the statues before the first beam is drawn

struct npc_badlands_sentinels_game_start_pawn : public npc_badlands_titan_board
{
    npc_badlands_sentinels_game_start_pawn(Creature* creature) : npc_badlands_titan_board(creature, SentinelsGame) { }

    void SetupBoard() override
    {
        me->SetUInt32Value(UNIT_FIELD_NPC_FLAGS, UNIT_NPC_FLAG_SPELLCLICK);
        me->SetFacingTo(SentinelFacings[0][0]);
        _statueGUID[0] = me->GetGUID();

        for (uint8 statue = 1; statue < SentinelStatues; ++statue)
        {
            Position pos = SentinelPoints[statue];
            pos.SetOrientation(statue == SentinelComplete ? SentinelCompleteFacing : SentinelFacings[statue][0]);
            uint32 entry = statue == SentinelComplete ? NPC_SENTINELS_COMPLETE_PAWN : NPC_SENTINELS_PAWN;
            if (TempSummon* summon = SummonPiece(entry, pos))
                _statueGUID[statue] = summon->GetGUID();
        }
        _beamTimer = SentinelFirstBeamMs;
    }

    // The placed statue turns too ("click on the first statue")
    void OnSpellClick(Unit* clicker) override
    {
        if (Player* player = clicker->ToPlayer())
            PieceClicked(me, player);
    }

    void PieceClicked(Creature* piece, Player* clicker) override
    {
        if (!IsPlaying() || !IsOwner(clicker))
            return;

        int8 statue = -1;
        for (uint8 s = 0; s < SentinelTurnable; ++s)
            if (_statueGUID[s] == piece->GetGUID())
                statue = s;
        if (statue < 0)
            return;

        _facing[statue] = (_facing[statue] + 1) % 3;
        piece->SetFacingTo(SentinelFacings[statue][_facing[statue]]);
        if (!_beamTimer)
            UpdateBeam();
    }

    void UpdateAI(uint32 diff) override
    {
        if (_beamTimer && IsPlaying())
        {
            if (_beamTimer > diff)
                _beamTimer -= diff;
            else
            {
                _beamTimer = 0;
                UpdateBeam();
            }
        }

        npc_badlands_titan_board::UpdateAI(diff);
    }

private:
    bool FallsItself() const override { return true; }

    void BeforeFall() override
    {
        for (auto const& link : _links)
            SetLink(link.first, link.second, false);
        _links.clear();
    }

    // Follows the beam from S and redraws only the links that changed
    void UpdateBeam()
    {
        std::vector<std::pair<int8, int8>> links;
        bool lit[SentinelStatues] = { };
        bool solved = false;
        int8 current = 0;
        lit[0] = true;
        while (true)
        {
            int8 next = SentinelNext[current][_facing[current]];
            if (next < 0 || lit[next])
                break;
            links.emplace_back(current, next);
            if (next == SentinelComplete)
            {
                solved = true;
                break;
            }
            lit[next] = true;
            current = next;
        }

        for (auto const& link : _links)
            if (std::find(links.begin(), links.end(), link) == links.end())
                SetLink(link.first, link.second, false);
        for (auto const& link : links)
            if (std::find(_links.begin(), _links.end(), link) == _links.end())
                SetLink(link.first, link.second, true);
        _links = links;

        if (solved)
            Solved();
    }

    // 86432 Sentinel's Game: Beam is a channelled spell whose visual the client draws from a unit toward its channel object
    // while UNIT_FIELD_CHANNEL_SPELL holds the spell. Its cone picks enemies only and the pieces are friendly, so the channel
    // is set by hand on the beaming statue (each beams at one statue at most); the dummy aura on the lit statue gives it the
    // state glow. Legion: the channel object list, the spell and its SpellXSpellVisual (as Spell::SendChannelStart).
    void SetLink(int8 from, int8 to, bool on)
    {
        Creature* source = ObjectAccessor::GetCreature(*me, _statueGUID[from]);
        Creature* target = ObjectAccessor::GetCreature(*me, _statueGUID[to]);
        if (!source || !target)
            return;

        if (on)
        {
            SpellInfo const* beam = sSpellMgr->GetSpellInfo(SPELL_SENTINELS_BEAM);
            source->ClearDynamicValue(UNIT_DYNAMIC_FIELD_CHANNEL_OBJECTS);
            source->AddChannelObject(target->GetGUID());
            source->SetChannelSpellXSpellVisualId(beam ? beam->GetSpellXSpellVisualId(source, target) : 0);
            source->SetChannelSpellId(SPELL_SENTINELS_BEAM);
            source->AddAura(SPELL_SENTINELS_BEAM, target);
        }
        else
        {
            source->SetChannelSpellId(0);
            source->SetChannelSpellXSpellVisualId(0);
            source->ClearDynamicValue(UNIT_DYNAMIC_FIELD_CHANNEL_OBJECTS);
            target->RemoveAurasDueToSpell(SPELL_SENTINELS_BEAM, source->GetGUID());
        }
    }

    ObjectGuid _statueGUID[SentinelStatues];
    uint8 _facing[SentinelTurnable] = { };
    std::vector<std::pair<int8, int8>> _links;
    uint32 _beamTimer = 0;
};

// Lays out a board for the player: the marker spell summons the board's master on the slab (personal summon) and marks him for
// 20 minutes. A board of his that is still out is replaced.
static void StartTitanGame(Player* player, TitanGame const& game)
{
    if (Creature* old = FindBoardOf(player, game.boardEntry))
    {
        if (npc_badlands_titan_board* ai = BoardAI(old))
            ai->Abort();
        else
            old->DespawnOrUnsummon();
    }

    player->RemoveAurasDueToSpell(game.markerSpell);
    player->CastSpell(player, game.markerSpell, true);
    if (player->HasAura(game.markerSpell))
        return;

    // The cast failed (its required area is the tomb, area 5526): the same board without the spell
    TC_LOG_ERROR("scripts", "Badlands titans: %s could not cast %u at the slab (area %u); board summoned directly", player->GetName(), game.markerSpell, player->GetAreaId());
    if (player->SummonCreature(game.boardEntry, *game.fallbackPos, TEMPSUMMON_TIMED_DESPAWN, GameDurationMs, 0, player->GetGUID()))
        if (Aura* marker = player->AddAura(game.markerSpell, player))
        {
            marker->SetMaxDuration(int32(GameDurationMs));
            marker->SetDuration(int32(GameDurationMs));
        }
}

// 206335 Stone Slab / 206336 Marble Slab: the Game is accepted here (offered at the Pawn hand-in, or from the slab after an
// abandon); "Place the statue down on the slab." lays the board out again (shown by the conditions only while the Game is in
// the log and the player has no marker, i.e. no board)
struct go_badlands_titan_slab : public GameObjectAI
{
    go_badlands_titan_slab(GameObject* gameObject) : GameObjectAI(gameObject) { }

    TitanGame const& Game() const { return go->GetEntry() == GO_MARBLE_SLAB ? SentinelsGame : WardensGame; }

    bool QuestAccept(Player* player, Quest const* quest) override
    {
        TitanGame const& game = Game();
        if (quest->GetQuestId() == game.questA || quest->GetQuestId() == game.questH)
            StartTitanGame(player, game);
        return false;
    }

    // Locked slab (lock 43): EffectOpenLock -> GossipHello(player, true); the menu follows when this returns false
    bool GossipHello(Player* player, bool /*isUse*/) override
    {
        SyncMarker(player);
        return false;
    }

    // Unlocked path: GameObject::Use -> GossipUse; the menu follows when this returns false
    bool GossipUse(Player* player) override
    {
        SyncMarker(player);
        return false;
    }

    // Reached before any check that the option was shown (WorldSession::HandleGossipSelectOption): the option's conditions
    // are checked again here
    bool GossipSelect(Player* player, uint32 menuId, uint32 /*gossipListId*/) override
    {
        if (menuId != GOSSIP_MENU_STONE_SLAB && menuId != GOSSIP_MENU_MARBLE_SLAB)
            return false;

        player->PlayerTalkClass->SendCloseGossip();
        TitanGame const& game = Game();
        if (HasGameIncomplete(player, game) && !player->HasAura(game.markerSpell))
            StartTitanGame(player, game);
        return true;
    }

private:
    // The restart option is shown by the conditions when the player has no marker, so the marker is made to match the board
    // before the gossip and its conditions are built: dropped when no board of his is out, put back when his board is still out
    // but the marker went. A player back at a live board just plays on.
    void SyncMarker(Player* player)
    {
        TitanGame const& game = Game();
        Creature* board = FindBoardOf(player, game.boardEntry);
        if (!board)
            player->RemoveAurasDueToSpell(game.markerSpell);
        else if (npc_badlands_titan_board* ai = BoardAI(board))
            ai->RestoreMarker(player);
    }
};

void AddSC_badlands_titans()
{
    RegisterCreatureAI(npc_badlands_wardens_game_controller);
    RegisterCreatureAI(npc_badlands_sentinels_game_start_pawn);
    RegisterCreatureAI(npc_badlands_titan_game_piece);
    RegisterGameObjectAI(go_badlands_titan_slab);
}
