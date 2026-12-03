-- Lost Isles, 25251 Final Confrontation: Trade Prince Gallywix fights the Ultimate Footbomb Uniform with Thrall at his side
-- (dossier L6b E-1; MoP 271b2082 + 1db8796e, final state).
-- Data half of the event: the C++ AI npc_lost_isles_gallywix_final (event brief E-1) is bound here.
--
-- Legion before (rows read, SmartAI walked on SmartAI.cpp / SmartScript.cpp):
--  * 39582 (the sniffed Gallywix, guid 243044 = TDB 12.1 394995 to the yard, mask 32768 = phase 184) is faction 35 (friendly)
--    with UWOW SmartAI rows 0-6: a surrender dialogue keyed on SMART_EVENT_RESPAWN, which SmartAI::InitializeAI also fires
--    (SmartAI.cpp:799-803): at every grid load and respawn the friendly Gallywix recites the surrender with Thrall from text
--    groups that hold two different lines each (random picks: "moolah" or "Uncle", "I SEE THE TRAITOR" or "I'm beaten"),
--    sends Thrall SetData 1 1 (Thrall row 5: IMMUNE_TO_PC|IMMUNE_TO_NPC, kept through respawns: Creature::Respawn does no
--    UpdateEntry for an unchanged entry, Creature.cpp:2847) and despawns, back after 120 s, again and again.
--  * The fight actor is a UWOW copy, 395820 (no TDB has it), spawn 146736042 1.3 yd from 243044, phaseMask 65535 (so also
--    visible to phase 184): 318,800 health (level 70, HpMulti 20 x NpcTotalHpExp3 15940), no NPC damage cap, respawn 300 s;
--    Thrall, made immune by the loop above, never fights it. 190660 is a third Gallywix (39582, mask 1, 12 yd off the
--    platform, 300 s) that runs the same loop for mask-1 players.
-- Now (TDB 12.1 and 4.4.2: 39582 faction 14, one fight actor - their second 39582/39594 spawns are duplicate sniffs ~3 yd off - no SmartAI):
--  * 39582: faction 14 (TDB both, MoP), ScriptName npc_lost_isles_gallywix_final, AIName '' (the C++ is the whole AI),
--    health 98,260 (HpMulti 6.1643 at level 70; sourced by Wowpedia "almost 100,000 HP" and the Cata spawn's sniffed
--    curhealth 98260, MoP 1db8796e; Legion's level and HealthScalingExpansion 3 kept). UWOW's 7 SmartAI rows removed.
--  * Text: the TDB 12.1 lines, one group per ability so the C++ yells the ability's line (TDB sounds), plus the 7.x lines
--    only Legion had (You're Fired 39561/39563, "Here's a raise" 39573, "dispose of these toxic assets" 39559; Legion's
--    sounds). Replaces Legion's 13 rows (two text sets merged into the same groups).
--  * Spawns 146736042 (395820) and 190660 (39582, mask 1) removed: the fight has one actor (both TDBs' second Gallywix is a duplicate sniff 3 yd off).
--  * Thrall 39594: UWOW rows 4-10 removed (row 4 waits for entry 395820*10 within 10 yd and never fires; rows 5-10 are the
--    loop's immune flag and dialogue, now spoken by the C++); his four combat casts (rows 0-3) stay. New rows 4-5: passive
--    on AI init and reset (MoP made him defensive so he never leaves Gallywix for a Brute Bodyguard; Legion's
--    SmartAI::MoveInLineOfSight starts a fight unless PASSIVE, SmartAI.cpp:547, and a passive creature keeps the victim the
--    C++ gives him, CreatureAI.cpp:55-66). Text: group 2 gets its broadcast text 39588 and the TDB line, group 3 the TDB
--    emote "Thrall grunts..." 39585; TDB 12.1 sounds.
--  * The Ultimate Footbomb Uniform 39592 can be clicked only with 25251 in the log (MoP condition; Legion had none).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39582 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3, 4, 5, 6);
UPDATE `creature_template` SET `faction` = 14, `AIName` = '', `ScriptName` = 'npc_lost_isles_gallywix_final' WHERE `entry` = 39582;
UPDATE `creature_template_wdb` SET `HpMulti` = 6.1643 WHERE `Entry` = 39582;

DELETE FROM `creature` WHERE `guid` IN (146736042, 190660) AND `id` IN (395820, 39582);

DELETE FROM `creature_text` WHERE `CreatureID` = 39582;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(39582, 0, 0, 'I SEE THE TRAITOR IS HERE TO RESCUE YOU, WARCHIEF. HOW CONVENIENT. YOU WILL BOTH BOW TO ME OR FALL TOGETHER!', 14, 0, 100, 0, 0, 19567, 39530, 0, 0, 0, 'Trade Prince Gallywix - a uniform arrives (25251)'),
(39582, 1, 0, 'I''m so money!', 14, 0, 100, 0, 0, 19579, 39574, 0, 0, 0, 'Trade Prince Gallywix - Revenue Stream'),
(39582, 1, 1, 'Here''s some of that moolah back that I took from you!', 14, 0, 100, 0, 0, 19577, 39572, 0, 0, 0, 'Trade Prince Gallywix - Revenue Stream'),
(39582, 1, 2, 'I like you. Here''s a raise!', 14, 0, 100, 0, 0, 19578, 39573, 0, 0, 0, 'Trade Prince Gallywix - Revenue Stream'),
(39582, 2, 0, 'Here, I need to unload some toxic assets!', 14, 0, 100, 0, 0, 19568, 39551, 0, 0, 0, 'Trade Prince Gallywix - Unload Toxic Assets'),
(39582, 2, 1, 'Excuse me while I dispose of these toxic assets all over you!', 14, 0, 100, 0, 0, 19569, 39559, 0, 0, 0, 'Trade Prince Gallywix - Unload Toxic Assets'),
(39582, 2, 2, 'I need to move these toxic assets onto a sucker... like you!', 14, 0, 100, 0, 0, 19570, 39560, 0, 0, 0, 'Trade Prince Gallywix - Unload Toxic Assets'),
(39582, 3, 0, 'Gotta trim some fat around here. I''m downsizing the company!', 14, 0, 100, 0, 0, 19573, 39558, 0, 0, 0, 'Trade Prince Gallywix - Downsizing'),
(39582, 3, 1, 'I''m downsizing the cartel, starting with you!', 14, 0, 100, 0, 0, 19571, 39556, 0, 0, 0, 'Trade Prince Gallywix - Downsizing'),
(39582, 3, 2, 'The Bilgewater Cartel has grown too large. Time to downsize!', 14, 0, 100, 0, 0, 0, 39557, 0, 0, 0, 'Trade Prince Gallywix - Downsizing (Wowpedia)'),
(39582, 4, 0, 'You''re fired!', 14, 0, 100, 0, 0, 19574, 39561, 0, 0, 0, 'Trade Prince Gallywix - You''re Fired'),
(39582, 4, 1, 'I''m all fired up over finally gettin'' rid of you!', 14, 0, 100, 0, 0, 19575, 39563, 0, 0, 0, 'Trade Prince Gallywix - You''re Fired'),
(39582, 4, 2, 'You burned down my headquarters. Now I''m gonna burn down you!', 14, 0, 100, 0, 0, 0, 39564, 0, 0, 0, 'Trade Prince Gallywix - You''re Fired (Wowpedia)'),
(39582, 5, 0, 'Uncle! Uncle! I give! You guys are too much for me!', 14, 0, 100, 20, 0, 19580, 39542, 0, 0, 0, 'Trade Prince Gallywix - surrender 1'),
(39582, 6, 0, 'I''m beaten. You''ve shown me the error of my ways. From here on out, I promise to reform the way the cartel is run!', 14, 0, 100, 274, 0, 19581, 39536, 0, 0, 0, 'Trade Prince Gallywix - surrender 2'),
(39582, 7, 0, 'I''m your goblin, Thrall. What would you have of me?', 14, 0, 100, 6, 0, 19582, 39543, 0, 0, 0, 'Trade Prince Gallywix - surrender 3'),
(39582, 8, 0, 'It will be as you say! Long live the Bilgewater Cartel! For the Horde!', 14, 0, 100, 15, 0, 19583, 39589, 0, 0, 0, 'Trade Prince Gallywix - surrender 4');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 39594 AND `source_type` = 0 AND `id` IN (4, 5, 6, 7, 8, 9, 10);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39594, 0, 4, 0, '', 37, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Thrall (Gallywix Docks) - On AI Init - Set Passive (fights only Gallywix, given by npc_lost_isles_gallywix_final)'),
(39594, 0, 5, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Thrall (Gallywix Docks) - On Reset - Set Passive');

UPDATE `creature_text` SET `Text` = 'You will have a new home in Azshara and the Bilgewater Cartel will become a part of the Horde!', `BroadcastTextID` = 39588, `Emote` = 25, `Sound` = 20149 WHERE `CreatureID` = 39594 AND `GroupID` = 2 AND `ID` = 0;
UPDATE `creature_text` SET `Sound` = 22513 WHERE `CreatureID` = 39594 AND `GroupID` = 0 AND `ID` = 0 AND `BroadcastTextID` = 39586;
UPDATE `creature_text` SET `Sound` = 20148 WHERE `CreatureID` = 39594 AND `GroupID` = 1 AND `ID` = 0 AND `BroadcastTextID` = 39587;
DELETE FROM `creature_text` WHERE `CreatureID` = 39594 AND `GroupID` = 3;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(39594, 3, 0, 'Thrall grunts and thinks a moment on what to do with the Trade Prince.', 16, 0, 100, 0, 0, 0, 39585, 0, 0, 0, 'Thrall (Gallywix Docks) - surrender, first');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 39592 AND `SourceEntry` = 73991;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 39592, 73991, 0, 0, 9, 0, 25251, 0, 0, 0, 0, '', 'Ultimate Footbomb Uniform - spellclick only with Final Confrontation in the log');
