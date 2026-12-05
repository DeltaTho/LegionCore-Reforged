-- Durotar: the Clattering Scorpid's "%s is poisoning! Now set up your totem!" warning goes only to a victim on Never Trust a Big
-- Barb and a Smile (25165).
-- Player report: the warning "displays even when the user is not on that quest."
-- Cause: 2026_12_03_12 linked the TALK (id 3, target victim) to the Envenom timer (id 1, every 15-24 s), and a linked event runs
-- without a condition check (SmartScript.cpp: e.link -> ProcessEvent(linked) -> SMART_EVENT_LINK -> ProcessAction), so every victim
-- was warned.
-- Now: id 1 (Envenom + warning) runs only while the scorpid's victim has 25165 in progress; a twin row id 4 (same timers, Envenom
-- without the warning) runs otherwise. CONDITION_QUESTTAKEN (9) on ConditionTarget 1 = the scorpid resolves its hostile target (or a
-- pet's owner) and is true for QUEST_STATUS_INCOMPLETE only (ConditionMgr.cpp ~165-187). A victim switch between the two timers can
-- at worst bring one Envenom early. Everyone is still poisoned as before; the kill credit (id 2) is unchanged.
-- Legion rows overwritten: none (id 4 and both conditions are new).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3125 AND `source_type` = 0 AND `id` = 4;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(3125,0,4,0,'',0,0,100,0,2000,9000,15000,24000,0,11,73672,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Clattering Scorpid - In Combat - Cast Envenom (victim not on 25165: no warning)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 3125 AND `SourceId` = 0 AND `SourceGroup` IN (2, 5);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ScriptName`,`Comment`) VALUES
(22,2,3125,0,0,9,1,25165,0,0,0,'','Clattering Scorpid - Envenom + totem warning only while its victim is on 25165'),
(22,5,3125,0,0,9,1,25165,0,0,1,'','Clattering Scorpid - silent Envenom while its victim is not on 25165');
