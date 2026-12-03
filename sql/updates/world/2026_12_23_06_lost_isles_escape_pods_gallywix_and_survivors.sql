-- The Lost Isles, 14001 / 14474 Goblin Escape Pods: Gallywix comes out of the first pod, the survivors out of the others
-- (dossier L1 port table row 250 + Legion-only 14001 #5/#6). Data only (SmartGameObjectAI + conditions).
--
-- Legion today (verified): GO 195188 is a goober with no AI; its event 195188 (event_scripts) gives the kill credit 34748
-- (command 8) and summons a Goblin Survivor 34748 (command 10) at the player's side (x/y/z 0 -> WorldObject::SummonCreature
-- takes a close point, Object.cpp:3014-3018), which stands there for 15 s. Gallywix never appears. The survivor's SmartAI
-- (34748 id 0, event 11) talks to PLAYER_RANGE 30/0.
-- Sources: comments 14001 2010-12-13 [+6], 14474 2011-02-05 [+9] ("The first time you break open a pod it'll be Gallywix
-- inside ... 'Hello there <name>. So nice of you to rescue me. No hard feelings, right?'"); survivors' lines (wiki); MoP's
-- pod SAI (summon spells 67845 Summon Trade Prince Gallywix, SummonProperties 942 = personal; 66137 Summon Live Goblin
-- Survivor, props 64) and the swim to the beach (617.3, 3142.3, MoP 3474800/3564900, ours).
-- Now: the pod's SmartGameObjectAI fires on GO_STATE_CHANGED 2 (GameObject::Use goober -> SetLootState(GO_ACTIVATED, user)
-- -> SmartGameObjectAI::OnStateChanged with the player as invoker, GameObject.cpp:2791-2794, SmartAI.cpp:1076). Which actor:
-- CONDITION_QUEST_OBJECTIVE_DONE (41, ObjectID 34748, count 0 = any progress; ConditionMgr.cpp:238-245) on the invoker: no
-- progress on 14001 nor 14474 -> Gallywix; progress on either -> a survivor. The credit stays in event_scripts (queued by
-- ScriptsStart, processed after the SmartAI event), so the first pod sees 0 progress. This needs no aura, so a relog cannot
-- bring Gallywix back (MoP's 67433 + AuraScript are not needed). Abandon + retake: Gallywix again (progress reset).
-- The event_scripts command 10 (survivor at the side, silent) is removed: replaced by the SmartAI summon.
-- Ours: the trigger (MoP's), the condition on objective progress (Legion has the condition MoP lacked), and the quest in the
-- log (QUESTTAKEN, incomplete) on both rows: a player who has done his pod quest summons nobody from a pod.
-- Idempotent: DELETE + INSERT on full keys; absolute UPDATEs.

UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` = 195188 AND `ScriptName` = '';
DELETE FROM `event_scripts` WHERE `id` = 195188 AND `command` = 10 AND `datalong` = 34748;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 195188 AND `source_type` = 1 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(195188,1,0,0,'',70,0,100,0,2,0,0,0,0,85,67845,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Goblin Escape Pod - On Opened - Invoker Cast Summon Trade Prince Gallywix (first pod)'),
(195188,1,1,0,'',70,0,100,0,2,0,0,0,0,85,66137,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Goblin Escape Pod - On Opened - Invoker Cast Summon Live Goblin Survivor (later pods)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` IN (1, 2) AND `SourceEntry` = 195188 AND `SourceId` = 1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,195188,1,0,9,0,14001,0,0,0,0,'','Goblin Escape Pod - Gallywix: 14001 in the log (incomplete)'),
(22,1,195188,1,0,41,0,14001,34748,0,1,0,'','Goblin Escape Pod - Gallywix: no survivor rescued yet on 14001'),
(22,1,195188,1,0,41,0,14474,34748,0,1,0,'','Goblin Escape Pod - Gallywix: and none on 14474'),
(22,1,195188,1,1,9,0,14474,0,0,0,0,'','Goblin Escape Pod - Gallywix: or 14474 in the log (incomplete)'),
(22,1,195188,1,1,41,0,14001,34748,0,1,0,'','Goblin Escape Pod - Gallywix: no survivor rescued yet on 14001'),
(22,1,195188,1,1,41,0,14474,34748,0,1,0,'','Goblin Escape Pod - Gallywix: and none on 14474'),
(22,2,195188,1,0,9,0,14001,0,0,0,0,'','Goblin Escape Pod - survivor: 14001 in the log (incomplete)'),
(22,2,195188,1,0,41,0,14001,34748,0,0,0,'','Goblin Escape Pod - survivor: a pod already opened on 14001'),
(22,2,195188,1,1,9,0,14474,0,0,0,0,'','Goblin Escape Pod - survivor: or 14474 in the log (incomplete)'),
(22,2,195188,1,1,41,0,14474,34748,0,0,0,'','Goblin Escape Pod - survivor: a pod already opened on 14474');

-- The two actors: a line to the rescuer, a swim to the beach, gone after 14 s (MoP 3474800 / 3564900).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35649 AND `ScriptName` = '';
DELETE FROM `creature_text` WHERE `CreatureID` = 35649 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(35649,0,0,'Hello there, $n. So nice of you to rescue me. No hard feelings, right?',12,0,100,3,0,19562,35947,0,0,0,'Trade Prince Gallywix - escape pod (TDB 1210)');
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (34748, 35649) AND `source_type` = 0 AND `id` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3474800, 3564900) AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34748,0,0,0,'',54,0,100,0,0,0,0,0,0,80,3474800,0,2,0,0,0,1,0,0,0,0,0,0,0,0,'Goblin Survivor - On Just Summoned - Run Script'),
(35649,0,0,0,'',54,0,100,0,0,0,0,0,0,80,3564900,0,2,0,0,0,1,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - On Just Summoned - Run Script'),
(3474800,9,0,0,'',0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Goblin Survivor - Say Line 0 to the rescuer'),
(3474800,9,1,0,'',0,0,100,0,2500,2500,0,0,0,69,1,0,0,0,0,0,8,0,0,0,0,617.317,3142.26,-0.114589,0,'Goblin Survivor - Swim to the beach'),
(3474800,9,2,0,'',0,0,100,0,11500,11500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Goblin Survivor - Despawn'),
(3564900,9,0,0,'',0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - Say Line 0 to the rescuer'),
(3564900,9,1,0,'',0,0,100,0,2500,2500,0,0,0,69,1,0,0,0,0,0,8,0,0,0,0,617.317,3142.26,-0.114589,0,'Trade Prince Gallywix - Swim to the beach'),
(3564900,9,2,0,'',0,0,100,0,11500,11500,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Trade Prince Gallywix - Despawn');
