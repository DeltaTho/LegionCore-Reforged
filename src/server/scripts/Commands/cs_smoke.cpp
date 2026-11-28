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

/* ScriptData
Name: smoke_commandscript
%Complete: 100
Comment: Read-only visibility report for the headless smoke runner (contrib/headless-client)
Category: commandscripts
EndScriptData */

/*
 * .smoke near <c|go> <entry> [radius [tag]]   every creature / gameobject of <entry> around the viewer, in ANY phase
 * .smoke guid <c|go> <spawn guid> [tag]       the live object of one `creature` / `gameobject` spawn row, in ANY phase
 * <tag> (letters, digits, '_' or '-', at most 16) is echoed as tag= in the begin and end lines, so a reader can tie a
 * reply to its request; without it tag=-.
 *
 * The viewer is the selected player, else the player typing the command. Nothing is changed: no grid is loaded
 * (NoCreate visits only), nothing is spawned, moved, phased or sent to anyone but the typing GM.
 *
 * Output: one CHAT_MSG_SYSTEM line per record, each `SMOKE <record> key=value key=value ...`, values without spaces,
 * lists comma separated, `-` for an empty list. Records:
 *   SMOKE begin  cmd= kind= entry=|spawn= tag= radius= viewer= map= x= y= z= pmask= pids= gm=
 *   SMOKE spawn  (guid only) the spawn row: spawn= entry= map= x= y= z= pmask= pids=
 *   SMOKE obj    one per live object found (at most SMOKE_MAX_LISTED), with hide= (see HideCause)
 *   SMOKE end    cmd= kind= entry= [spawn=] tag= total= alive= samephase= cansee= atclient= listed= reason= [found=]
 * The `end` line always comes last; a reader waits for it. The format is documented in
 * contrib/headless-client/README.md ("Server-side visibility (.smoke)"); keep the two in step.
 */

#include "ScriptMgr.h"
#include "Cell.h"
#include "CellImpl.h"
#include "Chat.h"
#include "Creature.h"
#include "CreatureAI.h"
#include "GameObject.h"
#include "GameTime.h"
#include "Group.h"
#include "GridDefines.h"
#include "Map.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "SpellAuras.h"
#include "Unit.h"

#include <algorithm>
#include <iomanip>
#include <set>
#include <sstream>
#include <vector>

namespace
{
    float const SMOKE_DEFAULT_RADIUS = 100.0f;
    float const SMOKE_MAX_RADIUS     = 250.0f;   // below SIZE_OF_GRIDS, the cap of Cell::Visit
    float const SMOKE_GUID_RADIUS    = 150.0f;   // how far from its spawn point a spawn's creature is looked for
    uint32 const SMOKE_MAX_LISTED    = 20;
    uint32 const SMOKE_MAX_AURAS     = 12;

    // Collects creatures and gameobjects from the grid and world containers WITHOUT the phase filter of the stock
    // searchers (CreatureListSearcher / GameObjectListSearcher drop everything outside the searcher's phase mask).
    struct SmokeCollector
    {
        bool wantCreatures;
        uint32 entry;                      // 0 = any entry (used with spawnGuid)
        ObjectGuid::LowType spawnGuid;     // 0 = any spawn
        std::vector<Creature*> creatures;
        std::vector<GameObject*> gameobjects;

        SmokeCollector(bool creatures_, uint32 entry_, ObjectGuid::LowType spawn_)
            : wantCreatures(creatures_), entry(entry_), spawnGuid(spawn_) { }

        void Visit(CreatureMapType& m)
        {
            if (!wantCreatures)
                return;
            for (Creature* c : m)
                if (c && c->IsInWorld() && (!entry || c->GetEntry() == entry) && (!spawnGuid || c->GetDBTableGUIDLow() == spawnGuid))
                    creatures.push_back(c);
        }

        void Visit(GameObjectMapType& m)
        {
            if (wantCreatures)
                return;
            for (GameObject* go : m)
                if (go && go->IsInWorld() && (!entry || go->GetEntry() == entry) && (!spawnGuid || go->GetDBTableGUIDLow() == spawnGuid))
                    gameobjects.push_back(go);
        }

