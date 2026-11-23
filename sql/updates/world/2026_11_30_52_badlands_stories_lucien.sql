-- Badlands, The Day that Deathwing Came: The Real Story (27714): Lucien's story. Accepting it puts the player in Lucien 47080
-- (vehicle 1239) at the camp under a cloudy sky: Deathwing flies into the clouds, Lucien narrates and yells, then the player is
-- Lucien with Shrink the World (grow into a giant) and Search Cloud (five of the nine clouds over the Badlands); the sun comes,
-- clicking it puts the Cowardly Deathwing in his hand and he throws him to Kalimdor (zone_badlands_stories.cpp,
-- npc_badlands_lucien_story).
--
-- Sourced: Vehicle 1239 (7.3.5 DB2; Legion's template had VehicleId 0), the buttons 87743 + 87777 (wiki, comments), the summon
--   points of 87737 (the vehicle at the camp) and 86681 (the flying Deathwing) as MoP and both TDBs (Legion had none), Search
--   Cloud's cloud target (its DB2 effect 1 names 47097), the narration (BroadcastText 47121-47177, 46595; the wiki's transcript
--   gives the order).
-- Ours: the second condition of Search Cloud (ElseGroup 1, CONDITION_RELATION_TO the caster, RELATION_PASSENGER_OF): effect 0's
--   nearby-entry search (15 yd in 3D) finds none of the clouds, which float 43-72 yd above the ground, and in Legion a nearby
--   search that finds nothing fails the whole cast (Spell::SelectImplicitNearbyTargets); with the driver as the fallback target
--   the cast goes on and the script counts the search by the giant's reach (spell_badlands_search_cloud). MoP's (user-tested
--   there): the ScriptNames, the level-47 default of the vehicle, the text types, the sun's spot (spell_badlands_summon_the_sun).
-- Replaces Legion's creature_template 47080 VehicleId 0, level 1, spell1 / spell2 0, empty ScriptName (no vehicle at all), the
--   empty ScriptName of 46502 / 47103 and gameobject_template 206550 (The Sun: no script); no Legion row is deleted.

