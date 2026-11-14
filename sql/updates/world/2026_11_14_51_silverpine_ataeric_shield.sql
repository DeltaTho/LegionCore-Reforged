-- Silverpine Forest, Transdimensional Warfare: Chapter III (27518): overload Archmage Ataeric's shield by killing Arcane Fiends near him
-- Legion's Ataeric could not be fought and his quest not completed: his template (unit_flags 303524, kept: likely
-- sniffed) makes him immune to players, stunned and silenced, so nobody could pull him, his in-combat fiend summons and
-- his 120-second death with the credit (players within 15 yards) never ran, and his untriggered shield cast failed
-- (Spell::CheckCasterAuras refuses a stunned caster).
-- The quest objective ("Overload Archmage Ataeric with arcane power to bring down the Transdimensional Shield"), his boss
-- whisper (broadcast 46925 "Destroy Arcane Fiends near Archmage Ataeric to overload the shield!") and the retail Arcane
-- Fiend script ("On Just Died - Cast Arcane Expulsion") describe the fight; the steps are ours (as on MoP, b179e298
-- 986_30, rebuilt for Legion): he stands shielded and beaming at his Archmage Target; when a player on Chapter III comes
-- within 30 yards he whispers and yells and summons an Arcane Fiend every 10 seconds; each fiend that dies within 15
-- yards of him strains the shield (his lines 2-5); at the fifth the shield breaks, he dies and every player within 60
-- yards is credited. Without a counter in Legion's SmartAI (event 77 has no handler, action 63 is STORE_VARIABLE_DECIMAL)
-- the steps are event phases: 1 idle, 2-6 the fight, 7 the end; the data-set rows run from the last step down, so one
-- fiend never advances two steps. If the shield is not broken within 3 minutes he goes back to idle.
-- His casts are triggered, so the stunned flag does not stop them.
-- Replaces Legion's smart_scripts 2120 ids 0-3 (shield cast untriggered, in-combat summon every 7 s, die after 120 s in
-- combat, credit within 15 yards: none of them can run on an immune Ataeric) and changes Legion's Arcane Fiend 45766 id 0
-- only by linking it to the new id 1 (its Arcane Expulsion cast stays as Legion has it).

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (2120,45766);
DELETE FROM `smart_scripts` WHERE `entryorguid`=2120 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (212000,212001) AND `source_type`=9;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45766 AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2120,0,0,1,25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - On Reset - Set Event Phase 1 (idle)'),
(2120,0,1,2,61,0,100,0,0,0,0,0,0,11,87251,34,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - On Reset - Cast Arcane Shield (triggered, aura not present)'),
(2120,0,2,0,61,0,100,0,0,0,0,0,0,11,85373,34,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - On Reset - Cast Dimensional Beam (triggered, aura not present)'),
(2120,0,3,4,10,1,100,0,0,30,5000,5000,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - On Hostile Player in LOS within 30 yards (phase 1, Chapter III) - Set Event Phase 2'),
(2120,0,4,5,61,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Linked - Say Line 1'),
(2120,0,5,6,61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Linked - Say Line 0 (boss whisper to the player)'),
(2120,0,6,0,61,0,100,0,0,0,0,0,0,80,212000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Linked - Run Script (back to idle after 3 minutes)'),
(2120,0,7,0,1,62,100,0,1000,1000,10000,10000,0,11,87253,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Out of Combat (phases 2-6) - Cast Summon Arcane Fiend'),
(2120,0,8,9,38,32,100,0,1,1,0,0,0,22,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - On Data Set 1 1 (phase 6) - Set Event Phase 7'),
(2120,0,9,0,61,0,100,0,0,0,0,0,0,80,212001,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Linked - Run Script (the shield breaks)'),
(2120,0,10,11,38,16,100,0,1,1,0,0,0,1,5,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - On Data Set 1 1 (phase 5) - Say Line 5'),
(2120,0,11,0,61,0,100,0,0,0,0,0,0,23,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Linked - Increment Event Phase'),
(2120,0,12,13,38,8,100,0,1,1,0,0,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - On Data Set 1 1 (phase 4) - Say Line 4'),
(2120,0,13,0,61,0,100,0,0,0,0,0,0,23,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Linked - Increment Event Phase'),
(2120,0,14,15,38,4,100,0,1,1,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - On Data Set 1 1 (phase 3) - Say Line 3'),
(2120,0,15,0,61,0,100,0,0,0,0,0,0,23,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Linked - Increment Event Phase'),
(2120,0,16,17,38,2,100,0,1,1,0,0,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - On Data Set 1 1 (phase 2) - Say Line 2'),
(2120,0,17,0,61,0,100,0,0,0,0,0,0,23,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Linked - Increment Event Phase'),
(212000,9,0,0,0,0,100,0,180000,180000,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Script - Back to idle (Event Phase 1)'),
(212001,9,0,0,0,0,100,0,0,0,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Script - Say Line 6'),
(212001,9,1,0,0,0,100,0,3000,3000,0,0,0,28,87251,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Script - Remove Arcane Shield'),
(212001,9,2,0,0,0,100,0,0,0,0,0,0,28,85373,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Script - Remove Dimensional Beam'),
(212001,9,3,0,0,0,100,0,2000,2000,0,0,0,1,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Script - Say Line 7'),
(212001,9,4,0,0,0,100,0,2000,2000,0,0,0,33,45769,0,0,0,0,0,18,60,0,0,0,0,0,0,0,'Archmage Ataeric - Script - Quest Credit Transdimensional Shield destroyed (players within 60 yards)'),
(212001,9,5,0,0,0,100,0,0,0,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archmage Ataeric - Script - Die'),
(45766,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,19,2120,15,0,0,0,0,0,0,'Arcane Fiend - On Just Died - Set Data 1 1 on Archmage Ataeric within 15 yards');
UPDATE `smart_scripts` SET `link`=1 WHERE `entryorguid`=45766 AND `source_type`=0 AND `id`=0;

-- His Dimensional Beam (85373) hits only his Archmage Target 45764 (mop_world's condition; Legion had none, and without one
-- the beam's area-entry target takes every unit in his visibility range)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=85373;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,85373,0,0,31,0,3,45764,0,0,0,'','Dimensional Beam - Archmage Target only');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=4 AND `SourceEntry`=2120 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,4,2120,0,0,9,0,27518,0,0,0,0,'','Archmage Ataeric - the fight starts only for a player on Transdimensional Warfare: Chapter III');

-- His lines (broadcast texts 46925, 45824-45829, 46922, all in 7.3.5); Legion had none
DELETE FROM `creature_text` WHERE `CreatureID`=2120;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(2120,0,0,'Destroy Arcane Fiends near Archmage Ataeric to overload the shield!',42,0,100,0,0,0,46925,0,0,0,'Archmage Ataeric - boss whisper to the player'),
(2120,1,0,'Minions, destroy the interloper! The shield must not come down!',14,0,100,0,0,0,45824,0,0,0,'Archmage Ataeric - the fight starts'),
(2120,2,0,'You will not succeed, monster!',14,0,100,0,0,0,45825,0,0,0,'Archmage Ataeric - first fiend'),
(2120,3,0,'We will... never... give up!',14,0,100,0,0,0,45826,0,0,0,'Archmage Ataeric - second fiend'),
(2120,4,0,'The armies of the Alliance will march upon your bones!',14,0,100,0,0,0,45827,0,0,0,'Archmage Ataeric - third fiend'),
(2120,5,0,'Lordaeron belongs to the Alliance. You only delay the inevitable...',14,0,100,0,0,0,45828,0,0,0,'Archmage Ataeric - fourth fiend'),
(2120,6,0,'The power...is too much...I cannot hold...any longer...',14,0,100,0,0,0,46922,0,0,0,'Archmage Ataeric - the shield breaks'),
(2120,7,0,'RUN! DO NOT LET THEM TURN YOU!',14,0,100,0,0,0,45829,0,0,0,'Archmage Ataeric - dying');