        template <typename NotInterested>
        void Visit(NotInterested&) { }
    };

    std::string IdList(std::set<uint32> const& ids)
    {
        if (ids.empty())
            return "-";
        std::ostringstream ss;
        bool first = true;
        for (uint32 id : ids)
        {
            ss << (first ? "" : ",") << id;
            first = false;
        }
        return ss.str();
    }

    std::string Hex(uint64 v)
    {
        std::ostringstream ss;
        ss << "0x" << std::hex << std::uppercase << v;
        return ss.str();
    }

    std::ostringstream& Fixed(std::ostringstream& ss)
    {
        ss << std::fixed << std::setprecision(2);
        return ss;
    }

    struct Counts
    {
        uint32 total = 0, alive = 0, samephase = 0, cansee = 0, atclient = 0, listed = 0;
    };

    // The first check of WorldObject::canSeeOrDetect (Object.cpp) that hides obj from the viewer, taken in the same
    // order from what is readable outside the class. Only asked when canSeeOrDetect said no. "undetermined" when none
    // of the readable checks explains it (a gameobject's last-user hide, GameObject::m_lastUser, is protected).
    char const* HideCause(Player* viewer, WorldObject const* obj)
    {
        if (obj->MustBeVisibleOnlyForSomePlayers())
        {
            Group const* group = viewer->GetGroup();
            if (!obj->IsInPersonnalVisibilityList(viewer->GetGUID()) && (!group || !obj->IsInPersonnalVisibilityList(group->GetGUID())))
                return "personal";
            if (viewer->IsSpectator())
                return "spectator";
        }
        if (obj->ShouldHideFor(viewer->GetGUID()))
            return "hidelist";
        if (GameObject const* go = obj->ToGameObject())
        {
            if (go->IsPersonal())
            {
                uint8 diff = viewer->GetMap()->GetDifficultyID();
                if (viewer->IsPlayerLootCooldown(go->GetEntry(), TYPE_GO, diff) || viewer->IsPlayerLootCooldown(go->GetGUIDLow(), TYPE_GUID, diff))
                    return "lootcooldown";
            }
            if (GameObjectData const* d = go->GetGOData())
                if (d->spawnMask == 256 && go->GetMap()->GetSpawnMode() == DIFFICULTY_HEROIC)
                    return "challenge";
        }
        if (Creature const* c = obj->ToCreature())
            if (c->IsAIEnabled && c->AI() && c->AI()->IsHiddenFor(viewer))
                return "aihidden";
        if (viewer->GetMap() != obj->GetMap() || !viewer->InSamePhase(obj))
            return "phase";
        if (Creature const* c = obj->ToCreature())
            if (c->onVehicleAccessoryInit())
                return "vehicleinit";
        WorldObject const* viewpoint = viewer->GetViewpoint();
        if (!viewpoint)
            viewpoint = viewer;
        if (!viewpoint->IsWithinDist(obj, viewer->GetSightRange(obj), false))
            return "range";
        int32 gmVis = obj->m_serverSideVisibility.GetValue(SERVERSIDE_VISIBILITY_GM);
        if (gmVis && viewer->m_serverSideVisibilityDetect.GetValue(SERVERSIDE_VISIBILITY_GM) < gmVis)
            return "gm";
        if (!(obj->m_serverSideVisibility.GetValue(SERVERSIDE_VISIBILITY_GHOST) & viewer->m_serverSideVisibilityDetect.GetValue(SERVERSIDE_VISIBILITY_GHOST)))
            return "ghost";
        if (Creature const* c = obj->ToCreature())
            if (!c->IsAlive() && !c->isDying())
                return "dead";
        if (GameObject const* go = obj->ToGameObject())
            if (!go->isSpawned())
                return "despawned";
        uint64 inv = obj->m_invisibility.GetFlags();
        uint64 det = viewer->m_invisibilityDetect.GetFlags();
        if ((inv & det) != inv)
            return "invisibility";
        for (uint8 i = 0; i < TOTAL_INVISIBILITY_TYPES; ++i)
            if ((inv & (SI64LIT(1) << i)) && viewer->m_invisibilityDetect.GetValue(InvisibilityType(i)) < obj->m_invisibility.GetValue(InvisibilityType(i)))
                return "invisibility";
        if (obj->ToUnit())
        {
            uint64 own = viewer->m_invisibility.GetFlags();
            if ((own & obj->m_invisibilityDetect.GetFlags()) != own && (inv != 0 || !viewer->HasAuraType(SPELL_AURA_SEE_WHILE_INVISIBLE)))
                return "viewerinvisible";
        }
        if (obj->m_stealth.GetFlags())
            return "stealth";
        return "undetermined";
    }

