-- Searing Gorge, They Build a Better Bullet 28030: each Shoot of a Dark Iron Marksman or Lookout that hits a player leaves a Dark Iron
-- Bullet 62916 in the player's bags, with or without the quest.
-- Legion before [V]: 8338 / 8566 have AIName SmartAI and no smart_scripts rows, so they cast nothing (no Shoot at all); their
-- creature_template_spell lists (Multi-Shot, Raptor Strike, 213738 / 215377) are ignored by SmartAI. The TDB's mechanism, 88445 Shoot
-- with TRIGGER 88444 on the target, cannot work: 88444 is not in the 7.3.5 DB2 (spell_diff).
-- Sourced: a bullet per hit, also without the quest (Wowhead 28030 2010-11-24 [+20] and replies, 2011-03-02, 2011-07-21; 62916
-- 2011-08-12 [+38], 2012-01-06 [+60]). Ours (MoP 9adf2518): SmartAI in place of 88444; only Shoot gives bullets.
-- DEPENDS on scope D's ability port of 8338 / 8566 giving them a Shoot (D's 2026_11_24_69, ids 0-5, casts 6660): rows 10 and 11
-- answer either Shoot id (6660, or 88445 as the TDB, whose own trigger 88444 is missing), so they hold whichever D ships. Ids 10-11
-- leave 0-9 to D; this file deletes only its own ids. AIName is already SmartAI (set again so the file stands alone).
-- Replaces: nothing of Legion's (no smart_scripts rows existed for either entry).
-- Kept: the drops (Legion: Marksman 2-19, Lookout 2-6 bullets at 100 %), which already answer MoP's 89bbf00e report.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (8338,8566);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (8338,8566) AND `source_type`=0 AND `id` IN (10,11);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(8338,0,10,0,'',31,0,100,0,6660,0,0,0,0,56,62916,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Marksman - On Shoot (6660) hit target - Give a Dark Iron Bullet'),
(8338,0,11,0,'',31,0,100,0,88445,0,0,0,0,56,62916,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Marksman - On Shoot (88445) hit target - Give a Dark Iron Bullet'),
(8566,0,10,0,'',31,0,100,0,6660,0,0,0,0,56,62916,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Lookout - On Shoot (6660) hit target - Give a Dark Iron Bullet'),
(8566,0,11,0,'',31,0,100,0,88445,0,0,0,0,56,62916,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Dark Iron Lookout - On Shoot (88445) hit target - Give a Dark Iron Bullet');
