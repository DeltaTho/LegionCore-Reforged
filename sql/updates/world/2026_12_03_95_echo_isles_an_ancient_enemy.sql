-- Echo Isles, Spitescale Cove: An Ancient Enemy (24814) plays its whole event. "I am ready, Vol'jin." -> Vol'jin and Vanira
-- walk up, Vol'jin and Zar'jira exchange yells, the fight starts; Manifestations of the Sea Witch rise ("Take care of her
-- spirits!"); at half health Zar'jira freezes Vanira and Zuni and drains Vol'jin through three Fires of the Seas until the
-- players stamp them out ("Leave the fire alone, pesky trolls!"); at 10 % she freezes them again, Zuni runs for the fires
-- ("I'll get the fires dis time!"), she kills him ("Not so fast, little troll!") and dies; Vanira mourns, Vol'jin walks off,
-- Vanira's gossip takes the player back to Darkspear Hold. Nobody can restart it mid-fight (Vol'jin has no gossip while it
-- runs); it resets when no player on the quest is near Zar'jira for ~30 s (death, abandon, logout, leaving).
-- Legion had UWOW's three-row version: Vol'jin walked up and his level-83 melee killed her (3754 HP) in seconds; Vanira and
-- Zuni stood stunned (template unit_flags with UNIT_FLAG_STUNNED, a sniff of the frozen phase); no spirits, fires, Zuni scene
-- or outro; Zar'jira stayed attackable after a fight (nothing restored her IMMUNE_TO_PC).
-- The event is MoP 5.4.8's user-tested SmartAI (10190df2, 7474e4b0, e181082d, f338746d) rebuilt in C++ (zone_echo_isles.cpp):
-- Legion's SmartAI has no counters and no CONDITION_SAI_PHASE. Needs the worldserver built with that file.
-- Replaces Legion's smart_scripts 38225 ids 0-2, 3822500 ids 0-6 and 38306 ids 0-3 (the short version above); its good part,
-- the death credit to every player within 50 yd (38306 id 3), is kept in the C++. AIName of 38225 / 38306 cleared with them.
-- 38437 / 38423 unit_flags 294976 / 294912 -> 32832 / 32768: only UNIT_FLAG_STUNNED (0x40000) removed (39027, the Hold's
-- Vanira, carries 32832). 38437 gossip_menu_id 0 -> 11107 (Legion has the menu, its option and frFR row; the script shows it
-- after the outro). 38306 npcflag 2 -> 0 (a questgiver flag on a creature that starts and ends nothing; TDB 12.1.0 0).
-- Texts from mop_world (broadcast ids in 7.3.5 hotfixes_legion; the fires prompt as Type 42 RAID_BOSS_WHISPER to each quest
-- holder, where mop_world has 41 = raid boss emote with TextRange), in groups above Legion's own rows (38437 / 38423 keep their
-- groups 3/4 timer rows, which no AI plays). The beams of 72044 / 72045 / 73294 are TARGET_UNIT_NEARBY_ENTRY: without
-- conditions Legion takes the nearest unit (Spell.cpp SelectImplicitNearbyTargets), so they get mop_world's source-13 rows.
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_echo_isles_voljin_ancient_enemy' WHERE `entry` = 38225;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_echo_isles_zarjira', `npcflag` = 0 WHERE `entry` = 38306;
UPDATE `creature_template` SET `ScriptName` = 'npc_echo_isles_vanira_ancient_enemy', `gossip_menu_id` = 11107, `unit_flags` = 32832 WHERE `entry` = 38437;
UPDATE `creature_template` SET `ScriptName` = 'npc_echo_isles_ancient_enemy_helper', `unit_flags` = 32768 WHERE `entry` = 38423;
UPDATE `creature_template` SET `ScriptName` = 'npc_echo_isles_manifestation_of_the_sea_witch' WHERE `entry` = 38302;
UPDATE `creature_template` SET `ScriptName` = 'npc_echo_isles_sea_witch_channel_bunny' WHERE `entry` = 38452;
UPDATE `creature_template` SET `ScriptName` = 'npc_echo_isles_fire_of_the_seas' WHERE `entry` = 38542;

DELETE FROM `smart_scripts` WHERE `entryorguid` = 38225 AND `source_type` = 0 AND `id` IN (0, 1, 2);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3822500 AND `source_type` = 9 AND `id` IN (0, 1, 2, 3, 4, 5, 6);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38306 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3);