    // The visibility facts of one object for the viewer. Every call below is const or a plain lookup.
    void AppendSeeFields(std::ostringstream& ss, Player* viewer, WorldObject const* obj, Counts& n, bool alive)
    {
        bool maskOk = viewer->InSamePhase(obj->GetPhaseMask());
        bool idOk = viewer->InSamePhaseId(obj);
        bool samePhase = viewer->InSamePhase(obj);
        bool canSee = viewer->canSeeOrDetect(obj, false, true);
        bool atClient = viewer->HaveAtClient(obj);
        bool personal = obj->MustBeVisibleOnlyForSomePlayers();
        Group const* group = viewer->GetGroup();
        bool personalOk = !personal || obj->IsInPersonnalVisibilityList(viewer->GetGUID())
            || (group && obj->IsInPersonnalVisibilityList(group->GetGUID()));
        bool hiddenFor = obj->ShouldHideFor(viewer->GetGUID());

        ss << " pmask=" << obj->GetPhaseMask() << " pids=" << IdList(obj->GetPhases())
           << " maskok=" << maskOk << " idok=" << idOk << " samephase=" << samePhase
           << " cansee=" << canSee << " atclient=" << atClient
           << " dist=" << viewer->GetDistance(obj)
           << " sight=" << viewer->GetSightRange(obj)
           << " gmvis=" << obj->m_serverSideVisibility.GetValue(SERVERSIDE_VISIBILITY_GM)
           << " ghostvis=" << obj->m_serverSideVisibility.GetValue(SERVERSIDE_VISIBILITY_GHOST)
           << " invis=" << Hex(obj->m_invisibility.GetFlags())
           << " invisdetect=" << Hex(viewer->m_invisibilityDetect.GetFlags())
           << " stealth=" << Hex(obj->m_stealth.GetFlags())
           << " personal=" << personal << " personalok=" << personalOk << " hiddenfor=" << hiddenFor
           << " hide=" << (canSee ? "none" : HideCause(viewer, obj));

        ++n.total;
        if (alive)
        {
            ++n.alive;
            if (samePhase)
                ++n.samephase;
            if (canSee)
                ++n.cansee;
            if (atClient)
                ++n.atclient;
        }
    }

