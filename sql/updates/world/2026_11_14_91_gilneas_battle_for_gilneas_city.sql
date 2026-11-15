-- Gilneas: The Battle for Gilneas City (24904) can be fought and completed.
-- 1. The quest completes on the battle credit alone (SpecialFlags 0 as in TDB 4.4.2/12.1 and MoP); Legion's 2 also
--    demanded an explored/event flag that nothing sets.
UPDATE `quest_template_addon` SET `SpecialFlags` = 0 WHERE `ID` = 24904;
-- 2. The Rapier of the Gilnean Patriots (provided by 24904) can be used during the battle: Legion's only spell_area row
--    for 71388 allowed it only at the Livery Outpost after the quest was rewarded (TDB and MoP have no row).
DELETE FROM `spell_area` WHERE `spell` = 71388 AND `area` = 4842;
-- 3. Lady Sylvanas Windrunner and King Genn Greymane are in Greymane Court for the finale (TDB 4.4.2 guids 257032,
--    257053, phase 187 = Legion mask 0x40000); Legion had no spawn of either.
DELETE FROM `creature` WHERE `guid` IN (146931401, 146931402);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`) VALUES
(146931401, 38469, 654, 4755, 4757, 1, 262144, '', 0, 0, -1678.06, 1611.81, 20.5728, 2.44346, 300, 0, 0, 0, 0, 0),
(146931402, 38470, 654, 4755, 4758, 1, 262144, '', 0, 0, -1757.59, 1675.88, 22.158, 5.6022, 300, 0, 0, 0, 0, 0);
-- 4. The battle tableau shows during the battle (TDB 4.4.2 puts all of it in phase 187 = 0x40000, spell 69485);
--    Legion's 0x10000 is granted by nothing. PENDING scope A (phasing.md).
UPDATE `creature` SET `phaseMask` = 262144 WHERE `map` = 654 AND `phaseMask` = 65536 AND `id` IN (38210, 38420, 38348, 38377, 38331, 38464);
-- 5. Legion's static Prince Liam 148114 (military district, 0x4000) goes: TDB 4.4.2's only 38218 is the battle leader at
--    the Livery Outpost gate (guid 256670, phase 187), which the C++ summons. In 0x4000 he stood alone in the empty military
--    district from 14386 on; in the battle stage he would stand 24 yd from Gorerot (level 83, hostile) and die every respawn,
--    and double the battle Liam at the jail. No creature_addon, formation, pool, event or SmartAI rows reference him.
DELETE FROM `creature` WHERE `guid` = 148114 AND `id` = 38218;
-- 5b. Legion's static Lorna 38426 at the cannons (148896, 0x4000) belongs to the battle stage: TDB 4.4.2 guid 256859, same
--    spot, phase 187 ("The villagers were thankful to have Emberstone back" follows Push Them Out, 24676). The battle's Liam
--    uses her at the military district instead of summoning a second Lorna on top of her.
UPDATE `creature` SET `phaseMask` = 262144 WHERE `guid` = 148896 AND `id` = 38426;
-- 6. Scripts (C++ in gilneas_battle.cpp, ported from MoP zone_gilneas.cpp GilneasBattle).
UPDATE `creature_template` SET `ScriptName` = 'npc_krennan_aranas_battle', `gossip_menu_id` = 11061 WHERE `entry` = 38553;
UPDATE `creature_template` SET `ScriptName` = 'npc_prince_liam_greymane_battle' WHERE `entry` = 38218;
UPDATE `creature_template` SET `ScriptName` = 'npc_lady_sylvanas_gilneas' WHERE `entry` = 38469;
-- 7. Lady Sylvanas stays out of the players' reach until the battle's Liam reaches her (the C++ clears the flag then;
--    her respawn after the finale brings it back), as the fork's template had it.
UPDATE `creature` SET `unit_flags` = 256 WHERE `guid` = 146931401 AND `id` = 38469;
-- King Genn stays out of Greymane Court's fights (IMMUNE_TO_NPC) until Liam's march reaches the court; the C++ clears
-- the flag there and sets it again after the battle, so he can't be killed before the finale.
UPDATE `creature` SET `unit_flags` = 512 WHERE `guid` = 146931402 AND `id` = 38470;
-- 8. Krennan Aranas yells "It's time to join the fray" when Lorna gives the quest (Legion text 38553 group 0, BT 38513).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 37783 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37783 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37783, 0, 0, 0, '', 19, 0, 100, 0, 24904, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 19, 38553, 60, 0, 0, 0, 0, 0, 0, 'Lorna Crowley - On Quest 24904 Accept - Krennan Aranas yells "It''s time to join the fray"');
-- 9. Sylvanas' Shoot Liam (72116, TARGET_UNIT_NEARBY_ENTRY) hits the battle Liam.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 72116;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 72116, 0, 0, 31, 0, 3, 38218, 0, 0, 0, '', 'Shoot Liam - targets Prince Liam Greymane (battle)');
-- 10. Battle texts in the groups the C++ calls (MoP GilneasBattle order). Legion's rows for these six entries were an unkeyed
--     bag (every line ID 0, groups 1/3/4 mixed, German lines in the base table): replaced by the same broadcast texts
--     The English timer lines of Crowley 38415 (group 3 out of combat, 4 in combat) and Lorna 38426 (group 3), which
--     Legion's default AI plays (TEXT_GROUP_TIMER 3 / TEXT_GROUP_COMBAT_TIMER 4), are kept as they were; their German
--     duplicate in the base table is not.
--     (Legion sends text and sound from the BroadcastText). Liam 12-14 use the sounds of Legion's dying Liam 38474.
DELETE FROM `creature_text` WHERE `CreatureID` IN (38218, 38331, 38415, 38426, 38469, 38470);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(38218, 0, 0, 'The Forsaken think we''re weak.  A broken people.  They think we''ll roll over like a scared dog.', 14, 0, 100, 0, 0, 19623, 37888, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 1, 0, 'How wrong they are.  We will fight them in the fields until the last trench collapses and the last cannon is silenced.', 14, 0, 100, 0, 0, 19624, 37893, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 2, 0, 'We will fight them on the streets until the last shot is fired.  And when there''s no more ammunition, we''ll crush their skulls with the stones that pave our city.', 14, 0, 100, 0, 0, 19625, 37891, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 3, 0, 'We will fight them in the alleys, until our knuckles are skinned and bloody and our rapiers lay on the ground shattered.', 14, 0, 100, 0, 0, 19626, 37892, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 4, 0, 'And if we find ourselves surrounded and disarmed... wounded and without hope... we will lift our heads in defiance and spit in their faces.', 14, 0, 100, 25, 0, 19627, 37895, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 5, 0, 'But we will... NEVER SURRENDER!!!!!', 14, 0, 100, 0, 0, 19628, 37896, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 6, 0, 'FOR GILNEAS!!!', 14, 0, 100, 0, 0, 19651, 37897, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 7, 0, 'Drive them back!', 12, 0, 100, 0, 0, 0, 65756, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 8, 0, 'Push them back!', 12, 0, 100, 0, 0, 0, 38496, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 9, 0, 'Abominations are blocking the way towards the military district!  This won''t be easy.', 12, 0, 100, 0, 0, 19609, 38362, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 10, 0, 'You''re a sight for sore eyes, Lorna.  Let''s get those cannons manned!  The rest of you, lure the abominations into the open!', 14, 0, 100, 0, 0, 19610, 38345, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 11, 0, 'Crowley''s troops are up ahead!  Press on!', 14, 0, 100, 0, 0, 19611, 38360, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 12, 0, 'FATHER!!!', 14, 0, 100, 0, 0, 19612, 38369, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 13, 0, 'We did it, father...', 12, 0, 100, 0, 0, 20562, 38371, 0, 0, 0, 'Battle for Gilneas City'),
(38218, 14, 0, 'We took back our city... we took back...', 12, 0, 100, 0, 0, 20563, 38372, 0, 0, 0, 'Battle for Gilneas City'),
(38331, 0, 0, 'Gorerot crush puny worgen!!', 14, 0, 100, 0, 0, 23530, 38251, 0, 0, 0, 'Battle for Gilneas City'),
(38415, 0, 0, 'He''s too strong!  Use the catapults to bring him down!', 14, 0, 100, 0, 0, 19499, 38662, 0, 0, 0, 'Battle for Gilneas City'),
(38415, 1, 0, 'Let us join your father''s force''s, Liam.  They''ll need our help against Sylvanas.', 14, 0, 100, 0, 0, 19500, 38361, 0, 0, 0, 'Battle for Gilneas City'),
(38426, 0, 0, 'The villagers were thankful to have Emberstone back.  They brought us a little something to help against the Forsaken!', 12, 0, 100, 0, 0, 19684, 38322, 0, 0, 0, 'Battle for Gilneas City'),
(38469, 0, 0, 'Enough!', 14, 0, 100, 1, 0, 23517, 129681, 0, 0, 0, 'Battle for Gilneas City'),
(38469, 1, 0, 'Let''s see how brave Gilneas gets on without its stubborn leader!', 14, 0, 100, 0, 0, 0, 38368, 0, 0, 0, 'Battle for Gilneas City'),
(38469, 2, 0, 'Such a waste.  That arrow''s poison was not meant to be wasted on your whelp.  We''ll meet again, Genn!', 12, 0, 100, 0, 0, 0, 38370, 0, 0, 0, 'Battle for Gilneas City'),
(38470, 0, 0, 'Block their retreat, Liam!  We''ve got them right where we want them!', 14, 0, 100, 0, 0, 19725, 38364, 0, 0, 0, 'Battle for Gilneas City'),
(38470, 1, 0, 'SYLVANAS!!', 14, 0, 100, 0, 0, 19726, 38365, 0, 0, 0, 'Battle for Gilneas City'),
(38470, 2, 0, 'LIAM!!  NO!!!', 14, 0, 100, 0, 0, 19727, 38485, 0, 0, 0, 'Battle for Gilneas City'),
(38415, 3, 0, 'Let us join your father''s force''s, Liam.  They''ll need our help against Sylvanas.', 14, 0, 100, 0, 0, 19500, 38361, 152954, 152954, 0, 'Lord Darius Crowley - timer (Legion)'),
(38415, 4, 0, 'He''s too strong!  Use the catapults to bring him down!', 14, 0, 100, 0, 0, 19499, 38662, 1684, 1684, 0, 'Lord Darius Crowley - combat timer (Legion)'),
(38426, 3, 0, 'The villagers were thankful to have Emberstone back.  They brought us a little something to help against the Forsaken!', 12, 0, 100, 0, 0, 19684, 38322, 8140, 8140, 0, 'Lorna Crowley - timer (Legion)');
