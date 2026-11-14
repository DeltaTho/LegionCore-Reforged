-- Rise, Godfrey (27472): "Stand by Lady Sylvanas Windrunner as she initiates Lord Godfrey and his men." Legion completed it the
-- moment it was accepted (Sylvanas 45525's SmartAI: on accept -> kill credit 45617), with no scene. Accepting it now casts
-- Summon Forsaken Front Actors (85149): Sylvanas, Cromush, the three val'kyr and the bodies of Godfrey, Walden and Ashbury appear
-- as the player's own actors (SummonProperties 3025, personal) on the spots of the camp around Godfrey's body, whose named NPCs
-- make way (phase 284, 2026_11_14_32). Arthura raises the three, they take their undead forms (85198/85200/85201) and stand, the
-- scene of broadcast_text 45740-45751 plays (speakers as on warcraft.wiki.gg) and Sylvanas gives the credit (Godfrey Kill Credit
-- 85177 has implicit target 92 in both builds, which Legion resolves as the selected/explicit target, not the summoner: the
-- script credits 45617 directly). The aura of 85149 brings the actors back for a scene that was cut short; its spell_area row
-- (quest incomplete) gives it again on entering the Forsaken Front or logging in, and takes it away on any status change: at
-- the credit the actors leave and the camp after Rise, Godfrey (278/191) takes their place; on abandoning they leave and the camp
-- around the body returns. The reward spell Cancel 85149 (85206) then finds nothing left. Ported from MoP 986_38 and its C++;
-- the timings are ours.
-- Replaces Legion's smart_scripts 45525 id 0 (instant credit on accept; no source has the quest end without the scene) and
-- gives Sylvanas 45525 the C++ script (she also completes The Great Escape for a player whose flight was cut short).
-- Legion lacked the summons' destinations (spell_target_position for 85150-85157: the actors would appear on the player).
-- High Warlord Cromush of this scene is 45612 (Summon Cromush 85151, fixed in the DB2). Legion's UWOW data played The Warchief
-- Cometh's Cromush with 45612; the north section moves that scene to 44640 (retail's) and deletes 45612's SmartAI rows and texts
-- 0/1, leaving its AIName SmartAI. This file does not touch 45612's template: the scene's script gives the player's own Cromush
-- the actor AI as soon as he is summoned (whatever rows 45612 has), and his line is a new text group 2.
UPDATE `quest_template_addon` SET `SourceSpellID`=85149 WHERE `ID`=27472;

DELETE FROM `smart_scripts` WHERE `entryorguid`=45525 AND `source_type`=0 AND `id`=0;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_silverpine_sylvanas_forsaken_front' WHERE `entry`=45525;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_silverpine_sylvanas_rise_godfrey' WHERE `entry`=45605;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_silverpine_forsaken_front_actor' WHERE `entry` IN (45606, 45607, 45608, 45609, 45610, 45611);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (85149, 85197) AND `ScriptName` LIKE 'spell\_silverpine\_%';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(85149, 'spell_silverpine_summon_forsaken_front_actors'),
(85197, 'spell_silverpine_raise_forsaken_actors');

DELETE FROM `spell_area` WHERE `spell`=85149 AND `area`=5387;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(85149, 5387, 27472, 0, 0, 0, 0, 0, 2, 1, 8, 0);

-- Where the actors appear: the spots of the camp around Godfrey's body (MoP's spell_target_position rows)
DELETE FROM `spell_target_position` WHERE `id` BETWEEN 85150 AND 85157;
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(85150, 0, -183.023, 1275.56, 46.3745, 0),
(85151, 0, -180.2, 1280.6, 45.8329, 0),
(85152, 0, -193.288, 1282.37, 42.8246, 0),
(85153, 0, -194.351, 1269.23, 45.1189, 0),
(85154, 0, -203.306, 1275.54, 43.1806, 0),
(85155, 0, -197.398, 1279.18, 39.6435, 0),
(85156, 0, -198.587, 1275.19, 40.0797, 0),
(85157, 0, -198.326, 1271.96, 40.9007, 0);