    std::string CreatureLine(Player* viewer, Creature* c, Counts& n)
    {
        std::ostringstream ss;
        Fixed(ss);
        bool alive = c->IsAlive();
        time_t now = GameTime::GetGameTime();
        ss << "SMOKE obj kind=c entry=" << c->GetEntry() << " spawn=" << c->GetDBTableGUIDLow()
           << " guid=" << c->GetGUID().GetCounter()
           << " alive=" << alive << " map=" << c->GetMapId()
           << " x=" << c->GetPositionX() << " y=" << c->GetPositionY() << " z=" << c->GetPositionZ();
        AppendSeeFields(ss, viewer, c, n, alive);
        bool aiHidden = c->IsAIEnabled && c->AI() && c->AI()->IsHiddenFor(viewer);
        ss << " aihidden=" << aiHidden
           << " respawnin=" << (alive || c->GetRespawnTime() <= now ? 0 : uint32(c->GetRespawnTime() - now))
           << " display=" << c->GetDisplayId()
           << " flags=" << Hex(c->GetUInt32Value(UNIT_FIELD_FLAGS))
           << " flags2=" << Hex(c->GetUInt32Value(UNIT_FIELD_FLAGS_2))
           << " flags3=" << Hex(c->GetUInt32Value(UNIT_FIELD_FLAGS_3))
           << " npcflags=" << Hex(c->GetUInt32Value(UNIT_FIELD_NPC_FLAGS))
           << " npcflags2=" << Hex(c->GetUInt32Value(UNIT_FIELD_NPC_FLAGS + 1));

        std::set<uint32> auras;
        for (auto const& itr : c->GetAppliedAuras())
            auras.insert(itr.first);
        std::set<uint32> shown;
        for (uint32 id : auras)
        {
            if (shown.size() >= SMOKE_MAX_AURAS)
                break;
            shown.insert(id);
        }
        ss << " auras=" << IdList(shown) << " aurasmore=" << uint32(auras.size() - shown.size());
        return ss.str();
    }

    std::string GameObjectLine(Player* viewer, GameObject* go, Counts& n)
    {
        std::ostringstream ss;
        Fixed(ss);
        bool spawned = go->isSpawned();
        time_t now = GameTime::GetGameTime();
        ss << "SMOKE obj kind=go entry=" << go->GetEntry() << " spawn=" << go->GetDBTableGUIDLow()
           << " guid=" << go->GetGUID().GetCounter()
           << " alive=" << spawned << " map=" << go->GetMapId()
           << " x=" << go->GetPositionX() << " y=" << go->GetPositionY() << " z=" << go->GetPositionZ();
        AppendSeeFields(ss, viewer, go, n, spawned);
        ss << " respawnin=" << (spawned || go->GetRespawnTime() <= now ? 0 : uint32(go->GetRespawnTime() - now))
           << " gostate=" << uint32(go->GetGoState())
           << " gotype=" << uint32(go->GetGoType())
           << " goflags=" << Hex(go->GetUInt32Value(GAMEOBJECT_FIELD_FLAGS))
           << " gopersonal=" << go->IsPersonal();
        return ss.str();
    }

    std::string ViewerFields(Player* viewer)
    {
        std::ostringstream ss;
        Fixed(ss);
        ss << " viewer=" << viewer->GetGUID().GetCounter() << " map=" << viewer->GetMapId()
           << " x=" << viewer->GetPositionX() << " y=" << viewer->GetPositionY() << " z=" << viewer->GetPositionZ()
           << " pmask=" << viewer->GetPhaseMask() << " pids=" << IdList(viewer->GetPhases())
           << " gm=" << viewer->isGameMaster();
        return ss.str();
    }

    // Lists what was collected (nearest first) and returns the counts.
    Counts Report(ChatHandler* handler, Player* viewer, SmokeCollector& col)
    {
        Counts n;
        auto byDist = [viewer](WorldObject const* a, WorldObject const* b) { return viewer->GetExactDistSq(*a) < viewer->GetExactDistSq(*b); };
        std::sort(col.creatures.begin(), col.creatures.end(), byDist);
        std::sort(col.gameobjects.begin(), col.gameobjects.end(), byDist);

        for (Creature* c : col.creatures)
        {
            std::string line = CreatureLine(viewer, c, n);
            if (n.listed < SMOKE_MAX_LISTED)
            {
                handler->SendSysMessage(line.c_str());
                ++n.listed;
            }
        }
        for (GameObject* go : col.gameobjects)
        {
            std::string line = GameObjectLine(viewer, go, n);
            if (n.listed < SMOKE_MAX_LISTED)
            {
                handler->SendSysMessage(line.c_str());
                ++n.listed;
            }
        }
        return n;
    }

    std::string CountFields(Counts const& n)
    {
        std::ostringstream ss;
        ss << " total=" << n.total << " alive=" << n.alive << " samephase=" << n.samephase << " cansee=" << n.cansee
           << " atclient=" << n.atclient << " listed=" << n.listed;
        return ss.str();
    }

