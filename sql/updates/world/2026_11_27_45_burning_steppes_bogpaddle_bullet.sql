-- Burning Steppes: Sharon Boomgetter flies the player to Bogpaddle on the Bogpaddle Bullet.
--
-- What was wrong in Legion: Sharon Boomgetter 48948 had gossip_menu_id 0, so her sniffed menu 12464 ("Need a ride, sugar?",
-- option "Alright! Let's head down to the Swamp of Sorrows!", BT 49048 / 49049, both in Legion with frFR) never showed, and nothing
-- could start a ride: the rocket 48324 had VehicleId 0 (no vehicle kit, so UWOW's accessory row 48324 -> pilot 48990 seat 0 and
-- its spellclick ride 75953 never ran).
-- What the player sees now: Sharon's greeting and option; choosing it seats him behind the goblin pilot Higs Blastscorch 48990 on
-- a rocket that lifts off beside the parked one and flies him, one way, to Trade Baron Silversnap in Bogpaddle (C++
-- npc_bs_sharon_boomgetter, npc_bs_bogpaddle_bullet and player_bs_bogpaddle_bullet in zone_burning_steppes_vigil.cpp).
-- Sourced: TDB 12.1 creature_template_gossip 48948 -> 12464; the option and BT 49049 (both TDBs); the quest texts of 28569 / 28570
--   ("Speak with Sharon Boomgetter ... to ride the Bogpaddle Bullet"); Wowhead screenshots of 48324 (pilot in front, player
--   behind); the pilot's name (wiki). Vehicle 1364 (seats 9198 pilot / 9199 passenger) is in the 7.3.5 DB2; mop_world's VehicleId.
-- Ours (no source has a vehicle, path or script for 48324): the route, speed and landing, the flags (nobody shoots it down or
--   selects the pilot), the flight movement row (Creature::UpdateMovementFlags would turn gravity back on without it). No
--   accessory and no spellclick row: the script summons the pilot and seats rider and pilot itself with 46598 (rider first, MoP's
--   Badlands lesson), and the rocket must never be clickable. There is no 7.3.5 taxi node at Sharon's rig (only the Morgan's
--   Vigil flight master's path 2589 to Bogpaddle).
-- DEPLOY: the ScriptNames must exist in the core at startup; ships with the C++ in the same commit.
-- Ported-From: MoP 5.4.8 db13de2a, 49fbe0b2.
-- Legion rows removed or overwritten:
--   * vehicle_template_accessory (48324, 48990, seat 0, minion, summontype 8) and npc_spellclick_spells (48324, 75953,
--     cast_flags 1, add_npc_flag 1), UWOW's pair: Vehicle::InstallAllAccessories seats the accessory through HandleSpellClick, which
--     casts 75953 (a ride aura, SPELL_AURA_CONTROL_VEHICLE 236, "X-53 Touring Rocket") with the seat. Both were dead until now
--     (VehicleId 0). With the vehicle installed the accessory pilot would be seated at the summon, before the script seats the
--     rider: a pilot in the only usable seat leaves no free usable seat, so the rider's ride aura could not stack
--     (Aura::CanStackWith) and one of them would lose his seat; add_npc_flag 1 would also make every rocket clickable by anyone.
--     Removed together: ObjectMgr::LoadVehicleTemplateAccessories skips (and logs an sql error for) an accessory whose vehicle has
--     no spellclick row, so the accessory row must not be left behind.
--   * creature_template 48948 gossip_menu_id 0 -> 12464, ScriptName '' -> npc_bs_sharon_boomgetter;
--   48324 VehicleId 0 -> 1364, ScriptName '' -> npc_bs_bogpaddle_bullet, unit_flags 0 -> 770; 48990 unit_flags 0 -> 33555202.
-- Idempotent: DELETE + INSERT, absolute UPDATEs.

UPDATE `creature_template` SET `gossip_menu_id` = 12464, `AIName` = '', `ScriptName` = 'npc_bs_sharon_boomgetter' WHERE `entry` = 48948;

-- 770 = NON_ATTACKABLE | IMMUNE_TO_PC | IMMUNE_TO_NPC; the pilot also NOT_SELECTABLE (0x2000000)
UPDATE `creature_template` SET `VehicleId` = 1364, `AIName` = '', `ScriptName` = 'npc_bs_bogpaddle_bullet', `unit_flags` = 770 WHERE `entry` = 48324;
UPDATE `creature_template` SET `unit_flags` = 33555202 WHERE `entry` = 48990;

DELETE FROM `creature_template_movement` WHERE `CreatureId` = 48324;
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(48324, 1, 0, 2, 0, NULL, NULL);

DELETE FROM `vehicle_template_accessory` WHERE `EntryOrAura` = 48324 AND `accessory_entry` = 48990 AND `seat_id` = 0;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 48324 AND `spell_id` = 75953;
