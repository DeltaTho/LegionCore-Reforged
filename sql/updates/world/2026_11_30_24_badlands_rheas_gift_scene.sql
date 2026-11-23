-- The Hidden Clutch: Rheastrasza's Gift 27858 (Alliance) / 27898 (Horde) plays as Deathwing's camera scene, and completes.
--
-- Before this nothing gave the Gift's objective ("Wait for Rhea to retrieve the egg", kill credit 46654): no script, no SmartAI;
-- the RG spells had no spell_target_position, the RG Event Camera 46958 had VehicleId 0 (seats nobody). The quest stayed open,
-- Devastation 27930 never came, and the zone's finale could not be played. Legion already had the log turn-in (Flags 0x310008:
-- AUTOCOMPLETE) and Devastation as RewardNextQuest (AUTO_ACCEPT); 7.3.5 has no scene, movie or conversation for it (no
-- SceneScriptPackage, no play-scene effect in the RG block 87433-87462, no ConversationLine with BT 46974-46983).
-- The scene is C++ (zone_badlands_rhea.cpp): player_badlands_rheas_gift (PlayerScript: OnQuestAccept of 27858 / 27898 near the
-- Clutch Rhea starts it, OnLogin credits a logout mid-scene), npc_badlands_rg_camera (46958, Vehicle 1230: the shots), npc_
-- badlands_rg_actor (46955 Rhea, 46956 the player's copy, 46957 Deathwing), spell_badlands_rg_mirror_image (87439) and
-- spell_badlands_rg_master_force_phase (87436: hides the rider from others), spell_badlands_rg_cancel_phase_and_teleport (87437:
-- the end spell sets down at the bushes only a player still near them on map 0).
-- This file: the script bindings, the camera's vehicle, the actors' lines, the summon spots, the copy spell's target.
-- Sourced: the sequence and lines (comments 2010-11-30 [+19], 2011-07-30 [+8]; wiki 27858 / 27898 / 27930 notes); BT 46974-46983
--   with their emotes and say / yell; the RG spells (7.3.5 = 5.4.8); Vehicle 1230 with seats 8861 / 8862 / 8865 and CameraModes
--   90 / 91 / 94 (7.3.5 = 5.4.8); the spell_target_position spots (MoP's rows; 87433-87442 identical in both TDBs).
-- Ours (as MoP 1215cd3e, 7104d17c, f34de3e5, 85831fd2, 015eadd2): timings, flights, Rhea's end, the camera and copy on the
--   invisible display only (both had 11686 InvisibleStalker and 22903 RocketChicken at equal chance: the chicken showed in about
--   half the scenes).
-- Not ported from MoP: quest flag 0x10000 (Legion has it), quest_template_addon.ScriptName (no such column: PlayerScript),
--   spell_custom_attribute DONT_SAVE on 87436 (no such table: the login hook removes the aura), flags_extra 0x200 on 46957 (in
--   Legion 0x200 is CREATURE_FLAG_EXTRA_PERSONAL_LOOT: the script keeps him aloft with KeepAloft instead).
-- Ported-From: MoP 5.4.8 1215cd3e "Scripts/Badlands: Play Rheastrasza's Gift as Deathwing's camera scene"
-- Ported-From: MoP 5.4.8 7104d17c "Scripts/Badlands: Aim the Gift's camera at Deathwing without a beam"
-- Ported-From: MoP 5.4.8 f34de3e5 "DB/Creature: Give the Gift's camera and the player's copy only the invisible model"
-- Ported-From: MoP 5.4.8 85831fd2 "Scripts/Badlands: Take the Gift's camera out of Deathwing's breath and body"
-- Ported-From: MoP 5.4.8 015eadd2 "Scripts/Badlands: Let the Gift's Deathwing fly off with his flying animation"

UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_badlands_rg_actor' WHERE `entry` IN (46955, 46956, 46957);
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_badlands_rg_camera', `VehicleId` = 1230 WHERE `entry` = 46958;

UPDATE `creature_template_wdb` SET `Displayid2` = 0 WHERE `Entry` IN (46956, 46958) AND `Displayid1` = 11686;

DELETE FROM `creature_text` WHERE `CreatureID` IN (46955, 46957);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(46955, 0, 0, 'I''ll just leave this right here.', 12, 0, 100, 432, 0, 0, 46974, 0, 0, 0, 'Rhea - Rheastrasza''s Gift, the note'),
(46955, 1, 0, 'Now to get the egg...', 12, 0, 100, 0, 0, 0, 46975, 0, 0, 0, 'Rhea - Rheastrasza''s Gift, to the egg'),
(46955, 2, 0, 'How''s my little baby doing?', 12, 0, 100, 4, 0, 0, 46976, 0, 0, 0, 'Rhea - Rheastrasza''s Gift, the egg'),
(46955, 3, 0, 'No... it''s... it''s you!  NO!', 12, 0, 100, 0, 0, 0, 46977, 0, 0, 0, 'Rhea - Rheastrasza''s Gift, sees Deathwing (cower state by script)'),
(46955, 4, 0, 'Yes.  Just... just show mercy to the egg.', 12, 0, 100, 0, 0, 0, 46981, 0, 0, 0, 'Rhea - Rheastrasza''s Gift, mercy'),
(46957, 0, 0, 'You impetuous little whelp... I know exactly what you and the mortal are up to.', 12, 0, 100, 1, 0, 0, 46979, 0, 0, 0, 'Deathwing - Rheastrasza''s Gift'),
(46957, 1, 0, 'Are you ready to die, dragon?', 12, 0, 100, 6, 0, 0, 46980, 0, 0, 0, 'Deathwing - Rheastrasza''s Gift'),
(46957, 2, 0, 'Mercy?!', 14, 0, 100, 5, 0, 0, 46982, 0, 0, 0, 'Deathwing - Rheastrasza''s Gift'),
(46957, 3, 0, 'THERE IS NO MERCY!  YOU WILL BURN FOR THIS, DRAGON!', 14, 0, 100, 0, 0, 0, 46983, 0, 0, 0, 'Deathwing - Rheastrasza''s Gift');

-- The RG spells' DEST_DB spots (Legion: one row per spell, no effIndex; 87437's teleport is its effect 1). Without them a DEST_DB
-- summon lands on the caster. The script casts 87434, 87435 (through 87436) and 87437; it summons Rhea, Deathwing and the egg
-- itself at the 87433 / 87442 / 87460 spots (the same numbers in zone_badlands_rhea.cpp); those rows serve any other cast.
DELETE FROM `spell_target_position` WHERE `id` IN (87433, 87434, 87435, 87437, 87442, 87456, 87460);
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(87433, 0, -6482.25, -2446.47, 306.276, 5.10554),   -- RG: Summon Rhea (cave mouth; the camera summons its actor here itself)
(87434, 0, -6534.23, -2388.45, 295.384, 4.24961),   -- RG: Summon Player Mirror Image (the bushes)
(87435, 0, -6534.23, -2394.83, 293.107, 5.52589),   -- RG: Summon Camera
(87437, 0, -6534.23, -2388.45, 295.384, 4.24962),   -- RG: Cancel Phase and Teleport (set down at the bushes)
(87442, 0, -6487.35, -2434.16, 299.438, 5.18188),   -- RG: Summon Deathwing (cave entrance; likewise)
(87456, 0, -6473.53, -2480.86, 306.782, 0.138633),  -- RG: Summon Note (unused by the script; the static note stands here)
(87460, 0, -6467.92, -2481.08, 305.677, 1.88223);   -- RG: Summon Egg (only its spot is used)

-- 87439 RG: Mirror Image Aura: its three effects (TARGET_UNIT_NEARBY_ENTRY) on the Player Mirror Image; the script narrows it to
-- the caster's own copy
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 87439;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 7, 87439, 0, 0, 31, 0, 3, 46956, 0, 0, 0, '', 'RG: Mirror Image Aura - target Player Mirror Image');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (87436, 87437, 87439);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(87436, 'spell_badlands_rg_master_force_phase'),
(87437, 'spell_badlands_rg_cancel_phase_and_teleport'),
(87439, 'spell_badlands_rg_mirror_image');