    // "c" / "creature" -> 1, "go" / "gameobject" / "object" -> 0, anything else -> -1
    int ParseKind(char const* s)
    {
        if (!s)
            return -1;
        std::string k(s);
        if (k == "c" || k == "creature" || k == "npc")
            return 1;
        if (k == "go" || k == "gameobject" || k == "object")
            return 0;
        return -1;
    }

    // the request tag echoed in begin / end: letters, digits, '_' and '-', at most 16, else "-"
    std::string ParseTag(char const* s)
    {
        if (!s || !*s)
            return "-";
        std::string t(s);
        if (t.size() > 16)
            return "-";
        for (char ch : t)
            if (!isalnum(static_cast<unsigned char>(ch)) && ch != '_' && ch != '-')
                return "-";
        return t;
    }
}

class smoke_commandscript : public CommandScript
{
public:
    smoke_commandscript() : CommandScript("smoke_commandscript") { }

    std::vector<ChatCommand> GetCommands() const override
    {
        static std::vector<ChatCommand> smokeCommandTable =
        {
            { "near",           SEC_ADMINISTRATOR,  false, &HandleSmokeNearCommand,            ""},
            { "guid",           SEC_ADMINISTRATOR,  false, &HandleSmokeGuidCommand,            ""},
        };
        static std::vector<ChatCommand> commandTable =
        {
            { "smoke",          SEC_ADMINISTRATOR,  false, nullptr,                 "", smokeCommandTable },
        };
        return commandTable;
    }

    static Player* Viewer(ChatHandler* handler)
    {
        if (Player* p = handler->getSelectedPlayer())
            return p;
        return handler->GetSession() ? handler->GetSession()->GetPlayer() : nullptr;
    }

    // .smoke near <c|go> <entry> [radius]
    static bool HandleSmokeNearCommand(ChatHandler* handler, char const* args)
    {
        if (!*args)
            return false;

        char* kindStr = strtok((char*)args, " ");
        char* entryStr = strtok(nullptr, " ");
        char* radiusStr = strtok(nullptr, " ");
        std::string tag = ParseTag(strtok(nullptr, " "));

        int kind = ParseKind(kindStr);
        uint32 entry = entryStr ? uint32(strtoul(entryStr, nullptr, 10)) : 0;
        if (kind < 0 || !entry)
            return false;

        float radius = radiusStr ? float(atof(radiusStr)) : SMOKE_DEFAULT_RADIUS;
        if (!(radius > 0.0f))
            radius = SMOKE_DEFAULT_RADIUS;
        radius = std::min(radius, SMOKE_MAX_RADIUS);

        Player* viewer = Viewer(handler);
        if (!viewer || !viewer->IsInWorld())
            return false;

        char const* kindName = kind ? "c" : "go";
        std::ostringstream begin;
        Fixed(begin);
        begin << "SMOKE begin cmd=near kind=" << kindName << " entry=" << entry << " tag=" << tag << " radius=" << radius << ViewerFields(viewer);
        handler->SendSysMessage(begin.str().c_str());

        Counts n;
        char const* reason = "ok";
        // the viewer is in world, so its position is valid; checked anyway before it reaches a grid computation
        if (!Trinity::IsValidMapCoord(viewer->GetPositionX(), viewer->GetPositionY()))
            reason = "badcoord";
        else
        {
            SmokeCollector col(kind == 1, entry, 0);
            viewer->GetMap()->VisitAll(viewer->GetPositionX(), viewer->GetPositionY(), radius, col);

            // VisitAll works on cells; keep only what is really inside the radius (3D, as the runner measures)
            auto outside = [viewer, radius](WorldObject const* o) { return viewer->GetExactDist(o) > radius; };
            col.creatures.erase(std::remove_if(col.creatures.begin(), col.creatures.end(), outside), col.creatures.end());
            col.gameobjects.erase(std::remove_if(col.gameobjects.begin(), col.gameobjects.end(), outside), col.gameobjects.end());

            n = Report(handler, viewer, col);
        }
        std::ostringstream end;
        end << "SMOKE end cmd=near kind=" << kindName << " entry=" << entry << " tag=" << tag << CountFields(n) << " reason=" << reason;
        handler->SendSysMessage(end.str().c_str());
        return true;
    }

