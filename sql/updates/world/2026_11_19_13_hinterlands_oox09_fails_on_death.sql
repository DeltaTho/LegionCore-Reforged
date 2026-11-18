-- The Hinterlands, Rescue OOX-09/HL! (836): the walking robot can be attacked by monsters (not by players), and if it is killed the
-- player who started the escort fails the quest; it can then be abandoned and taken again from the robot on the island.
-- Legion (its own escort, kept): the spawn (7806, feign dead) summons a walking 7806 on accept and despawns (ids 1-2); the walker
-- keeps the template's unit_flags 164738 (NON_ATTACKABLE, NOT_ATTACKABLE_1, IMMUNE_TO_PC, IMMUNE_TO_NPC, PACIFIED), so nothing can
-- hurt it and the quest can never fail.
-- Sourced: TDB 4.4.2 and 12.1.0 smart_scripts 7806: on accept the robot stores the accepting player (780600 id 0, STORE_TARGET_LIST
-- 1 from the invoker), drops IMMUNE_TO_NPC for the walk (780600 id 4; TDB template unit_flags 768 = IMMUNE_TO_PC + IMMUNE_TO_NPC,
-- so players still can't attack it), and on its death fails 836 for the stored player (id 6, FAIL_QUEST, target STORED 1). No
-- distance fail (TDB WP_START quest 0, escort target itself), as Legion. Player::FailQuest only fails a quest in progress since
-- the core commit before this one, so a player who abandoned 836 mid-run is untouched.
-- Ours (Legion's design summons the walker): the spawn stores the player, summons the walker and hands it the stored player
-- (SEND_TARGET_TO_TARGET 1 to the 7806 within 1 yd: CREATURE_DISTANCE skips the caster itself, SmartScript.cpp; the walker is
-- added to the map inside SummonCreature, standing on the spawn's spot) before it despawns. The walker removes NON_ATTACKABLE,
-- NOT_ATTACKABLE_1 and IMMUNE_TO_NPC (642), the three of Legion's flags that stop NPC attacks (Unit::_IsValidAttackTarget);
-- IMMUNE_TO_PC and PACIFIED stay (players can't attack it, it doesn't fight back: Legion's walk is REACT_PASSIVE as the TDB's).
-- Legion numbers (enum_map, SmartScript.cpp): event 19 ACCEPTED_QUEST, 61 LINK, 6 DEATH, 7 EVADE, 11 RESPAWN; action 64
-- STORE_TARGET_LIST, 12 SUMMON_CREATURE, 100 SEND_TARGET_TO_TARGET, 19 REMOVE_UNIT_FLAG, 6 FAIL_QUEST, 28 REMOVEAURASFROMSPELL;
-- 8 SET_REACT_STATE (0 passive); target 7 ACTION_INVOKER, 11 CREATURE_DISTANCE (entry, maxDist), 12 STORED (id), 1 SELF.
-- Ours, so an attackable walker keeps walking after a fight: Legion re-applies the template addon's aura 29266 (Permanent Feign
-- Death, a stun) on every evade (CreatureAI::_EnterEvadeMode -> LoadCreaturesAddon), so a walker that had been in a fight would
-- lie down stunned and the escort could neither finish nor fail. The walker removes the aura on EVADE (id 12; SmartAI::EnterEvadeMode
-- processes EVADE after the addon reload). Removing 29266 runs its aura script's InitializeReactState (spell_generic.cpp
-- spell_creature_permanent_feign_death -> Creature::InitializeReactState: REACT_AGGRESSIVE), so id 12 links to id 13, which sets
-- the walker passive again as Legion's WP_START does. id 0 (cast 29266) moves from RESET to RESPAWN, the TDB's own event for the
-- robot's dead look (id 0 "On Respawn"; SmartAI::InitializeAI and JustRespawned): an escorting SmartAI gets no RESET after an
-- evade, so this is not what stops the stun, but it keeps any later reset of the walker from laying it down. The spawn is never
-- in a fight: feign dead at load and respawn as before.
-- Ours: the island robot (guid 103424) respawns after 300 s instead of 120 s. The 16-point walk takes about 130 s at its run speed,
-- the end script 26 s, plus any fights; with 120 s a player who abandoned and retook 836 from the respawned spawn could be failed by
-- the old walker's death (same stored player). 300 s covers the walk, the ambush and a couple of fights on the road.
-- Overwrites Legion rows: smart_scripts 7806 id 0 event_type (25 RESET -> 11 RESPAWN, parameters 0 = anywhere), id 1
-- (ACCEPTED_QUEST 836: SUMMON 7806 linked to id 2 -> STORE_TARGET_LIST linked to id 8; the summon moves to id 8 unchanged)
-- and creature 103424 spawntimesecs (120 -> 300). Adds 7806 ids 8-13 (2026_11_19_09's id 7 already links to id 10).
DELETE FROM `smart_scripts` WHERE `entryorguid`=7806 AND `source_type`=0 AND `id` IN (1,8,9,10,11,12,13);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(7806,0,1,8,'',19,0,100,0,836,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Homing Robot OOX-09/HL - On Quest Rescue OOX-09/HL! Taken - Store Invoker'),
(7806,0,8,9,'',61,0,100,0,0,0,0,0,0,12,7806,8,0,0,0,0,1,0,0,0,0,0,0,0,0,'Homing Robot OOX-09/HL - On Link - Summon Walking Homing Robot'),
(7806,0,9,2,'',61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,11,7806,1,0,0,0,0,0,0,'Homing Robot OOX-09/HL - On Link - Send Stored Player To Walking Robot'),
(7806,0,10,0,'',61,0,100,0,0,0,0,0,0,19,642,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Homing Robot OOX-09/HL - On Link - Remove Unit Flags Non Attackable and Immune To NPC'),
(7806,0,11,0,'',6,0,100,0,0,0,0,0,0,6,836,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Homing Robot OOX-09/HL - On Death - Fail Quest Rescue OOX-09/HL!'),
(7806,0,12,13,'',7,0,100,0,0,0,0,0,0,28,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Homing Robot OOX-09/HL - On Evade - Remove Permanent Feign Death'),
(7806,0,13,0,'',61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Homing Robot OOX-09/HL - On Link - Set React State Passive');
UPDATE `smart_scripts` SET `event_type`=11,`event_param1`=0,`event_param2`=0,`event_param3`=0 WHERE `entryorguid`=7806 AND `source_type`=0 AND `id`=0;
UPDATE `creature` SET `spawntimesecs`=300 WHERE `guid`=103424 AND `id`=7806;
