-- Durotar, Spiketooth's camp: Ghislania (25257), Griswold Hanniston (25258), Gaur Icehorn (25259).
-- Legion (UWOW): none of the three chained gladiators had a gossip flag (npcflag 0), Gaur and Griswold had no gossip menu at all,
-- so "I'm here to challenge you in combat." never showed; they simply died to the player and respawned after 120 s. Griswold had
-- smart_scripts rows but no AIName, so the generic AI cast his creature_template_spell Flurry of Claws 76490 (see below: lethal in 7.3.5); Gaur cast Taunka Rage on a timer from the pull, every 20 s, not once at 30 % as both
-- TDBs have it; Ghislania's casts ran on timers of an old Spanish-commented import (10 s / 14 s), not the TDBs' (3.4-4.7 s / 19-21 s).
-- Sourced: warcraft.wiki.gg (all three quest pages: talk to the gladiator, "I'm here to challenge you in combat.", defeat him or her
-- - "you can't kill her"); broadcast_text 39519 (the option); comment 2012-05-14 [-4] (one that "goes down to 1 hp waits for a
-- second or 2 then returns to same spot and resets her hp"); TDB 12.1.0 gossip menus 11229 (Ghislania) and 11230 (Gaur), npcflag 1,
-- AIName SmartAI; their combat rows (both TDBs): Static Burst and Chain Lightning, Taunka Rage at 30 % with its emote (bct 10677),
-- Griswold's aggro line (bct 39521, npc_text 15643 of menu 11231).
-- What the player sees (quest in progress): talk to the gladiator -> the greeting with "I'm here to challenge you in combat." -> the
-- window closes and the gladiator attacks -> at 1 hp (it cannot drop lower) it stops fighting, "X defeated" completes (Legion's
-- CALL_KILLEDMONSTER credits the tapper's group), it stands 2 s unattackable, then walks home; Legion resets a SmartAI creature when it
-- reaches home (SmartAI::JustReachedHome -> OnReset), so it is passive and unattackable on the way and the challenge returns 6 s
-- after it is home and out of combat. Without the quest the option is hidden; anyone may still attack, the fight ends the same way.
-- Beaten: React passive with stop-attack (action_param2 1) and the evade action list with timer type 2 (action_param2: runs in
-- combat; Legion's CALL_TIMED_ACTIONLIST reads {id, timerType}), so it stands 2 s, evades and walks home, and the player leaves combat.
-- Ours (as MoP's 2026_11_27_79): the 0-2 % trigger, the 2 s pause, unattackable while beaten, the option hidden until home.
-- Not ported: Griswold's Flurry of Claws (76490). Legion ticks a periodic dummy's trigger spell generically
-- (SpellAuraEffects.cpp HandlePeriodicDummyAuraTick ~7307-7335), so each of its six ticks would cast Feral Rush 74566, whose 7.3.5
-- effect 1 is 18485 flat damage to enemies within 20 yd: a level 8-10 player would die at once. He only melees (as MoP, where
-- the aura did nothing). SmartAI ignores the template spell list, so AIName SmartAI is what stops Legion's generic-AI Flurry casts.
-- Replaces UWOW's smart_scripts 39351 ids 0-1, 39352 id 0, 39353 id 0 (timers not from any TDB; 39353's never ran; the generic AI cast his template list instead).
-- Ported-From: MoP 5.4.8 fe27ff88.

UPDATE `creature_template` SET `npcflag` = `npcflag` | 1 WHERE `entry` IN (39351, 39352, 39353);
UPDATE `creature_template` SET `gossip_menu_id` = 11230 WHERE `entry` = 39352;
UPDATE `creature_template` SET `gossip_menu_id` = 11231 WHERE `entry` = 39353;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (39351, 39352, 39353);

DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (11229, 11230, 11231);
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`,
 `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(11229, 0, 0, 'I''m here to challenge you in combat.', 39519, 0, 0, 0, 0, '', 0, 0),
(11230, 0, 0, 'I''m here to challenge you in combat.', 39519, 0, 0, 0, 0, '', 0, 0),
(11231, 0, 0, 'I''m here to challenge you in combat.', 39519, 0, 0, 0, 0, '', 0, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (11229, 11230, 11231);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11229, 0, 0, 0, 9, 0, 25257, 0, 0, 0, 0, '', 'Ghislania - challenge only while Ghislania is in progress'),
(15, 11230, 0, 0, 0, 9, 0, 25259, 0, 0, 0, 0, '', 'Gaur Icehorn - challenge only while Gaur Icehorn is in progress'),
(15, 11231, 0, 0, 0, 9, 0, 25258, 0, 0, 0, 0, '', 'Griswold Hanniston - challenge only while Griswold Hanniston is in progress');

DELETE FROM `creature_text` WHERE `CreatureID` IN (39352, 39353) AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`,
 `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(39352, 0, 0, '%s becomes enraged!', 16, 0, 100, 0, 0, 0, 10677, 0, 0, 0, 'Gaur Icehorn - Taunka Rage (both TDBs)'),
(39353, 0, 0, 'What''s the matter, chum... never seen a worgen before?', 12, 0, 100, 0, 0, 0, 39521, 0, 0, 0, 'Griswold Hanniston - on aggro (both TDBs)');

DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (39351, 39352, 39353);
DELETE FROM `smart_scripts` WHERE `source_type` = 9 AND `entryorguid` IN (3935101, 3935102, 3935201, 3935202, 3935301, 3935302);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39351, 0, 0, 0, '', 0, 1, 100, 0, 0, 0, 3400, 4700, 0, 11, 76429, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - In Combat - Cast ''Static Burst'' (both TDBs) - only while fighting (phase 1)'),
(39351, 0, 1, 0, '', 0, 1, 100, 0, 5000, 5000, 19000, 21000, 0, 11, 79913, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - In Combat - Cast ''Chain Lightning'' (both TDBs) - only while fighting (phase 1)'),
(39351, 0, 10, 11, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 42, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - On Reset - Never below 1 hp (beaten, not killed)'),
(39351, 0, 11, 12, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked - React aggressive'),
(39351, 0, 12, 13, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked - Phase 1 (fighting)'),
(39351, 0, 13, 14, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked - Melee again'),
(39351, 0, 14, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked - Attackable by players again'),
(39351, 0, 15, 16, '', 62, 0, 100, 0, 11229, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Gossip ''I''m here to challenge you in combat.'' - Close gossip'),
(39351, 0, 16, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked - Attack the challenger'),
(39351, 0, 17, 18, '', 2, 0, 100, 1, 0, 2, 0, 0, 0, 33, 39351, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - At 1 hp (0-2%) - Defeated: credit everyone on the threat list (a pet credits its owner)'),
(39351, 0, 18, 19, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked - Phase 2 (beaten: no more combat casts)'),
(39351, 0, 19, 20, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked - React passive and stop attacking'),
(39351, 0, 20, 21, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked - Stop melee'),
(39351, 0, 21, 22, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 92, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked - Interrupt own casts'),
(39351, 0, 22, 23, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked - Not attackable by players while beaten'),
(39351, 0, 23, 25, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked - No gossip (no challenge) until it is home and healed'),
(39351, 0, 25, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3935101, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Linked - Action list: evade in 2 s (timer runs in combat)'),
(39351, 0, 26, 0, '', 21, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3935102, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Reached home - Action list: gossip again after 6 s out of combat'),
(39352, 0, 0, 0, '', 2, 1, 100, 1, 0, 30, 0, 0, 0, 11, 76423, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Between 0-30% Health - Cast ''Taunka Rage'' (No Repeat; both TDBs) - only while fighting (phase 1)'),
(39352, 0, 1, 0, '', 2, 1, 100, 1, 0, 30, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Between 0-30% Health - Say Line 0 (No Repeat; both TDBs) - only while fighting (phase 1)'),
(39352, 0, 10, 11, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 42, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - On Reset - Never below 1 hp (beaten, not killed)'),
(39352, 0, 11, 12, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked - React aggressive'),
(39352, 0, 12, 13, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked - Phase 1 (fighting)'),
(39352, 0, 13, 14, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked - Melee again'),
(39352, 0, 14, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked - Attackable by players again'),
(39352, 0, 15, 16, '', 62, 0, 100, 0, 11230, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Gossip ''I''m here to challenge you in combat.'' - Close gossip'),
(39352, 0, 16, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked - Attack the challenger'),
(39352, 0, 17, 18, '', 2, 0, 100, 1, 0, 2, 0, 0, 0, 33, 39352, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - At 1 hp (0-2%) - Defeated: credit everyone on the threat list (a pet credits its owner)'),
(39352, 0, 18, 19, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked - Phase 2 (beaten: no more combat casts)'),
(39352, 0, 19, 20, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked - React passive and stop attacking'),
(39352, 0, 20, 21, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked - Stop melee'),
(39352, 0, 21, 22, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 92, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked - Interrupt own casts'),
(39352, 0, 22, 23, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked - Not attackable by players while beaten'),
(39352, 0, 23, 25, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked - No gossip (no challenge) until it is home and healed'),
(39352, 0, 25, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3935201, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Linked - Action list: evade in 2 s (timer runs in combat)'),
(39352, 0, 26, 0, '', 21, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3935202, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Reached home - Action list: gossip again after 6 s out of combat'),
(39353, 0, 0, 0, '', 4, 1, 100, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - On Aggro - Say Line 0 (No Repeat; both TDBs) - only while fighting (phase 1)'),
(39353, 0, 10, 11, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 42, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - On Reset - Never below 1 hp (beaten, not killed)'),
(39353, 0, 11, 12, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked - React aggressive'),
(39353, 0, 12, 13, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked - Phase 1 (fighting)'),
(39353, 0, 13, 14, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked - Melee again'),
(39353, 0, 14, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 19, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked - Attackable by players again'),
(39353, 0, 15, 16, '', 62, 0, 100, 0, 11231, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Gossip ''I''m here to challenge you in combat.'' - Close gossip'),
(39353, 0, 16, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked - Attack the challenger'),
(39353, 0, 17, 18, '', 2, 0, 100, 1, 0, 2, 0, 0, 0, 33, 39353, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - At 1 hp (0-2%) - Defeated: credit everyone on the threat list (a pet credits its owner)'),
(39353, 0, 18, 19, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked - Phase 2 (beaten: no more combat casts)'),
(39353, 0, 19, 20, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked - React passive and stop attacking'),
(39353, 0, 20, 21, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked - Stop melee'),
(39353, 0, 21, 22, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 92, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked - Interrupt own casts'),
(39353, 0, 22, 23, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked - Not attackable by players while beaten'),
(39353, 0, 23, 25, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked - No gossip (no challenge) until it is home and healed'),
(39353, 0, 25, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3935301, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Linked - Action list: evade in 2 s (timer runs in combat)'),
(39353, 0, 26, 0, '', 21, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3935302, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Reached home - Action list: gossip again after 6 s out of combat'),
(3935101, 9, 0, 0, '', 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Action list (beaten) - Evade after 2 s (walks home, reset)'),
(3935102, 9, 0, 0, '', 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ghislania - Action list (home, out of combat timer) - Gossip again: the challenge can be chosen'),
(3935201, 9, 0, 0, '', 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Action list (beaten) - Evade after 2 s (walks home, reset)'),
(3935202, 9, 0, 0, '', 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gaur Icehorn - Action list (home, out of combat timer) - Gossip again: the challenge can be chosen'),
(3935301, 9, 0, 0, '', 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Action list (beaten) - Evade after 2 s (walks home, reset)'),
(3935302, 9, 0, 0, '', 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 82, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Griswold Hanniston - Action list (home, out of combat timer) - Gossip again: the challenge can be chosen');