    // .smoke guid <c|go> <spawn guid>
    static bool HandleSmokeGuidCommand(ChatHandler* handler, char const* args)
    {
        if (!*args)
            return false;

        char* kindStr = strtok((char*)args, " ");
        char* guidStr = strtok(nullptr, " ");
        std::string tag = ParseTag(strtok(nullptr, " "));

        int kind = ParseKind(kindStr);
        ObjectGuid::LowType spawn = guidStr ? ObjectGuid::LowType(strtoull(guidStr, nullptr, 10)) : 0;
        if (kind < 0 || !spawn)
            return false;

        Player* viewer = Viewer(handler);
        if (!viewer || !viewer->IsInWorld())
            return false;

        char const* kindName = kind ? "c" : "go";
        std::ostringstream begin;
        Fixed(begin);
        begin << "SMOKE begin cmd=guid kind=" << kindName << " spawn=" << spawn << " tag=" << tag << " radius=" << SMOKE_GUID_RADIUS << ViewerFields(viewer);
        handler->SendSysMessage(begin.str().c_str());

        uint32 entry = 0;
        uint32 mapId = 0;
        float x = 0.0f, y = 0.0f, z = 0.0f;
        uint32 pmask = 0;
        std::set<uint32> pids;
        bool found = false;
        if (kind == 1)
        {
            if (CreatureData const* d = sObjectMgr->GetCreatureData(spawn))
            {
                found = true;
                entry = d->id; mapId = d->mapid; x = d->posX; y = d->posY; z = d->posZ; pmask = d->phaseMask; pids = d->PhaseID;
            }
        }
        else if (GameObjectData const* d = sObjectMgr->GetGOData(spawn))
        {
            found = true;
            entry = d->id; mapId = d->mapid; x = d->posX; y = d->posY; z = d->posZ; pmask = d->phaseMask; pids = d->PhaseID;
        }

        Counts n;
        char const* reason = "ok";
        if (!found)
            reason = "nospawnrow";
        else
        {
            std::ostringstream row;
            Fixed(row);
            row << "SMOKE spawn kind=" << kindName << " spawn=" << spawn << " entry=" << entry << " map=" << mapId
                << " x=" << x << " y=" << y << " z=" << z << " pmask=" << pmask << " pids=" << IdList(pids);
            handler->SendSysMessage(row.str().c_str());

            Map* map = viewer->GetMap();
            // spawn rows are not checked for coordinates at load, and IsGridLoaded / getNGrid index the grid array
            // unchecked: validate before anything computes a grid from them (Trinity::IsValidMapCoord keeps |x|,|y| inside
            // MAP_HALFSIZE - 0.5, so ComputeGridCoord stays in 0..63; MapManager::IsValidMapCoord would also refuse a
            // dungeon map without an instance_template, which is not a coordinate fault)
            if (!Trinity::IsValidMapCoord(x, y, z))
                reason = "badcoord";
            else if (map->GetId() != mapId)
                reason = "othermap";
            else if (!map->IsGridLoaded(x, y))
                reason = "gridunloaded";
            else
            {
                SmokeCollector col(kind == 1, 0, spawn);
                map->VisitAll(x, y, SMOKE_GUID_RADIUS, col);
                n = Report(handler, viewer, col);
                if (!n.total)
                    reason = "notinworld";
            }
        }

        std::ostringstream end;
        end << "SMOKE end cmd=guid kind=" << kindName << " spawn=" << spawn << " entry=" << entry << " tag=" << tag << CountFields(n)
            << " reason=" << reason << " found=" << (n.total ? 1 : 0);
        handler->SendSysMessage(end.str().c_str());
        return true;
    }
};

void AddSC_smoke_commandscript()
{
    new smoke_commandscript();
}
