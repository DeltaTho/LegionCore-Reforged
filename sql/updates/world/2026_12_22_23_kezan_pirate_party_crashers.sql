-- Kezan: Pirate Party Crashers (14115) - pirates don't pull a player walking by (MoP 2026_12_11_26, ADAPT; triage KB1-D3),
-- and they talk (MoP bulk 2026_10_04_14 rows 35200 0/1 + texts, ADAPT; second pass, gate item (a)).
-- Sourced: wiki Pirate Party Crashers Notes ("they will not aggro on the player merely by walking by").
-- Legion: MoP's REACT_DEFENSIVE does nothing here - SmartAI::MoveInLineOfSight (SmartAI.cpp:540-565) stops only for
-- REACT_PASSIVE and Creature::canStartAttack has no react check. Ours: passive on respawn and after every reset; the first
-- damage turns the pirate aggressive and it attacks the attacker (Unit::CombatStart skips AttackStart for a passive
-- creature, Unit.cpp:14958). Pack assistance calls SmartAI::AttackStart directly, which ignores the react state.
-- A first action that does no damage (taunt, snare, a miss) still starts the fight: the same pair on AGGRO (ids 7-8).
DELETE FROM `smart_scripts` WHERE `entryorguid`=35200 AND `source_type`=0 AND `id` IN (1,2,3,4,5,6,7,8);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35200,0,1,0,'',11,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Pirate Party Crasher - On Respawn - Set Passive'),
(35200,0,2,0,'',25,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Pirate Party Crasher - On Reset - Set Passive'),
(35200,0,3,4,'',32,0,100,0,1,100000,1000,1000,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Pirate Party Crasher - On Damaged - Set Aggressive'),
(35200,0,4,0,'',61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Pirate Party Crasher - Linked - Attack the attacker'),
(35200,0,5,0,'',1,0,20,0,10000,80000,10000,320000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Pirate Party Crasher - OOC (20%) - Say Line 0'),
(35200,0,6,0,'',4,0,60,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Pirate Party Crasher - On Aggro (60%) - Yell Line 1'),
(35200,0,7,8,'',4,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Pirate Party Crasher - On Aggro - Set Aggressive (a first action that does no damage)'),
(35200,0,8,0,'',61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Pirate Party Crasher - Linked - Attack the unit it engaged');

-- Texts: Legion has no creature_text for 35200 [V]. Group 0 = TDB 4.4.2's three rows (BT 35450/35449/35454, say; here 25 % each)
-- plus BT 35448 "Where be the booty?" (wiki quest page names it; same BT block 35447-35454). Group 1 = MoP's aggro yells,
-- given their BroadcastTextIDs (35447 "Yarr!", 35453 "It be gold we're after!"; hotfixes_legion.broadcast_text [V]).
-- On aggro: a passive pirate still enters combat when hit (Unit::SetInCombatState calls AI()->EnterCombat with no
-- react check, Unit.cpp:15017) -> SmartAI::EnterCombat -> SMART_EVENT_AGGRO (SmartAI.cpp:675).
DELETE FROM `creature_text` WHERE `CreatureID`=35200 AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(35200,0,0,'We be here courtesy o'' the trade prince.',12,0,25,0,0,0,35450,0,0,0,'Pirate Party Crasher - OOC'),
(35200,0,1,'Let''s have a dance!',12,0,25,0,0,0,35449,0,0,0,'Pirate Party Crasher - OOC'),
(35200,0,2,'Who be in charge here?',12,0,25,0,0,0,35454,0,0,0,'Pirate Party Crasher - OOC'),
(35200,0,3,'Where be the booty?',12,0,25,0,0,0,35448,0,0,0,'Pirate Party Crasher - OOC'),
(35200,1,0,'Yarr!',14,0,50,22,0,0,35447,0,0,0,'Pirate Party Crasher - Aggro'),
(35200,1,1,'It be gold we''re after!',14,0,50,22,0,0,35453,0,0,0,'Pirate Party Crasher - Aggro');
