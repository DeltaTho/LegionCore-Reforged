-- Light's Hope Chapel / Badlands, Fuselight, Ho! 27762: The Uncrashable beside Gek Nozzlerocket flies the player to
-- Fuselight-by-the-Sea (spell_badlands_rocket_ride_to_badlands, npc_badlands_uncrashable_rocket, player_badlands_uncrashable in
-- zone_badlands_fuselight.cpp).
--
-- What was wrong in Legion: The Uncrashable 48708 (spawn 339562 at Light's Hope, npcflag SPELLCLICK) had the spellclick 142902
-- "Rocket Ride to Badlands" behind CONDITION_QUESTTAKEN 27762, and a SmartAI "on spellclick teleport the player to Fuselight"
-- behind the same condition. QUESTTAKEN is true only for an incomplete quest (ConditionMgr.cpp), and 27762 has no objectives, so
-- it is complete on accept: nobody could ever click the rocket (Player::canSeeSpellClickOn hides the cursor) and the teleport never
-- ran. Behind it, the flying rocket 48766 had VehicleId 0 (a vehicle summon seats nobody without a vehicle kit), no script, no
-- route, and UWOW's accessory pilot row would have taken the only usable seat before the player boarded.
-- What the player sees now (sourced: Wowhead comments of 27762, 48708, 48766, 48837 and the wiki; MoP dossier fuselight F-27762-1
-- and Second pass 2): with Fuselight, Ho! in his log he right-clicks The Uncrashable; the client asks to confirm the Rocket Ride to
-- Badlands (142902's SHOW_CONFIRMATION_PROMPT aura makes 87956 a temporary spell: AuraEffect::HandleShowConfirmationPrompt); on
-- yes a rocket appears beside it with Gobby Nozzlerocket at the controls, he sits behind him and cannot get off; it lifts over the
-- walls of Light's Hope and flies south for about five minutes over the Hinterlands, the Arathi Highlands, the Wetlands (not the
-- Twilight Highlands), Loch Modan and the gorge into the Badlands, with speed bursts between zones, discovering the areas below,
-- and sets him down by Eddie Flofizzle at Fuselight-by-the-Sea. Nobody can shoot it down. One way.
-- Ours (no TDB has a vehicle, path or script for 48766; as MoP, smoke-tested there): vehicle 1364 (The Bogpaddle Bullet's, same
--   rocket model 31992: seat 9198 pilot, seat 9199 passenger without exit), the route and speeds, the landing spot, the flags, the
--   flight movement row (Creature::UpdateMovementFlags turns gravity back on without one), the login set-down.
-- Kept from Legion: npc_spellclick_spells (48708, 142902) and its condition (18, 48708, 142902, QUESTTAKEN 27762) as ElseGroup 0;
--   a QUEST_COMPLETE 27762 row is added as ElseGroup 1, so the click works with the quest in the log, complete or not.
-- Ported-From: MoP 5.4.8 104353d0 "Scripts/Badlands: Build The Uncrashable's rocket ride to Fuselight"
-- Ported-From: MoP 5.4.8 0a9582a1 "DB/Creature: Let The Uncrashable at Light's Hope start the rocket ride"
-- Ported-From: MoP 5.4.8 3a63d8ea "Scripts/Badlands: Seat Gobby on The Uncrashable after the player"
-- Legion rows removed or overwritten:
--   * smart_scripts (48708, 0, id 0) "on spellclick - tele player" (-6651.77, -4755.8, 7.63), its condition (22, 1, 48708,
--     QUESTTAKEN 27762) and AIName 'SmartAI' -> '' on 48708: UWOW's stand-in for the ride; it never ran (QUESTTAKEN, above), and run
--     alongside the ride it would pull the player out of the rocket at Light's Hope. The sources describe a five-minute flight.
--   * vehicle_template_accessory (48766, 48837, seat 0, minion, summontype 8) and npc_spellclick_spells (48766, 46598) and
--     (48766, 75953), UWOW's pair, dead until now (VehicleId 0): Vehicle::Reset installs the accessory when the rocket is summoned,
--     before the player is seated; a pilot in the only usable seat leaves no free usable seat, so the player's ride aura and the
--     pilot's cannot stack (Aura::CanStackWith, SPELL_AURA_CONTROL_VEHICLE) and the pilot loses his seat (MoP smoke test: the rocket
--     flew without Gobby). The script seats the player first, then Gobby. The spellclick rows (user_type 0 = anyone, add_npc_flag 1) would also let any bystander
--     click another player's rocket and take its pilot seat. Removed together (ObjectMgr::LoadVehicleTemplateAccessories refuses an
--     accessory whose vehicle has no spellclick row). Same treatment as The Bogpaddle Bullet 48324 (2026_11_27_45).
--   * creature_template 48766 VehicleId 0 -> 1364, ScriptName '' -> npc_badlands_uncrashable_rocket, unit_flags 0 -> 770
--     (NON_ATTACKABLE | IMMUNE_TO_PC | IMMUNE_TO_NPC); 48837 unit_flags 0 -> 33555202 (also NOT_SELECTABLE: "Gobby cannot be
--     targeted", 48837 comment 2010-11-28 [+7]).
--   * creature_template 48766 and 48837 faction 2401 -> 35 (both TDBs and mop_world: 35). FactionTemplate 2401 has EnemyGroup 12
--     (Horde and monsters): Gobby, summoned without SummonProperties, keeps his template faction (TempSummon::InitStats) and
--     would be a red, hostile pilot to every Horde rider (the EPL caravan's W2/W3 finding). The rocket takes the rider's faction
--     as a vehicle summon anyway; 35 on its template is for a summon without an owner.
-- DEPLOY: the ScriptNames must exist in the core at startup; ships with the C++ in the same commit.
-- Idempotent: DELETE + INSERT, absolute UPDATEs.

UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 48708;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 48708 AND `source_type` = 0 AND `id` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 48708;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 48708 AND `SourceEntry` = 142902 AND `ElseGroup` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 48708, 142902, 0, 1, 28, 0, 27762, 0, 0, 0, 0, '', 'The Uncrashable - Rocket Ride to Badlands also with Fuselight, Ho! complete (it completes on accept)');

UPDATE `creature_template` SET `VehicleId` = 1364, `faction` = 35, `AIName` = '', `ScriptName` = 'npc_badlands_uncrashable_rocket', `unit_flags` = 770 WHERE `entry` = 48766;
UPDATE `creature_template` SET `faction` = 35, `unit_flags` = 33555202 WHERE `entry` = 48837;

DELETE FROM `creature_template_movement` WHERE `CreatureId` = 48766;
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(48766, 1, 0, 2, 0, NULL, NULL);

DELETE FROM `vehicle_template_accessory` WHERE `EntryOrAura` = 48766 AND `accessory_entry` = 48837 AND `seat_id` = 0;
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 48766 AND `spell_id` IN (46598, 75953);

-- 142902's script removes a prompt aura left by an earlier decline before the click casts it again, so each click applies it
-- anew (and the client is asked again).
DELETE FROM `spell_script_names` WHERE (`spell_id` = 87956 AND `ScriptName` = 'spell_badlands_rocket_ride_to_badlands')
    OR (`spell_id` = 142902 AND `ScriptName` = 'spell_badlands_rocket_ride_prompt');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(87956, 'spell_badlands_rocket_ride_to_badlands'),
(142902, 'spell_badlands_rocket_ride_prompt');
