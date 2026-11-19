-- Western Plaguelands, Andorhal after the second battle (phases 180/185/192, 2026_11_20_28): the Forsaken hold the town; Lurid's
-- corpse and the bodies of Alexis Torry, Foreman Milos and Benjamin Henderson lie on the path by the inn; while the battle lasts the
-- three stand alive at their stalls beside Ginny Goodwin's flight point.
-- Legion before: each of the three townsfolk stood twice, unphased: at the stall and on the sniffed body spot by the inn; Alexis
-- Torry and Foreman Milos lay dead on both (their template addon carries Permanent Feign Death (Root) 31261), Benjamin Henderson
-- stood alive on both; the bodies kept their vendor flags; Lurid's corpse, the living Lurid and the four Deathguards standing inside
-- the Alliance camp (on the sniffed after-battle spots) were all visible together.
-- Sourced: TDB 4.4.2/12.1.0 batch 327891-327898 (Lurid's corpse 327891 and the three townsfolk away from their stalls: 327893
-- Alexis Torry, 327897 Foreman Milos, 327898 Benjamin Henderson = Legion 137458, 137462, 137463) and the Deathguards 327933,
-- 327934, 327857, 328034 (= Legion 137498, 137499, 137422, 137599) inside the Alliance camp; TDB template addons of 47719/47721
-- (no aura; emotes 173 and 133 at the stall); Wowhead comments: Alexis Torry 47719 (2011-04-01) "Her body is on the path by the inn,
-- next to that of Foreman Milos and Benjamin Henderson", Lurid 45129 (2011-04-22) "Lurid's corpse, among other Alliance corpses, will
-- be found near the Inn", Thassarian 44453 (2011-03-22) "Andorhal is taken by the Forsaken. All NPCs are dead", 27206 (2010-11-28)
-- "Completing this quest phases out the flight path for alliance"; Legion's own 31261 on the two templates (UWOW's sniff shows them
-- dead: kept, on the bodies).
-- Ours: that these sniffed spots are the after-battle state (MoP b2e1cbfe made the same reading); the per-spawn SmartAI that clears
-- the bodies' vendor/repair flags on every reset (the core restores the template's npcflag on respawn, and a per-spawn npcflag of 0
-- means "the template's").
-- Overwrites: creature PhaseId '' -> '192' (137498, 137499, 137422, 137599), '' -> '180' (137456, 137458, 137462, 137463),
-- '' -> '185' (137457, 137495, 137496, 137497); creature_template_addon 47719/47721 auras '31261' -> '' (moved to the body spawns)
-- and emote 0 -> TDB's; AIName '' -> 'SmartAI' on 47717/47719/47721 (no entry rows: the living vendors do nothing new).
UPDATE `creature` SET `PhaseId`='192' WHERE `map`=0 AND `id`=44447 AND `guid` IN (137498,137499,137422,137599);
UPDATE `creature` SET `PhaseId`='180' WHERE `map`=0 AND (`guid`,`id`) IN ((137456,45129),(137458,47719),(137462,47721),(137463,47717));
UPDATE `creature` SET `PhaseId`='185' WHERE `map`=0 AND (`guid`,`id`) IN ((137457,46006),(137495,47721),(137496,47717),(137497,47719));

-- The living vendors at their stalls; the bodies lie dead
UPDATE `creature_template_addon` SET `auras`='', `emote`=173 WHERE `entry`=47719;
UPDATE `creature_template_addon` SET `auras`='', `emote`=133 WHERE `entry`=47721;
DELETE FROM `creature_addon` WHERE `guid` IN (137458,137462,137463);
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(137458,0,0,0,1,0,'31261'),
(137462,0,0,0,1,0,'31261'),
(137463,0,0,0,1,0,'31261');

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (47717,47719,47721) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (-137458,-137462,-137463) AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-137458,0,0,0,'',25,0,100,0,0,0,0,0,0,81,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Alexis Torry (body by the inn) - On Reset - Clear npcflags'),
(-137462,0,0,0,'',25,0,100,0,0,0,0,0,0,81,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Foreman Milos (body by the inn) - On Reset - Clear npcflags'),
(-137463,0,0,0,'',25,0,100,0,0,0,0,0,0,81,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Benjamin Henderson (body by the inn) - On Reset - Clear npcflags');