UPDATE `creature_template` SET `VehicleId` = 1239, `minlevel` = 47, `maxlevel` = 47, `spell1` = 87743, `spell2` = 87777, `AIName` = '', `ScriptName` = 'npc_badlands_lucien_story' WHERE `entry` = 47080;
-- the flying Deathwing and the Cowardly Deathwing: passive actors
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_badlands_tddc_actor' WHERE `entry` IN (46502, 47103);
-- The Sun: clicking it puts Deathwing in the giant's hand
UPDATE `gameobject_template` SET `AIName` = '', `ScriptName` = 'go_badlands_tddc_sun' WHERE `entry` = 206550;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 87777;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
  `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 87777, 0, 0, 31, 0, 3, 47097, 0, 0, 0, '', 'Search Cloud searches a Cloud'),
(13, 1, 87777, 0, 1, 33, 0, 1, 4, 0, 0, 0, '', 'Search Cloud: or the vehicle''s own passenger (no cloud within the core''s 15 yd)');

DELETE FROM `spell_target_position` WHERE `id` IN (87737, 86681);
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(87737, 0, -7126.47, -2713.7, 249.459, 5.43599),
(86681, 0, -7130.98, -2703.05, 324.403, 5.48208);

DELETE FROM `spell_script_names` WHERE (`spell_id`, `ScriptName`) IN ((87743, 'spell_badlands_shrink_the_world'), (87777, 'spell_badlands_search_cloud'), (87790, 'spell_badlands_summon_the_sun'));
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(87743, 'spell_badlands_shrink_the_world'),
(87777, 'spell_badlands_search_cloud'),
(87790, 'spell_badlands_summon_the_sun');

DELETE FROM `creature_text` WHERE `CreatureID` = 47080 AND `GroupID` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`,
  `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(47080, 0, 0, 'First of all, it wasn''t sunny out.  It was cloudy when Deathwing appeared.', 42, 0, 100, 0, 0, 0, 47121, 0, 0, 0, 'Lucien (TDDC 2) - story 1'),
(47080, 1, 0, 'The cowardly dragon must have seen me, because he turned away and flew into the clouds.', 42, 0, 100, 0, 0, 0, 47122, 0, 0, 0, 'Lucien (TDDC 2) - story 2'),
(47080, 2, 0, '"I''ll find you in those clouds, you worm!" I yelled.  "And then I''ll throw you to Kalimdor!"', 42, 0, 100, 0, 0, 0, 47124, 0, 0, 0, 'Lucien (TDDC 2) - story 3'),
(47080, 3, 0, 'I''ll find you in those clouds, you worm!', 14, 0, 100, 0, 0, 0, 47125, 0, 0, 0, 'Lucien (TDDC 2) - yell'),
(47080, 4, 0, 'And then I''ll throw you to Kalimdor!', 14, 0, 100, 0, 0, 0, 47126, 0, 0, 0, 'Lucien (TDDC 2) - yell'),
(47080, 5, 0, 'Luckily, I had been tinkering with my world-shrinking device.', 42, 0, 100, 0, 0, 0, 47123, 0, 0, 0, 'Lucien (TDDC 2) - story 4'),
(47080, 6, 0, 'I decided to keep shrinking the world until I could reach the clouds.$b$b|TInterface\\Icons\\inv_helmet_47.blp:32|t', 42, 0, 100, 0, 0, 0, 47127, 0, 0, 0, 'Lucien (TDDC 2) - story 5'),
(47080, 7, 0, 'Once the world was small enough, I started to hunt for Deathwing in the clouds.$b$b|TInterface\\Icons\\spell_frost_arcticwinds.blp:32|t', 42, 0, 100, 0, 0, 0, 47154, 0, 0, 0, 'Lucien (TDDC 2) - grown'),
(47080, 8, 0, 'Where are you, dragon?', 12, 0, 100, 0, 0, 0, 47170, 0, 0, 0, 'Lucien (TDDC 2) - search'),
(47080, 8, 1, 'Are you hiding in this cloud?', 12, 0, 100, 0, 0, 0, 47171, 0, 0, 0, 'Lucien (TDDC 2) - search'),
(47080, 8, 2, 'Lucien''s gonna getcha!', 12, 0, 100, 0, 0, 0, 47172, 0, 0, 0, 'Lucien (TDDC 2) - search'),
(47080, 8, 3, 'Surprise, dragon!  Aw, shucks.', 12, 0, 100, 0, 0, 0, 47173, 0, 0, 0, 'Lucien (TDDC 2) - search'),
(47080, 8, 4, 'Where you at?', 12, 0, 100, 0, 0, 0, 47174, 0, 0, 0, 'Lucien (TDDC 2) - search'),
(47080, 8, 5, 'He can''t have gotten far...', 12, 0, 100, 0, 0, 0, 47175, 0, 0, 0, 'Lucien (TDDC 2) - search'),
(47080, 8, 6, 'When I find that dragon, I''m gonna throw him to Kalimdor.', 12, 0, 100, 0, 0, 0, 47176, 0, 0, 0, 'Lucien (TDDC 2) - search'),
(47080, 8, 7, 'I hate you, Deathwing.', 12, 0, 100, 0, 0, 0, 47177, 0, 0, 0, 'Lucien (TDDC 2) - search'),
(47080, 9, 0, 'I had searched every cloud, but I couldn''t find Deathwing.', 42, 0, 100, 0, 0, 0, 47163, 0, 0, 0, 'Lucien (TDDC 2) - five clouds'),
(47080, 10, 0, 'It was then that I realized: he was hiding in the sun.  I looked up.', 42, 0, 100, 0, 0, 0, 47164, 0, 0, 0, 'Lucien (TDDC 2) - the sun'),
(47080, 11, 0, 'The sun burned me bad, but I got my hands around his slimy neck.', 42, 0, 100, 0, 0, 0, 47166, 0, 0, 0, 'Lucien (TDDC 2) - caught'),
(47080, 12, 0, 'I summoned all my strength, faced west, and threw him to Kalimdor.', 42, 0, 100, 0, 0, 0, 47167, 0, 0, 0, 'Lucien (TDDC 2) - thrown'),
(47080, 13, 0, 'Hmm... I didn''t go this direction.  I think I''m telling the story wrong.', 42, 0, 100, 0, 0, 0, 46595, 0, 0, 0, 'Lucien (TDDC 2) - left the Badlands');
