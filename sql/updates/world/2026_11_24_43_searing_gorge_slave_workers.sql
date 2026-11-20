-- Searing Gorge: Sweet, Horrible Freedom 28055 - Slave Workers can be talked to and freed.
--
-- Legion before this file: Slave Worker 5843 had npcflag 0, gossip_menu_id 0 and no AI name, so menu 12271 (text 17235, the
-- three greetings, and option 0 "Come on, let's get out of here!", BroadcastText 47635: both already in Legion) never showed;
-- the quest could only be done by killing slaves. Its six lines are in Legion as sniffed chatter (creature_text groups 3 / 4,
-- with timers no AI of a slave plays): they stay; groups 0 / 1 are added for the script.
--
-- What the player sees now: a slave greets him with one of three lines and offers "Come on, let's get out of here!"; picking it
-- closes the window and either the slave thanks him (47639-47641), counts for the quest and runs off towards the Slag Pit
-- entrance before vanishing (it can still be killed for a second credit while it runs), or refuses (47636-47638), turns Dark
-- Iron and attacks (kill it for the credit). Killing any slave still counts. Slaves still sunder armor in a fight (the generic
-- AI did it from creature_template_spell 11971; SmartAI ignores that list, so it is a row now).
-- Sourced: the option, the six lines, flee or fight, both credits (wiki; Wowhead 28055 2010-11-26 [+52] / [+35], 2011-11-29
-- [+16], 2011-11-01 [+8]). Ours: 3 in 4 flee, the run towards the entrance and the despawn 5 s later, faction 54 for a refuser,
-- the freeing credit (CALL_KILLEDMONSTER: the freer and his group in range; the tapper's group if the slave is tapped), the
-- restores on evade and respawn, the event phase that answers the option once (phase 1 from every reset, 2 once picked: Legion
-- runs sGossipSelect without the npcflag check, so a removed gossip flag alone would let a crafted re-select credit again).
-- Translation from MoP 535b20d7: MoP's "run 15 yd straight away" used SmartAI action 114 MOVE_OFFSET, which Legion does not have
-- (Legion 114 is RISE_UP): MOVE_TO_POS (69) to the Slag Pit entrance instead. Legion's gossip has no option npcflag: the
-- creature's GOSSIP flag is what shows option 0 (GossipDef.cpp GetRequiredNpcFlagForOption, None -> UNIT_NPC_FLAG_GOSSIP).
-- Legion rows overwritten: creature_template 5843 npcflag 0 -> 1, gossip_menu_id 0 -> 12271, AIName '' -> SmartAI.
-- Idempotent: DELETE + INSERT of own keys, absolute UPDATEs.

UPDATE `creature_template` SET `npcflag` = 1, `gossip_menu_id` = 12271, `AIName` = 'SmartAI', `ScriptName` = '' WHERE `entry` = 5843;

DELETE FROM `creature_text` WHERE `CreatureID` = 5843 AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(5843,0,0,'Never!  I love working for the Dark Iron!',12,0,100,0,0,0,47636,0,0,0,'Slave Worker - refuses'),
(5843,0,1,'Intruder!  The intruder is trying to save me!',12,0,100,0,0,0,47637,0,0,0,'Slave Worker - refuses'),
(5843,0,2,'I''ll never leave!  I wouldn''t know what to do outside!',12,0,100,0,0,0,47638,0,0,0,'Slave Worker - refuses'),
(5843,1,0,'I knew the Thorium Brotherhood would come through!',12,0,100,0,0,0,47639,0,0,0,'Slave Worker - freed'),
(5843,1,1,'Oh, thank you!  Thank you!',12,0,100,0,0,0,47640,0,0,0,'Slave Worker - freed'),
(5843,1,2,'It''s about time!  I''m sick of being a slave!',12,0,100,0,0,0,47641,0,0,0,'Slave Worker - freed');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 5843 AND `source_type` = 0 AND `id` BETWEEN 0 AND 7;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (584300,584301) AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(5843,0,0,0,'',0,0,100,0,3000,5000,7000,11000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Slave Worker - In Combat - Cast Sunder Armor'),
(5843,0,1,2,'',62,1,100,0,12271,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Slave Worker - On Gossip Option 0 Selected - Close Gossip'),
(5843,0,2,7,'',61,0,100,0,0,0,0,0,0,87,584300,584300,584300,584301,0,0,1,0,0,0,0,0,0,0,0,'Slave Worker - On Gossip Option 0 Selected - Flee (3 in 4) or Fight'),
(5843,0,3,4,'',7,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Slave Worker - On Evade - Restore Faction'),
(5843,0,4,0,'',61,0,100,0,0,0,0,0,0,81,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Slave Worker - On Evade - Restore Gossip Flag'),
(5843,0,5,0,'',11,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Slave Worker - On Respawn - React Aggressive'),
(5843,0,6,0,'',25,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Slave Worker - On Reset - Phase 1 (the option answers)'),
(5843,0,7,0,'',61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Slave Worker - On Gossip Option 0 Selected - Phase 2 (answered once)'),
(584300,9,0,0,'',0,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Slave Worker - Freed - Remove Gossip Flag'),
(584300,9,1,0,'',0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Slave Worker - Freed - Say Thanks'),
(584300,9,2,0,'',0,0,100,0,0,0,0,0,0,33,5843,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Slave Worker - Freed - Quest Credit to Freer'),
(584300,9,3,0,'',0,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Slave Worker - Freed - React Passive'),
(584300,9,4,0,'',0,0,100,0,1000,1000,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Slave Worker - Freed - Run'),
(584300,9,5,0,'',0,0,100,0,0,0,0,0,0,69,0,0,0,0,0,0,8,0,0,0,0,-6867.7,-1232.9,176.8,0,'Slave Worker - Freed - Run Off towards the Slag Pit Entrance (ours)'),
(584300,9,6,0,'',0,0,100,0,5000,5000,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Slave Worker - Freed - Despawn'),
(584301,9,0,0,'',0,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Slave Worker - Refuses - Remove Gossip Flag'),
(584301,9,1,0,'',0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Slave Worker - Refuses - Say Refusal'),
(584301,9,2,0,'',0,0,100,0,0,0,0,0,0,2,54,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Slave Worker - Refuses - Set Faction Dark Iron'),
(584301,9,3,0,'',0,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Slave Worker - Refuses - Attack Invoker');
