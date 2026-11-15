-- Hillsbrad Foothills, Human Infestation (28138): Hillsbrad Foremen count as captured humans, as Miners and Sentries do.
-- Legion: Shackle 88797 could only target Miners 2269 and Sentries 2270 (conditions 17 groups 0-1), and the Foreman 2503 had no
-- capture rows, so the ten Foremen in the mine could not be shackled. The quest asks for "Hillsbrad Humans"; 7.3.5 has a capture
-- spell of the Foreman's own (Captured Hillsbrad Human 88803 -> 88800, which summons the Foreman's captive 47693, as 88799 -> 88793
-- -> 47689 does for the Miner); MoP (987 import) lets Shackle hit the Foreman and credits him like the Miner.
-- The rows are Legion's Miner rows (2269 ids 0-2, 47689 ids 0-2, Keyton 47554 ids 0-1) written for the Foreman: on Shackle the
-- kill credit 47697, the captive follows the player in chains, and Captain Keyton dismisses it when the quest is turned in. Section
-- F's 2503 ids 20-21 (Battle Command, flee) stay. The captive's template gets the Miner and Sentry captives' unit_flags (not
-- attackable, immune to players, pacified), flags_extra 2 (civilian) and SmartAI. As for Legion's Miners and Sentries, Shackle
-- has no health gate (MoP: HP 35% or less per target): a Legion-wide lead, not changed here.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=88797 AND `ElseGroup`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,88797,0,2,31,1,3,2503,0,0,0,'','Shackle - target Hillsbrad Foreman');

DELETE FROM `smart_scripts` WHERE `entryorguid`=2503 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47693 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid`=47554 AND `source_type`=0 AND `id`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2503,0,0,1,8,0,100,1,88797,0,0,0,33,47697,0,0,0,0,0,7,0,0,0,0,0,0,0,'Hillsbrad Foreman - On Spellhit ''Shackle'' - Kill Credit ''Hillsbrad Human Captured'''),
(2503,0,1,2,61,0,100,0,0,0,0,0,85,88803,6,0,0,0,0,7,0,0,0,0,0,0,0,'Hillsbrad Foreman - Linked - Invoker Cast ''Captured Hillsbrad Human'''),
(2503,0,2,0,61,0,100,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Hillsbrad Foreman - Linked - Despawn'),
(47693,0,0,0,25,0,100,0,0,0,0,0,29,0,0,0,0,0,0,23,0,0,0,0,0,0,0,'Captured Hillsbrad Human (Foreman) - On Reset - Follow Summoner'),
(47693,0,1,0,25,0,100,0,0,0,0,0,11,88795,6,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Hillsbrad Human (Foreman) - On Reset - Cast ''In Chains'''),
(47693,0,2,0,38,0,100,0,0,1,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Captured Hillsbrad Human (Foreman) - On Data Set 0 1 - Despawn'),
(47554,0,2,0,20,0,100,0,28138,0,0,0,45,0,1,0,0,0,0,11,47693,10,0,0,0,0,0,'Captain Keyton - On Quest ''Human Infestation'' Rewarded - Set Data 0 1 on the Foremen''s captives');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (2503,47693);
UPDATE `creature_template` SET `unit_flags`=131458 WHERE `entry`=47693 AND `unit_flags`=0;
UPDATE `creature_template` SET `flags_extra`=2 WHERE `entry`=47693 AND `flags_extra`=0;
