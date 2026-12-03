-- The Lost Isles (25123 Throw It On the Ground!): Blastshadow drops his soulstone, Delicia speaks, and dies with him.
-- What the player sees: Delicia Whipsnaps says "Kill that goblin, quickly!" as she engages; when Blastshadow the
-- Brutemaster dies she yells "NOOOOOOO!" and dies too; his corpse always holds Blastshadow's Soulstone for a player on the
-- quest, and the stone used on his corpse gives the credit and the corpse vanishes a second later
-- (spell_li_blastshadows_soulstone).
-- Legion: Delicia had no texts and nothing ran on his death; the soulstone dropped 100 % from Delicia and 9.9 % from him,
-- while the stone only works on his corpse (13/73702 entry 39194, 2026_12_23_44 adds the dead check). The soulstone
-- chests 202574 are gone (2026_12_23_81), so his corpse is the stone's source.
-- Sourced: the two lines (TDB 12.1 39195 groups 0/1, BroadcastText 39341 / 39297, a say and a yell); "The succubus will
-- die when he does" (wiki); "grab the soulstone that pops up over his corpse" (Wowhead 25123, 2010-12-10 [+71]).
-- Ours: the aggro / death triggers, the pairing by spawn guid, the corpse loot at 100 % (retail's DB2 73703 summoned a
-- chest at his corpse instead).
-- The pairing: Legion's two pairs (mask 16384, both wandering 5 yd) stand 4.6 yd (242607 / 242608) and 2.5 yd
-- (242657 / 242656) apart, but Blastshadow 242607 is only 13.1 yd from the other Delicia 242656, and wandering and combat
-- move them further; a "closest Delicia" search kills the wrong one when her own died first. So each Blastshadow names
-- his own Delicia by guid (SMART_TARGET_CREATURE_GUID). A guid script replaces the entry script (SmartScript::GetScript),
-- so the two guid scripts repeat Legion's entry rows 0-3 unchanged (the entry rows stay for any other spawn). The
-- spawns' wander is kept: TDB 12.1 has both wandering (394431/394456, 394500/394501, wander 10) and static copies here,
-- so it is no source for one or the other. A dead Delicia (killed first) ignores the data (condition 22 ALIVE).
DELETE FROM `creature_text` WHERE `CreatureID` = 39195 AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`comment`) VALUES
(39195,0,0,'Kill that goblin, quickly!',12,0,100,0,0,0,39341,'Delicia Whipsnaps - on aggro'),
(39195,1,0,'NOOOOOOO!',14,0,100,0,0,0,39297,'Delicia Whipsnaps - on Blastshadow''s death');

-- Delicia: AIName is already SmartAI (id 0, Legion's Lash of Pain 75960 in combat, kept).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (39194, 39195) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39195 AND `source_type` = 0 AND `id` IN (1,2,3);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39194 AND `source_type` = 0 AND `id` = 4;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (-242607, -242657) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(39195,0,1,0,4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Delicia Whipsnaps - On Aggro - Say Line 0'),
(39195,0,2,3,38,0,100,0,1,1,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Delicia Whipsnaps - On Data 1 1 (Blastshadow died) - Yell Line 1'),
(39195,0,3,0,61,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Delicia Whipsnaps - Linked - Die'),
(-242607,0,0,0,8,0,100,0,73702,0,0,0,0,33,39276,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Blastshadow the Brutemaster (242607) - On Spellhit Blastshadow''s Soulstone - Kill Credit (entry row 0)'),
(-242607,0,1,0,0,0,100,1,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blastshadow the Brutemaster (242607) - In Combat - Say Line 0 (entry row 1)'),
(-242607,0,2,0,9,0,100,0,0,40,4500,6600,0,11,9613,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blastshadow the Brutemaster (242607) - Within 0-40 yd - Cast 9613 (entry row 2)'),
(-242607,0,3,0,0,0,100,0,2500,3700,20000,22000,0,11,32063,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blastshadow the Brutemaster (242607) - In Combat - Cast 32063 (entry row 3)'),
(-242607,0,4,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,10,242608,39195,0,0,0,0,0,0,'Blastshadow the Brutemaster (242607) - On Death - Set Data 1 1 on his Delicia Whipsnaps 242608'),
(-242657,0,0,0,8,0,100,0,73702,0,0,0,0,33,39276,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Blastshadow the Brutemaster (242657) - On Spellhit Blastshadow''s Soulstone - Kill Credit (entry row 0)'),
(-242657,0,1,0,0,0,100,1,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blastshadow the Brutemaster (242657) - In Combat - Say Line 0 (entry row 1)'),
(-242657,0,2,0,9,0,100,0,0,40,4500,6600,0,11,9613,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blastshadow the Brutemaster (242657) - Within 0-40 yd - Cast 9613 (entry row 2)'),
(-242657,0,3,0,0,0,100,0,2500,3700,20000,22000,0,11,32063,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Blastshadow the Brutemaster (242657) - In Combat - Cast 32063 (entry row 3)'),
(-242657,0,4,0,6,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,10,242656,39195,0,0,0,0,0,0,'Blastshadow the Brutemaster (242657) - On Death - Set Data 1 1 on his Delicia Whipsnaps 242656');

-- Delicia hears his death only while alive: a corpse's AI still gets SetData and would yell from the ground.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 3 AND `SourceEntry` = 39195 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,39195,0,0,36,0,0,0,0,0,0,'','Delicia Whipsnaps - On Data 1 1 (Blastshadow died) only while alive');

-- The soulstone: his corpse, always, for a player on the quest; Delicia no longer drops it.
DELETE FROM `creature_loot_template` WHERE `Entry` = 39195 AND `Item` = 52481;
-- The soulstone was Delicia's only loot row: her lootid would name an empty template (a load-time error line).
UPDATE `creature_template` SET `lootid` = 0 WHERE `entry` = 39195 AND `lootid` = 39195
  AND NOT EXISTS (SELECT 1 FROM `creature_loot_template` WHERE `Entry` = 39195);
UPDATE `creature_loot_template` SET `Chance` = 100, `QuestRequired` = 1 WHERE `Entry` = 39194 AND `Item` = 52481;

DELETE FROM `spell_script_names` WHERE `spell_id` = 73702 AND `ScriptName` = 'spell_li_blastshadows_soulstone';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(73702,'spell_li_blastshadows_soulstone');