DELETE FROM `creature_text` WHERE `CreatureID` = 38225 AND `GroupID` IN (1, 2, 3, 4);
DELETE FROM `creature_text` WHERE `CreatureID` = 38306 AND `GroupID` IN (1, 3, 4);
DELETE FROM `creature_text` WHERE `CreatureID` = 38437 AND `GroupID` IN (5, 6, 7, 8, 9);
DELETE FROM `creature_text` WHERE `CreatureID` = 38423 AND `GroupID` = 5;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(38225, 1, 0, 'She\'s drawing power from the fires! Stamp out the braziers, quickly!', 42, 0, 100, 0, 0, 0, 38825, 0, 0, 0, 'Vol\'jin - fires prompt (raid boss whisper)'),
(38225, 2, 0, 'It be done. Our ancient enemy is defeated.', 12, 0, 100, 1, 0, 20121, 38829, 0, 0, 0, 'Vol\'jin - Zar\'jira dead'),
(38225, 3, 0, 'I been waitin\' a long time for a chance to avenge my father. A great weight has been lifted from my shoulders.', 12, 0, 100, 1, 0, 20122, 38833, 0, 0, 0, 'Vol\'jin - father avenged'),
(38225, 4, 0, 'I must be returnin\' ta Darkspear Hold. Please meet me there once Vanira is done with her healin\' of the boy.', 12, 0, 100, 1, 0, 20123, 38834, 0, 0, 0, 'Vol\'jin - back to Darkspear Hold'),
(38306, 1, 0, 'Leave the fire alone, pesky trolls! Just give up and die.', 14, 0, 100, 0, 0, 21812, 38819, 0, 0, 0, 'Zar\'jira - fires stamped out'),
(38306, 3, 0, 'Not so fast, little troll!', 14, 0, 100, 1, 0, 21815, 39045, 0, 0, 0, 'Zar\'jira - at 2 %, kills Zuni'),
(38306, 4, 0, 'Your father was a weakling, Vol\'jin. I shall enjoy sucking the life from you as I did him.', 14, 0, 100, 0, 0, 0, 39014, 0, 0, 0, 'Zar\'jira - idle taunt'),
(38306, 4, 1, 'Ah, another Darkspear Warrior sacrificed on my altar. One by one, you shall all perish.', 14, 0, 100, 0, 0, 0, 39015, 0, 0, 0, 'Zar\'jira - idle taunt'),
(38306, 4, 2, 'Thrall is not here to save you this time, Darkspear. Slink away to the shadows, for I shall hunt every last one of you down.', 14, 0, 100, 0, 0, 0, 39016, 0, 0, 0, 'Zar\'jira - idle taunt'),
(38306, 4, 3, 'The tides shall wash away the entire Darkspear Tribe.', 14, 0, 100, 0, 0, 0, 39017, 0, 0, 0, 'Zar\'jira - idle taunt'),
(38306, 4, 4, 'Troll weaklings, there is no hope. Your death has been foretold by the tides.', 14, 0, 100, 0, 0, 0, 39018, 0, 0, 0, 'Zar\'jira - idle taunt'),
(38306, 4, 5, 'When I am finished with your tribe, I shall hunt down that orcish cur that saved you from my wrath once before. None will survive.', 14, 0, 100, 0, 0, 0, 39019, 0, 0, 0, 'Zar\'jira - idle taunt'),
(38306, 4, 6, 'You were fools to leave the safety of your city. Your return to the ocean has assured your demise.', 14, 0, 100, 0, 0, 0, 39020, 0, 0, 0, 'Zar\'jira - idle taunt'),
(38437, 5, 0, 'Take care of her spirits! We be handlin\' Zar\'jira.', 14, 0, 100, 5, 0, 21944, 38826, 0, 0, 0, 'Vanira - first spirits'),
(38437, 6, 0, 'ZUNI! NOOOO!', 14, 0, 100, 5, 0, 21945, 39044, 0, 0, 0, 'Vanira - Zuni falls'),
(38437, 7, 0, 'I\'m afraid there\'s nothin\' I can do for our brother... her power tore away at his soul.', 12, 0, 100, 1, 0, 21946, 38835, 0, 0, 0, 'Vanira - outro 1'),
(38437, 8, 0, 'I\'ll send some watchers ta get his body so we can offer a proper farewell... I wish I could do more.', 12, 0, 100, 1, 0, 21947, 38836, 0, 0, 0, 'Vanira - outro 2'),
(38437, 9, 0, 'Vol\'jin rushed off in eagerness, but I can take us back to safety. Just give me the word when ya ready, mon.', 12, 0, 100, 275, 0, 21948, 38837, 0, 0, 0, 'Vanira - outro 3, gossip'),
(38423, 5, 0, 'I\'ll get the fires dis time!', 14, 0, 100, 5, 0, 21388, 39043, 0, 0, 0, 'Zuni - runs for the fires at 10 %');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` IN (72044, 72045, 73294) AND `ConditionTypeOrReference` = 31;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 72044, 0, 0, 31, 0, 3, 38452, 0, 0, 0, '', 'Deluge of Shadow - Sea Witch Channel Bunny'),
(13, 1, 72045, 0, 0, 31, 0, 3, 38452, 0, 0, 0, '', 'Frozen Torrent - Sea Witch Channel Bunny'),
(13, 1, 73294, 0, 0, 31, 0, 3, 38306, 0, 0, 0, '', 'Fire of the Seas Energy Beam - Zar''jira');
