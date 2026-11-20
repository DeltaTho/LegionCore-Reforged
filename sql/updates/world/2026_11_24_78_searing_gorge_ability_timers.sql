-- Searing Gorge: Gravius Grimesilt's enrage is announced again, and three abilities wait for their own cooldown instead of
-- failing every other try.
-- Legion (file _69): Gravius 47270 casts Enrage 8599 at 30 % (TDB id 2) but the TDB's emote row (id 3, "%s becomes enraged!")
-- was left out; Tempered War Golem 5853 Flame Blast 84165 repeats every 18-20 s (spell cooldown 20 s), Rekk'tilac 8277 Deadly
-- Poison 3583 every 16-18 s (cooldown 120 s), Minister Finister 47311 Goblin Orderly 78906 every 25-29 s (cooldown 60 s).
-- Sourced: TDB 4.4.2 smart_scripts 47270 id 3 (0-30 %, not repeatable, say group 0 = "%s becomes enraged!", BroadcastText 10677);
-- Legion's own group 4 of 47270 holds that emote (BroadcastText 24144) and "%s falls into a frenzy!" (30726): id 3 says group 4.
-- The repeat timers: TDB's, raised to at least the spell's own cooldown (7.3.5 SpellCooldowns): ours.
-- Legion rows overwritten: none (the rows are file _69's).
DELETE FROM `smart_scripts` WHERE `entryorguid`=47270 AND `source_type`=0 AND `id`=3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47270,0,3,0,'',2,0,100,1,0,30,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gravius Grimesilt - Between 0-30% Health - Say Line 4 (enrage emote, Legion''s group; TDB id 3) (No Repeat)');
UPDATE `smart_scripts` SET `event_param3`=20000, `event_param4`=22000 WHERE `entryorguid`=5853 AND `source_type`=0 AND `id`=0 AND `action_param1`=84165;
UPDATE `smart_scripts` SET `event_param3`=120000, `event_param4`=125000 WHERE `entryorguid`=8277 AND `source_type`=0 AND `id`=0 AND `action_param1`=3583;
UPDATE `smart_scripts` SET `event_param3`=60000, `event_param4`=65000 WHERE `entryorguid`=47311 AND `source_type`=0 AND `id`=2 AND `action_param1`=78906;
