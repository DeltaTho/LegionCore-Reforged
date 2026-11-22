-- Swamp of Sorrows, the Baron's Cannons: Lil' Crazy Jerry fires you onto the Fortune's Fist (In With a Bang 27600), Lil' Crazy
-- Daisy across the zone to Baba Bogbrew (Baba Bogbrew 27740), and the frigate's Landward Cannon back to shore.
-- Ships with the C++ commit (zone_swamp_of_sorrows_bogpaddle.cpp: npc_bogpaddle_cannon_kid, npc_bogpaddle_barons_cannon,
-- go_bogpaddle_landward_cannon, player_bogpaddle_cannon_flight): without it Jerry and Daisy have no AI and the cannons none.
--
-- What was wrong in Legion [V world_legion]:
-- - Jerry 46245 had a UWOW menu of his own (46245, no gossip_menu row, so "Greetings, $N") with "Let's do this!" (BT 107172)
--   whose SmartAI teleported the player onto the deck. No cannon, no flight.
-- - Daisy 46503 had gossip_menu_id 0: her menu 12132 and its option exist, nothing showed them; Baba was reachable only on foot.
-- - The Landward Cannon 206679 was not spawned (MoP and LoA have it on the deck; its menu 12292 and option exist in Legion):
--   the only way back was a 400 yd swim.
-- - The cannons 45873 / 46504 / 47538 have VehicleId 0 (the summon spells' vehicle branch seats nobody), and 85565 / 86685
--   (TARGET_DEST_DB) have no spell_target_position (the cannon would appear on the caster); 88633 (TARGET_DEST_NEARBY_ENTRY, no
--   conditions) takes spell_target_position first in Legion (Spell::SelectImplicitNearbyTargets) and has none either.
-- What the player sees now: Jerry "Do you know my dad?" and, while In With a Bang is in the log, "Load me into that cannon,
--   boy!"; Daisy "Dad lets me shoot things!" and, while Baba Bogbrew is held, "Your dad says to fire me across the bay."; on the
--   deck the Landward Cannon "I'll get in and fire it! What could go wrong?" for anyone. Each puts you hidden in The Baron's
--   Cannon for a few seconds and shoots you on an arc to the deck / Baba / Jerry (event brief, dossier A section 3).
-- Sourced: menu 12292, the options of 12099 / 12132 / 12292 and their broadcast texts 46336 / 46892 / 47776 (both TDBs; Legion
--   has the rows); spells 85565 / 86685 / 88633 summoning 45873 / 46504 / 47538 with SummonProperties 161 (Control 4 = vehicle, 7.3.5
--   DB2), spell_target_position of 85565 / 86685 (both TDBs = MoP); vehicle 1151 = 'The Baron's Cannon' 47538 (one seat 8638,
--   7.3.5 VehicleSeat flags 0x2110216); the Landward Cannon's spot (MoP / LoA spawn 183042; no TDB spawns the frigate).
-- Ours: menus 12099 for Jerry and 12132 for Daisy (inferred from the option texts; no TDB assigns them); Daisy's ride as one
--   jump of about 680 yd (unverified on Legion's spline code, U-A3: watch the arc in the first test); VehicleId 1151 on 45873 / 46504 (0 in both TDBs, unsniffed); spell_target_position of 88633 at the Landward Cannon (MoP
--   used a condition-13 row naming the object; no TDB has either); the conditions (Legion's own Jerry condition was "27600
--   taken", kept; Daisy's "27740 taken or complete": it completes on accept); the ScriptNames.
-- Legion rows removed or overwritten (reason): smart_scripts 46245 id 0 (the GOSSIP_SELECT teleport: replaced by the cannon) and
--   creature_template 46245 AIName 'SmartAI' -> '', ScriptName -> npc_bogpaddle_cannon_kid, gossip_menu_id 46245 -> 12099 (the
--   inferred menu; menu 46245's option, its condition 15/46245 and frFR locale stay as unused rows); 46503 gossip_menu_id 0 ->
--   12132, ScriptName; creature_template 45873 / 46504 / 47538 VehicleId 0 -> 1151, ScriptName; gameobject_template 206679
--   ScriptName. Legion's spellclick rows (45873 / 47538, 43671) stay.
-- Ported-From: MoP 5.4.8 678cfaa5 "Scripts/SwampOfSorrows: Fire the player from the Baron's Cannons to the frigate, to Baba
--   Bogbrew and back to shore".
-- Idempotent: absolute UPDATEs, DELETE + INSERT.

UPDATE `creature_template` SET `gossip_menu_id` = 12099, `AIName` = '', `ScriptName` = 'npc_bogpaddle_cannon_kid' WHERE `entry` = 46245;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 46245 AND `source_type` = 0;
UPDATE `creature_template` SET `gossip_menu_id` = 12132, `AIName` = '', `ScriptName` = 'npc_bogpaddle_cannon_kid' WHERE `entry` = 46503;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (12099, 12132, 12292);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12099, 0, 0, 0,  9, 0, 27600, 0, 0, 0, 0, '', 'Lil'' Crazy Jerry - cannon option while In With a Bang is taken'),
(15, 12132, 0, 0, 0,  9, 0, 27740, 0, 0, 0, 0, '', 'Lil'' Crazy Daisy - cannon option while Baba Bogbrew is taken'),
(15, 12132, 0, 0, 1, 28, 0, 27740, 0, 0, 0, 0, '', 'Lil'' Crazy Daisy - cannon option while Baba Bogbrew is complete');

UPDATE `creature_template` SET `VehicleId` = 1151, `AIName` = '', `ScriptName` = 'npc_bogpaddle_barons_cannon' WHERE `entry` IN (45873, 46504, 47538);

DELETE FROM `spell_target_position` WHERE `id` IN (85565, 86685, 88633);
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(85565, 0, -10167.2, -4182.98, 22.7538, 0),
(86685, 0, -10226.8, -4154.04, 23.043,  0),
(88633, 0, -9969.2,  -4539.75, 11.6994, 0);

UPDATE `gameobject_template` SET `AIName` = '', `ScriptName` = 'go_bogpaddle_landward_cannon' WHERE `entry` = 206679;
DELETE FROM `gameobject` WHERE `guid` = 25947000;
INSERT INTO `gameobject` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `position_x`, `position_y`, `position_z`, `orientation`, `rotation0`, `rotation1`, `rotation2`, `rotation3`, `spawntimesecs`, `animprogress`, `state`) VALUES
(25947000, 206679, 0, 8, 5718, 1, 1, '', -9969.2, -4539.75, 11.6994, 2.09439, 0, 0, 0.866025, 0.500001, 300, 255, 1);
