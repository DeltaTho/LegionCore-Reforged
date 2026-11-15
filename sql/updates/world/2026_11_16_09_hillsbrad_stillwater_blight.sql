-- Hillsbrad Foothills, the Sludge Fields: A Blight Upon the Land (28237), Warden Stillwater's fight. Legion's scene stays (Lydon's
-- sentence, the hostile turn, his summoned Sludge Guards, the new form 48103 at half health with his yell), but:
-- - he cast Toxic Waste 83019 (id 2, an unrelated slime spell) and threw his victim with Raging Vortex Knockback 67605 (id 5) as he
--   changed. Both TDBs (4.4.2, 12.1.0) give him Plague Barrel 89463 (5-8 s, then 12-15 s), Plague Slime 89461 (10 s, then 18-22 s)
--   and SMASH! 89450 on close (every 15-25 s); MoP's script does the same. SMASH! comes with the new form here (cast as he changes,
--   then on close; ours, as MoP: the TDBs cast it from the start). SMASH! hits area-entry targets with damage, knockback and an
--   instakill and had no conditions: damage and knockback go to players, the instakill only to his Sludge Guards (ours, as MoP).
-- - the change (id 3, Between 1-50% Health, no repeat timer, no NOT_REPEATABLE flag) fired on every update below half health:
--   Legion's SmartScript has no implicit once-only for health events (UpdateTimer -> ProcessEvent re-runs it while the timer is 0),
--   so the morph, his yell and the linked throw repeated every server tick. Now once per spawn (event_flags 1; Legion's SmartAI
--   resets only on respawn for a creature that walks home, so an evade does not re-arm it - he stays in his new form).
-- Overwrites Legion rows: smart_scripts 48080 id 2 (Toxic Waste -> Plague Barrel), id 3 (event_flags 0 -> 1, nothing else
-- changed) and id 5 (Raging Vortex Knockback on the victim -> SMASH! on himself, still linked from the morph, ids 3-4). Adds 9-11.
DELETE FROM `smart_scripts` WHERE `entryorguid`=48080 AND `source_type`=0 AND `id` IN (2,5,9,10,11);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48080,0,2,0,0,0,100,0,5000,8000,12000,15000,11,89463,0,0,0,0,0,2,0,0,0,0,0,0,0,'Warden Stillwater - In Combat - Cast Plague Barrel'),
(48080,0,5,0,61,0,100,0,0,0,0,0,11,89450,0,0,0,0,0,1,0,0,0,0,0,0,0,'Warden Stillwater - Linked - Cast SMASH!'),
(48080,0,9,0,0,0,100,0,10000,10000,18000,22000,11,89461,0,0,0,0,0,2,0,0,0,0,0,0,0,'Warden Stillwater - In Combat - Cast Plague Slime'),
(48080,0,10,0,9,1,100,0,0,10,15000,25000,11,89450,0,0,0,0,0,1,0,0,0,0,0,0,0,'Warden Stillwater - Within 0-10 Range (new form) - Cast SMASH!'),
(48080,0,11,0,2,0,100,1,1,50,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Warden Stillwater - Between 1-50% Health - Set Event Phase 1 (new form)');
UPDATE `smart_scripts` SET `event_flags`=1 WHERE `entryorguid`=48080 AND `source_type`=0 AND `id`=3 AND `event_type`=2;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup` IN (3,4) AND `SourceEntry`=89450;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,89450,0,0,32,0,16,0,0,0,0,'','SMASH! - damage and knock back players'),
(13,4,89450,0,0,31,0,3,48083,0,0,0,'','SMASH! - kill the Sludge Guards');
