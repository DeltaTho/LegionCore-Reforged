/*
 * Copyright (C) 2008-2012 TrinityCore <http://www.trinitycore.org/>
 * Copyright (C) 2006-2009 ScriptDev2 <https://scriptdev2.svn.sourceforge.net/>
 *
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

// Hillsbrad Foothills: the Sludge Fields (camera tour).
//
// No One Here Gets Out Alive (28192)   the camera tour of the Sludge Fields
//
// Sourced: the spells (7.3.5 DB2 = 5.4.8: the camera summon, its ride aura with phase 326, the end spell with QUEST_COMPLETE),
// the camera start (spell_target_position of 89144 in TDB 4.4.2), the line (BroadcastText 48139).
// Ours (as on MoP, where the user played it): the camera path and timings, the replay when the tour was interrupted. Legion's
// own SmartAI keeps everything else of the Sludge Fields (Burnside, Stillwater's sentence and fight, the companions' spells and
// scene parts, Johnny at Twinkles' grave).

#include "ScriptMgr.h"
#include "ScriptedCreature.h"
#include "Player.h"
#include "ObjectAccessor.h"
#include "zone_hillsbrad_scene.h"

/*######
## No One Here Gets Out Alive (28192)
######*/

enum NoOneHereGetsOutAlive
{
    QUEST_NO_ONE_HERE_GETS_OUT_ALIVE            = 28192,

    NPC_SLUDGE_FIELDS_CAMERA                    = 47928,

    SPELL_SUMMON_SLUDGE_FIELDS_CAMERA           = 89144,
    SPELL_TELEPORT_TO_SLUDGE_FIELDS_LAB         = 89148,

    TALK_SLUDGE_CAMERA_TROUBLE                  = 0,    // 48139, boss whisper to the rider

    POINT_SLUDGE_RISE                           = 1,
    POINT_SLUDGE_TOUR                           = 2,

    EVENT_SLUDGE_TOUR                           = EVENT_SCENE_FIRST,
    EVENT_SLUDGE_END
};

// 47781 - Warden Stillwater (the camp's, phase 5001)
// Accepting No One Here Gets Out Alive starts the camera tour (Summon Sludge Fields Camera, cast on the player); talking to him
// with the quest still open and no camera replays it.
struct npc_hillsbrad_warden_stillwater_sludge : public ScriptedAI
{
    explicit npc_hillsbrad_warden_stillwater_sludge(Creature* creature) : ScriptedAI(creature) { }

    void sQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest->GetQuestId() == QUEST_NO_ONE_HERE_GETS_OUT_ALIVE)
            StartScene(player, QUEST_NO_ONE_HERE_GETS_OUT_ALIVE, NPC_SLUDGE_FIELDS_CAMERA, SPELL_SUMMON_SLUDGE_FIELDS_CAMERA);
    }
};

class npc_hillsbrad_warden_stillwater_sludge_script : public CreatureScript
{
public:
    npc_hillsbrad_warden_stillwater_sludge_script() : CreatureScript("npc_hillsbrad_warden_stillwater_sludge") { }

    bool OnGossipHello(Player* player, Creature* /*creature*/) override
    {
        return ReplayScene(player, QUEST_NO_ONE_HERE_GETS_OUT_ALIVE, NPC_SLUDGE_FIELDS_CAMERA, SPELL_SUMMON_SLUDGE_FIELDS_CAMERA);
    }

    CreatureAI* GetAI(Creature* creature) const override
    {
        return new npc_hillsbrad_warden_stillwater_sludge(creature);
    }
};

// 47928 - Sludge Fields Camera
// Summoned in front of Stillwater (spell_target_position of 89144) with the player in it and phase 326 (Sludge Field Camera).
// "There's trouble at the Sludge Fields...", then the camera flies once around the fields, over the infected laborers and the
// guards' barricades, and comes back to Stillwater; Teleport to Sludge Fields Lab sets the player down in front of him and
// completes the quest. The path is MoP's: the camera rises at once (the summon spot is on the ground, a little below the ground
// around it, so the view started under it), then flies one curve round the fields and back, 9 yd or more above the ground and
// the silos (checked against the extracted maps and vmaps on MoP; the terrain is the same), arriving facing Stillwater.
struct npc_hillsbrad_sludge_fields_camera : public npc_hillsbrad_scene_camera
{
    explicit npc_hillsbrad_sludge_fields_camera(Creature* creature) :
        npc_hillsbrad_scene_camera(creature, QUEST_NO_ONE_HERE_GETS_OUT_ALIVE, SPELL_TELEPORT_TO_SLUDGE_FIELDS_LAB, 1.5f) { }

    void IsSummonedBy(Unit* summoner) override
    {
        npc_hillsbrad_scene_camera::IsSummonedBy(summoner);

        // 7 yd up, leaning towards the fields, as the player is seated
        FlyPath(POINT_SLUDGE_RISE, { { -500.35f, 82.8f, 63.0f } });
    }

    void Start(Player* /*player*/) override
    {
        SceneTalk(me, TALK_SLUDGE_CAMERA_TROUBLE);
        _events.ScheduleEvent(EVENT_SLUDGE_TOUR, 3s);
    }

    void SceneEvent(uint32 eventId, Player* /*player*/) override
    {
        switch (eventId)
        {
            case EVENT_SLUDGE_TOUR:
                // Corners the curve rounds off; it ends on Stillwater's spot
                FlyCurve(POINT_SLUDGE_TOUR,
                {
                    { -495.0f,   60.0f,  72.0f },
                    { -475.0f,   10.0f,  89.0f },
                    { -462.0f,  -50.0f,  94.0f },
                    { -444.0f, -112.0f, 101.0f },
                    { -503.0f, -152.0f,  97.0f },
                    { -568.0f,  -84.0f,  93.0f },
                    { -564.0f,   22.0f,  82.0f },
                    { -530.0f,   30.0f,  76.0f },
                    { -508.0f,   45.0f,  69.0f },
                    { -503.0f,   68.0f,  64.0f }
                }, 6.0f);
                break;
            case EVENT_SLUDGE_END:
                Finish();
                break;
            default:
                break;
        }
    }

    void Arrived(uint32 pointId, Player* /*player*/) override
    {
        if (pointId != POINT_SLUDGE_TOUR)
            return;

        // Stillwater's spot: the curve arrives within a few degrees of facing him
        FaceTo(-500.719f, 90.8021f);
        _events.ScheduleEvent(EVENT_SLUDGE_END, 3s);
    }
};

void AddSC_hillsbrad_sludge()
{
    new npc_hillsbrad_warden_stillwater_sludge_script();
    RegisterCreatureAI(npc_hillsbrad_sludge_fields_camera);
}