-- As the camp around Godfrey's body: Sylvanas on her horse, the three dead, the val'kyr hovering
DELETE FROM `creature_template_addon` WHERE `entry` IN (45605, 45606, 45607, 45608, 45609, 45610, 45611);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(45605, 0, 29257, 0, 1, 0, ''),
(45606, 0, 0, 0, 1, 0, '29266'),
(45607, 0, 0, 0, 1, 0, '29266'),
(45608, 0, 0, 0, 1, 0, '29266'),
(45609, 0, 0, 33554432, 1, 0, ''),
(45610, 0, 0, 33554432, 1, 0, ''),
(45611, 0, 0, 33554432, 1, 0, '');
-- the val'kyr actors and the static val'kyr of 2026_11_14_32 hover (Legion already has Flight 2 for 45611, 45585, 45627: kept;
-- MoP 986_77 would have overwritten those two with Flight 1)
DELETE FROM `creature_template_movement` WHERE `CreatureId` IN (45583, 45584, 45609, 45610, 45625);
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(45583, 0, 0, 1, 0, 0, NULL),
(45584, 0, 0, 1, 0, 0, NULL),
(45609, 0, 0, 1, 0, 0, NULL),
(45610, 0, 0, 1, 0, 0, NULL),
(45625, 0, 0, 1, 0, 0, NULL);

-- Speakers as on warcraft.wiki.gg. Cromush's line is group 2: groups 0/1 of 45612 are Legion's Warchief Cometh lines (see above).
DELETE FROM `creature_text` WHERE `CreatureID` IN (45605, 45606);
DELETE FROM `creature_text` WHERE `CreatureID`=45612 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(45605, 0, 0, 'Rise, Lord Vincent Godfrey. Be reborn as an instrument of my vengeance!', 12, 0, 100, 0, 0, 0, 45740, 0, 0, 0, 'Lady Sylvanas Windrunner - Rise, Godfrey'),
(45605, 1, 0, 'You live to serve me, Godfrey. Together we will crush the worgen uprising and retake Gilneas for the Forsaken.', 12, 0, 100, 0, 0, 0, 45742, 0, 0, 0, 'Lady Sylvanas Windrunner - Rise, Godfrey'),
(45605, 2, 0, 'Yes, of course...', 12, 0, 100, 0, 0, 0, 45744, 0, 0, 0, 'Lady Sylvanas Windrunner - Rise, Godfrey'),
(45605, 3, 0, 'Prepare your men. The Gilneas Liberation Front amasses at the Greymane Wall. Soon their reinforcements from Stormwind will arrive. We haven''t a minute to waste.', 12, 0, 100, 0, 0, 0, 45748, 0, 0, 0, 'Lady Sylvanas Windrunner - Rise, Godfrey'),
(45605, 4, 0, 'Armor, weapons, whatever you may need, you will find at the supply depot behind me. Go now.', 12, 0, 100, 0, 0, 0, 45750, 0, 0, 0, 'Lady Sylvanas Windrunner - Rise, Godfrey'),
(45605, 5, 0, 'Once again you have impressed me, $n. Without your aid, we would have not made it this far. Walk with me...', 12, 0, 100, 0, 0, 0, 45751, 0, 0, 0, 'Lady Sylvanas Windrunner - Rise, Godfrey'),
(45606, 0, 0, 'I live again...', 12, 0, 100, 0, 0, 0, 45741, 0, 0, 0, 'Lord Godfrey - Rise, Godfrey'),
(45606, 1, 0, 'The irony of what I have become is not lost upon me, Lady Sylvanas.', 12, 0, 100, 0, 0, 0, 45745, 0, 0, 0, 'Lord Godfrey - Rise, Godfrey'),
(45606, 2, 0, 'Though as I have always said, better dead than worgen.', 12, 0, 100, 0, 0, 0, 45746, 0, 0, 0, 'Lord Godfrey - Rise, Godfrey'),
(45606, 3, 0, 'Or in this case, better undead than worgen.', 12, 0, 100, 0, 0, 0, 45747, 0, 0, 0, 'Lord Godfrey - Rise, Godfrey'),
(45606, 4, 0, 'As you wish, Banshee Queen.', 12, 0, 100, 0, 0, 0, 45749, 0, 0, 0, 'Lord Godfrey - Rise, Godfrey'),
(45612, 2, 0, 'For the Horde...', 12, 0, 100, 0, 0, 0, 45743, 0, 0, 0, 'High Warlord Cromush - Rise, Godfrey');
