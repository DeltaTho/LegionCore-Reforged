-- Hillsbrad Foothills: the Water Barrel of Deception and Trickery poisons the Stormpike Trainees. Each living trainee within its call
-- counts for the player who set it down (a trainee reached by a second barrel before it dies counts again, as on MoP),
-- walks to it, drinks, says it feels ill and dies. The trainees also fight with their
-- Demoralizing Shout and Recklessness.
-- Legion before this file: the barrel 49036 and the trainees 48912 had no AI at all, so the barrel credited nothing.
--
-- Deception and Trickery 28604: the Water Barrel 49036 (Offer Water 91400, The Headland only) calls the trainees with Water! 91399; each
-- living trainee it reaches gives the barrel's summoner one credit 49037, walks to it, drinks, sickens and dies.
-- Sourced: the spells (7.3.5 DB2 = 5.4.8), the lines (broadcast 49142-49148), the reward text "They won't die immediately, but they WILL
-- die!". Ours: the attribution of the lines to 48912 (by content), the timing, the credit on hit (MoP b179e298 986_70, a7ff486e).
-- The trainees had no creature_template_spell rows in Legion and so cast nothing; their two abilities are MoP's rows (MoP 5.4.8
-- d012613c, the ability waves; no sniff has timers for them), as the zone-wide triage ruled for creatures whose Legion AI casts nothing.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (49036,48912);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (49036,48912) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4891200 AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48912,0,0,0,'',9,0,100,0,0,8,12000,18000,0,11,13730,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stormpike Trainee - Within 0-8 Range - Cast Demoralizing Shout'),
(48912,0,1,0,'',0,0,100,0,3000,6000,20000,25000,0,11,79871,32,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stormpike Trainee - In Combat - Cast Recklessness'),
(49036,0,0,1,'',54,0,100,0,0,0,0,0,0,11,91399,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Water Barrel - On Just Summoned - Cast Water!'),
(49036,0,1,0,'',61,0,100,0,0,0,0,0,0,41,30000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Water Barrel - Linked - Despawn in 30 s'),
(49036,0,2,0,'',31,0,100,0,91399,0,0,0,0,33,49037,0,0,0,0,0,23,0,0,0,0,0,0,0,0,'Water Barrel - On Water! Hit Target - Credit to the Summoner'),
(48912,0,2,0,'',8,0,100,1,91399,0,0,0,0,80,4891200,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stormpike Trainee - On Spellhit Water! - Run Script'),
(4891200,9,0,0,'',0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Set Passive'),
(4891200,9,1,0,'',0,0,100,0,0,0,0,0,0,69,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Move to the Barrel'),
(4891200,9,2,0,'',0,0,100,0,4000,4000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Say Drink'),
(4891200,9,3,0,'',0,0,100,0,0,0,0,0,0,5,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Emote Eat'),
(4891200,9,4,0,'',0,0,100,0,6000,6000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Say Poisoned'),
(4891200,9,5,0,'',0,0,100,0,4000,4000,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stormpike Trainee - Script - Die');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=91399;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,91399,0,0,31,0,3,48912,0,0,0,'','Water! - Stormpike Trainee only'),
(13,1,91399,0,0,36,0,0,0,0,0,0,'','Water! - living trainees only');

DELETE FROM `creature_text` WHERE `CreatureID`=48912;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48912,0,0,'Thank the Light! I''m parched!',12,0,34,0,0,0,49142,0,0,0,'Stormpike Trainee - drinks'),
(48912,0,1,'Ah, yer a lifesaver, lad!',12,0,33,0,0,0,49143,0,0,0,'Stormpike Trainee - drinks'),
(48912,0,2,'I feel like I could drink a lake!',12,0,33,0,0,0,49144,0,0,0,'Stormpike Trainee - drinks'),
(48912,1,0,'Ugh... I don''t feel so good.',12,0,25,1,0,0,49145,0,0,0,'Stormpike Trainee - poisoned'),
(48912,1,1,'So tired...',12,0,25,462,0,0,49146,0,0,0,'Stormpike Trainee - poisoned'),
(48912,1,2,'ARGH! THROAT ON FIRE!',12,0,25,5,0,0,49147,0,0,0,'Stormpike Trainee - poisoned'),
(48912,1,3,'Wha.. ungh...',12,0,25,6,0,0,49148,0,0,0,'Stormpike Trainee - poisoned');
