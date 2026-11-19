-- Western Plaguelands: The Ravenian and Rattlegore (Andorhal) and the Felstone Field Opengut Behemoth fight with their sniffed abilities.
-- Legion: 44317, 44318 and 45098 have neither AIName nor ScriptName and run the generic AggressorAI, which casts their
-- creature_template_spell list (Trample/Cleave, Ground Slash/Mutilate, Cleave/Scourge Hook) from the pull on its own timer.
-- Sourced: TDB 12.1.0 smart_scripts row by row (identical in TDB 4.4.2 and in MoP's rows), timers and targets included. Self
-- targets only on area spells (Trample 15550: caster area; Ground Slash 86079: cone in front of the caster).
-- The Behemoth's rows aim at its victim, a player or a mobilized Forsaken Trooper alike (scope C's trooper script needs nothing
-- from it). No scope scripts these entries (A's npc_wpl_opengut_behemoth is the Andorhal Behemoth).
-- Legion rows overwritten: creature_template.AIName '' -> SmartAI of 44317, 44318, 45098 (their generic AI). No smart_scripts,
-- creature_text or creature_action rows exist for them; no spawn has a guid row.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `ScriptName`='' AND `entry` IN (44317,44318,45098);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (44317,44318,45098);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44317,0,0,0,'',9,0,100,0,0,8,15000,25000,0,11,15550,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'The Ravenian - Within 0-8 yd - Cast Trample'),
(44317,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,40504,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'The Ravenian - In Combat - Cast Cleave'),
(44318,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,86085,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Rattlegore - In Combat - Cast Mutilate'),
(44318,0,1,0,'',9,0,100,0,0,5,15000,18000,0,11,86079,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Rattlegore - Within 0-5 yd - Cast Ground Slash'),
(45098,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,40504,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Opengut Behemoth - In Combat - Cast Cleave'),
(45098,0,1,0,'',9,0,100,0,8,40,10000,12000,0,11,50335,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Opengut Behemoth - Within 8-40 yd - Cast Scourge Hook');
