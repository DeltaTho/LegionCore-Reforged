-- Badlands, The Day that Deathwing Came (27713): Theldurin's story. Accepting it puts the player in Theldurin 46466 (vehicle 1187)
-- at the camp: Deathwing flies over the Scar, Theldurin narrates and yells, then the player drives him down the trench with
-- Theldurin's Fist, punching Dang-Blasted Rock Elementals and rock walls, and punches Deathwing at the trench's end
-- (zone_badlands_stories.cpp, npc_badlands_theldurin_story).
--
-- Sourced: Vehicle 1187 (7.3.5 DB2: two camera seats and a control seat; Legion's template had VehicleId 0, so the start spell's
--   vehicle summon seated nobody), the button 86561 (wiki, comments), the summon points of 86557 (the vehicle at the camp) and
--   86628 (the flying Deathwing above it) as MoP and both TDBs (Legion had none, so both landed on the caster), the narration
--   (BroadcastText 46563-46570, 46577, 46595; the wiki's transcript gives the order). Legion's sniffed group 4 of 46466 (the punch
--   lines, with 51086) stays and is used; "P-p-punch!" (46577) joins it as id 1.
-- Ours (MoP's, user-tested there): the ScriptNames, the level-47 default of the vehicle (TDB 4.4.2; the script gives it the
--   player's level, MoP 78e0f76c), the text types, the walls' 60 s autoClose (retail: open until respawn).
-- Ours also: the cone condition on 86563 (effects 0 and 2: only 46467).
-- Replaces Legion's creature_template 46466 VehicleId 0, level 1, spell1 0, empty ScriptName (no vehicle at all), the empty
--   ScriptName of 46471 / 46484 and gameobject_template 206108 Data2 0 (a punched wall never closed again); no Legion row is deleted.

UPDATE `creature_template` SET `VehicleId` = 1187, `minlevel` = 47, `maxlevel` = 47, `spell1` = 86561, `AIName` = '', `ScriptName` = 'npc_badlands_theldurin_story' WHERE `entry` = 46466;
-- Deathwing (trench end and pillar): stands, never fights, takes no damage
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_badlands_tddc_deathwing' WHERE `entry` = 46471;
-- the flying Deathwing: a passive actor
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_badlands_tddc_actor' WHERE `entry` = 46484;
-- a punched wall closes again after 60 s for the next teller
UPDATE `gameobject_template` SET `Data2` = 60000 WHERE `entry` = 206108;

-- the punch's cone and knockback (86563 effects 0 and 2, TARGET_UNIT_CONE_ENEMY_104) hit only the Dang-Blasted Rock Elementals:
-- two players of opposite factions telling the story at once share its bit, and 450 % of maximum health would kill the other's
-- Theldurin (ours)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 86563;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
  `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 5, 86563, 0, 0, 31, 0, 3, 46467, 0, 0, 0, '', 'TDDC 1: Knockback Elemental cone hits only Dang-Blasted Rock Elementals');

DELETE FROM `spell_target_position` WHERE `id` IN (86557, 86628);
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(86557, 0, -7126.47, -2713.7, 249.459, 5.43599),
(86628, 0, -7130.98, -2703.05, 324.403, 5.43599);

DELETE FROM `spell_script_names` WHERE `spell_id` = 86561 AND `ScriptName` = 'spell_badlands_theldurins_fist';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(86561, 'spell_badlands_theldurins_fist');

DELETE FROM `creature_text` WHERE `CreatureID` = 46466 AND (`GroupID` IN (0, 1, 2, 3, 5, 6, 7, 9, 10) OR (`GroupID` = 4 AND `ID` = 1));
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`,
  `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(46466, 0, 0, 'I remember it well.  It was a bright, shiny day...', 42, 0, 100, 0, 0, 0, 46563, 0, 0, 0, 'Theldurin (TDDC 1) - story 1'),
(46466, 1, 0, 'I was just mindin'' my own business, when all of a sudden, Deathwing appeared!', 42, 0, 100, 0, 0, 0, 46564, 0, 0, 0, 'Theldurin (TDDC 1) - story 2'),
(46466, 2, 0, 'I said to myself, "I''m gonna punch that dragon in the face!"', 42, 0, 100, 0, 0, 0, 46565, 0, 0, 0, 'Theldurin (TDDC 1) - story 3'),
(46466, 3, 0, 'I''m gonna punch that dragon in the face!', 14, 0, 100, 0, 0, 0, 46566, 0, 0, 0, 'Theldurin (TDDC 1) - yell'),
(46466, 10, 0, 'Unfortunately, the cataclysm had knocked loose a bunch of angry elementals.', 42, 0, 100, 0, 0, 0, 46567, 0, 0, 0, 'Theldurin (TDDC 1) - story 4'),
(46466, 5, 0, '"You dang-blasted rock elementals!", I said.  "I''ll punch you too!"', 42, 0, 100, 0, 0, 0, 46568, 0, 0, 0, 'Theldurin (TDDC 1) - story 5'),
(46466, 6, 0, 'You dang-blasted rock elementals!', 14, 0, 100, 0, 0, 0, 46569, 0, 0, 0, 'Theldurin (TDDC 1) - yell'),
(46466, 7, 0, 'I''ll punch you too!', 14, 0, 100, 0, 0, 0, 46570, 0, 0, 0, 'Theldurin (TDDC 1) - yell'),
(46466, 4, 1, 'P-p-punch!', 12, 0, 100, 0, 0, 0, 46577, 0, 0, 0, 'Theldurin (TDDC 1) - punch'),
(46466, 9, 0, 'Hmm... I didn''t go this direction.  I think I''m telling the story wrong.', 42, 0, 100, 0, 0, 0, 46595, 0, 0, 0, 'Theldurin (TDDC 1) - left the Badlands');
