-- Swamp of Sorrows, Remember the Light 24913: the private scene's data (the scene itself: npc_rtl_exodar_portal and
-- npc_rtl_scene_actor, zone_swamp_of_sorrows_harborage.cpp). Ships only with that script: the spell_area rows below hide the resident
-- Avuun and Magtoor from a player with the quest in progress, and only the script's copies stand in for them.
--
-- Replaces Legion's public SmartAI scene (Avuun 17127 ids 0-4, Velen 46986 ids 0-11, Magtoor 1776 ids 0-2): every accept summoned
-- another public Velen whose lines everyone in the house heard, the lines were machine-translated English without broadcast ids
-- (and their frFR copies), there was no portal, no unction, Velen vanished in place and the (permanently invisible) resident
-- Magtoor was despawned for everyone. Replaces Legion's spell_area 49416 @ 657 keyed on The Harborage 27918 (status 74), which
-- hid Avuun, the giver of the whole Harborage chain and of Onward to the Blasted Lands, from everyone who had not taken that
-- optional breadcrumb (no TDB has a 49416/49417 row in 657; Wowhead 27919 2011-09-08 [+1]: "available for everyone ... just
-- level 54"), and would keep him visible during the scene.
--
-- Sourced: start spell 87530 (DB2 "Remember the Light - Master Summon Trigger"; the quest has QUEST_FLAGS_PLAYER_CAST_ON_ACCEPT
-- in 7.3.5; the scene plays on accept: wiki quest_24913 "On accept", Wowhead 24913 2010-12-18 [+20]); spell_target_position of
-- 87530/87534/87536/87538 (x/y/z both TDBs, orientations MoP's: the TDBs have NULL); the residents' template auras 49414 / 49415 + 99480 (both TDBs; already in Legion);
-- Magtoor's sniffed bytes1 (both TDBs: StandState 0, AnimTier 3, VisFlags 1 = Legion's 0x03010000, kept); the lines and their broadcast ids (wiki transcript; hotfixes_legion broadcast_text);
-- Extreme Unction / Rise to the Light on Magtoor (wiki).
-- Ours: the detection rows (who sees the residents when), the copies' levels and flags, ScriptNames, conditions.

-- Legion's public scene goes
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (17127, 46986, 1776) AND `source_type` = 0;
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` IN (17127, 1776);

-- Its machine-translated lines go (1776 group 0, bt 47051 "Yes...", is correct and stays; nothing says it any more)
DELETE FROM `creature_text` WHERE (`CreatureID` = 17127 AND `GroupID` IN (0, 1)) OR (`CreatureID` = 46986 AND `GroupID` BETWEEN 0 AND 5);
DELETE FROM `creature_text_locale` WHERE (`CreatureID` = 17127 AND `GroupID` IN (0, 1)) OR (`CreatureID` = 46986 AND `GroupID` BETWEEN 0 AND 5);

-- The scene's lines, said by the copies; sent to each viewer alone by the script (TalkToPlayer, which also plays the broadcast
-- texts' emotes 6, 5, 396, 273). Emote 0 in the rows, so no second gesture.
DELETE FROM `creature_text` WHERE (`CreatureID` = 47001 AND `GroupID` BETWEEN 0 AND 2) OR (`CreatureID` = 47004 AND `GroupID` = 0);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(47001, 0, 0, 'Even now, nothing. Why? Why would the Light forsake the innocent?', 12, 0, 100, 0, 0, 0, 47047, 0, 0, 0, 'Anchorite Avuun - Remember the Light'),
(47001, 1, 0, 'Prophet Velen!', 12, 0, 100, 0, 0, 0, 47048, 0, 0, 0, 'Anchorite Avuun - Remember the Light'),
(47001, 2, 0, '...thank you, Prophet. You have given both of us great comfort. I will continue my work, in faith and memory of Magtoor.', 12, 0, 100, 0, 0, 0, 47049, 0, 0, 0, 'Anchorite Avuun - Remember the Light'),
(46986, 0, 0, 'Some have spent decades meditating upon this mystery, Avuun. I do not wish the same fate upon you.', 12, 0, 100, 0, 0, 0, 47041, 0, 0, 0, 'Prophet Velen - Remember the Light'),
(46986, 1, 0, 'The Light wishes suffering on none, my child. But it does not reign unopposed in our realm.', 12, 0, 100, 0, 0, 0, 47042, 0, 0, 0, 'Prophet Velen - Remember the Light'),
(46986, 2, 0, 'Even now, the true battle between the forces of Light and Darkness approaches. We will all be called to join, and in the face of this conflict, all mortal suffering will be meaningless.', 12, 0, 100, 0, 0, 0, 47043, 0, 0, 0, 'Prophet Velen - Remember the Light'),
(46986, 3, 0, 'Magtoor, you have endured your plight bravely. Are you ready to return to the embrace of the Light?', 12, 0, 100, 0, 0, 0, 47044, 0, 0, 0, 'Prophet Velen - Remember the Light'),
(46986, 4, 0, 'Then may the Light save you and raise you up.', 12, 0, 100, 0, 0, 0, 47045, 0, 0, 0, 'Prophet Velen - Remember the Light'),
(46986, 5, 0, 'Remember, Avuun. Not all who wander are lost.', 12, 0, 100, 0, 0, 0, 47046, 0, 0, 0, 'Prophet Velen - Remember the Light'),
(47004, 0, 0, 'Yes...', 12, 0, 100, 0, 0, 0, 47051, 0, 0, 0, 'Magtoor - Remember the Light');

-- Who sees the residents in The Harborage: Avuun (invisibility 1, detection 49416) unless Remember the Light is in progress
-- (NONE | COMPLETE | REWARDED = 67); Magtoor (invisibility 2, detection 49417) only before it is taken (NONE = 1)
DELETE FROM `spell_area` WHERE `spell` IN (49416, 49417) AND `area` = 657;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(49416, 657, 24913, 0, 0, 0, 0, 0, 2, 1, 67, 0),
(49417, 657, 24913, 0, 0, 0, 0, 0, 2, 1, 1, 0);


-- The start spell: the player casts it on accept (QuestHandler.cpp:245-246); it summons the Exodar Portal, the scene's controller
UPDATE `quest_template_addon` SET `SourceSpellID` = 87530 WHERE `ID` = 24913;

-- Where the four summon spells put their creature (x/y/z both TDBs, orientations MoP's; Legion had none, so DEST_DB landed on
-- the caster). The script summons only the portal by spell; the copies stand on the residents' spawns, Velen at 87536's spot
DELETE FROM `spell_target_position` WHERE `id` IN (87530, 87534, 87536, 87538);
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(87530, 0, -10106, -2755.07, 25.3386, 6.09001),
(87534, 0, -10096.9, -2754.94, 25.4567, 4.55531),
(87536, 0, -10106, -2755.07, 25.3386, 6.09001),
(87538, 0, -10096.7, -2756.99, 26.3343, 2.9147);

-- The portal (not selectable, immune) and the actors Velen 46986, Avuun 47001, Magtoor 47004 (immune to players and NPCs)
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_rtl_exodar_portal', `unit_flags` = 33555200 WHERE `entry` = 46988;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_rtl_scene_actor', `unit_flags` = 768 WHERE `entry` IN (46986, 47001, 47004);
-- Levels as the ones they stand in for: Velen as the Exodar's Prophet Velen 17468 (93), Magtoor as the resident (55), Avuun as the
-- resident (45, scaling 40-60)
UPDATE `creature_template` SET `minlevel` = 93, `maxlevel` = 93 WHERE `entry` = 46986;
UPDATE `creature_template` SET `minlevel` = 55, `maxlevel` = 55 WHERE `entry` = 47004;
UPDATE `creature_template` SET `minlevel` = 45, `maxlevel` = 45 WHERE `entry` = 47001;
DELETE FROM `creature_template_scaling` WHERE `Entry` = 47001;
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`, `VerifiedBuild`) VALUES
(47001, 40, 60, 0, 0, 0, 0);
-- The Magtoor copy looks as the resident (bytes1 0x03010000 and Sleep 99480, both TDBs' resident row), so the swap does not snap;
-- the Avuun copy keeps Legion's / the TDBs' bytes1 0
UPDATE `creature_template_addon` SET `bytes1` = 50397184, `auras` = '99480' WHERE `entry` = 47004;

-- Extreme Unction 87524 and its tick Rise to the Light 87525 (TARGET_UNIT_NEARBY_ENTRY) find a Magtoor of the scene (conditions);
-- spell_rtl_extreme_unction picks this scene's one when two scenes overlap (creatures ignore visibility lists)
DELETE FROM `spell_script_names` WHERE `spell_id` IN (87524, 87525) AND `ScriptName` = 'spell_rtl_extreme_unction';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(87524, 'spell_rtl_extreme_unction'),
(87525, 'spell_rtl_extreme_unction');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (87524, 87525);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 87524, 0, 0, 31, 0, 3, 47004, 0, 0, 0, '', 'Extreme Unction - target Magtoor (Remember the Light)'),
(13, 1, 87525, 0, 0, 31, 0, 3, 47004, 0, 0, 0, '', 'Rise to the Light - target Magtoor (Remember the Light)');
