/*
 * Copyright (C) 2008-2012 TrinityCore <http://www.trinitycore.org/>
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

/* Northern Barrens: Nozzlepot's Outpost and the Samophlange chain (port section S11)
 *
 * Research: internal notes plan.md "S11", dossiers\G-I.md (G2, H), the MoP rows of MoP 5.4.8 94039024.
 */

#include "ScriptMgr.h"
#include "SpellScript.h"
#include "Player.h"
#include "Creature.h"
#include <mutex>
#include <unordered_map>

/*######
## spell_nb_people_ported (66002 People-Ported)
##
## Brak Blusterpipe 34674 (Wenikee Boltbucket 29026 in the log) and Wenikee Boltbucket 9316 (Return to Samophlanger 14004 in
## the log) cast it on the player from their gossip option (SmartAI). Effect 0 is a 10 s Safe Fall (aura 144, 200); effect 1 is
## a teleport to TARGET_DEST_DB, which has no spell_target_position (and one row could not serve both directions). Without one,
## Spell::SelectImplicitDestDestTargets takes the player's own spot and EffectTeleportUnits sends him nowhere. This script
## replaces effect 1 with a teleport chosen by the caster: 70 yd above the other end, where the Safe Fall lands him unhurt.
## One cast does both, so two players using the device at the same moment each get their own aura and their own teleport
## (MoP used a 1 s timed action list, which CALL_TIMED_ACTIONLIST restarts for a second player).
## Sourced: the spell (7.3.5 DB2: effect 0 aura 144 bp 200, effect 1 effect 252 targets 25/17), the option texts
## (BroadcastText 34938, 50935), "you arrive in the air" (Wowhead 2010-11-26, 2013-08-27). Ours: the landing spots (MoP's).
######*/

enum PeoplePorted
{
    NPC_BRAK_BLUSTERPIPE    = 34674,
    NPC_WENIKEE_BOLTBUCKET  = 9316,
};

Position const PeoplePortedToWenikee = { 850.568f, -2336.71f, 162.3f, 5.32f };   // above Wenikee's camp, facing her
Position const PeoplePortedToBrak    = { 1160.4f, -3398.7f, 161.8f, 2.86f };     // above Brak's forge at Nozzlepot's Outpost

class spell_nb_people_ported : public SpellScript
{
    PrepareSpellScript(spell_nb_people_ported);

    void HandleTeleport(SpellEffIndex effIndex)
    {
        PreventHitDefaultEffect(effIndex);

        Player* player = GetHitPlayer();
        Unit* caster = GetCaster();
        if (!player || !caster || caster->GetMapId() != MAP_KALIMDOR)
            return;

        Position const* dest = nullptr;
        switch (caster->GetEntry())
        {
            case NPC_BRAK_BLUSTERPIPE:
                dest = &PeoplePortedToWenikee;
                break;
            case NPC_WENIKEE_BOLTBUCKET:
                dest = &PeoplePortedToBrak;
                break;
            default:
                return;     // anyone else (a GM's cast): the Safe Fall only
        }

        player->TeleportTo(MAP_KALIMDOR, dest->GetPositionX(), dest->GetPositionY(), dest->GetPositionZ(), dest->GetOrientation());
    }

    void Register() override
    {
        OnEffectHitTarget += SpellEffectFn(spell_nb_people_ported::HandleTeleport, EFFECT_1, SPELL_EFFECT_TELEPORT_L);
    }
};

/*######
## player_nb_silver_bullet (29094 The Short Way Home: a logout on the Silver Bullet X-831)
##
## Legion: Player::SaveToDB keeps the vehicle's position, so a rider who logs out (or disconnects) on the rocket 52201 comes back
## where it was, up to 200 yd over the Barrens, and falls to his death (the same fault the Lost Isles rides had, 08f017b9).
## Now he logs in on the ground beside the parked rocket at Nozzlepot's Outpost, where 29094 (still incomplete: the credit comes
## at the crash) can be started again with one click. Ours (as MoP 5.4.8 9c2cfc31, scoped to this ride): the spot. A logout that
## was not recorded (a server restart before the login) is not covered.
## Threads (as player_lost_isles_l2a_rides): OnLogout runs on the map thread after the save and before the vehicle exit, so the
## ride is known there; OnLoadFromDB (world thread) relocates the player before the client is told where he is.
######*/

enum SilverBullet
{
    NPC_SILVER_BULLET_X831  = 52201,
};

Position const SilverBulletSetDown = { 1145.0f, -3375.0f, 92.40f, 1.9f };   // beside the parked rocket 52203 and Sputtervalve

static std::mutex SilverBulletLock;
static std::unordered_map<ObjectGuid, bool> SilverBulletLogouts;

class player_nb_silver_bullet : public PlayerScript
{
public:
    player_nb_silver_bullet() : PlayerScript("player_nb_silver_bullet") { }

    void OnLogout(Player* player) override
    {
        if (player->GetMapId() != MAP_KALIMDOR)
            return;

        Unit* base = player->GetVehicleBase();
        if (!base || base->GetEntry() != NPC_SILVER_BULLET_X831)
            return;

        std::lock_guard<std::mutex> guard(SilverBulletLock);
        SilverBulletLogouts[player->GetGUID()] = true;
    }

    void OnLoadFromDB(Player* player) override
    {
        {
            std::lock_guard<std::mutex> guard(SilverBulletLock);
            auto itr = SilverBulletLogouts.find(player->GetGUID());
            if (itr == SilverBulletLogouts.end())
                return;
            SilverBulletLogouts.erase(itr);
        }

        if (!player->IsAlive() || player->GetMapId() != MAP_KALIMDOR)
            return;

        TC_LOG_DEBUG("scripts", "player_nb_silver_bullet: %s logged out on the Silver Bullet X-831 at %.1f %.1f %.1f, set down at the launch",
            player->GetName(), player->GetPositionX(), player->GetPositionY(), player->GetPositionZ());
        player->Relocate(SilverBulletSetDown.GetPositionX(), SilverBulletSetDown.GetPositionY(), SilverBulletSetDown.GetPositionZ(), SilverBulletSetDown.GetOrientation());
        player->SetFallInformation(0, SilverBulletSetDown.GetPositionZ());
        // LoadFromDB stored the recall position at the saved spot
        player->SaveRecallPosition();
    }
};

void AddSC_northern_barrens_s11()
{
    RegisterSpellScript(spell_nb_people_ported);
    new player_nb_silver_bullet();
}
