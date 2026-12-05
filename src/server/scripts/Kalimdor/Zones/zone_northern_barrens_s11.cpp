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

void AddSC_northern_barrens_s11()
{
    RegisterSpellScript(spell_nb_people_ported);
}
