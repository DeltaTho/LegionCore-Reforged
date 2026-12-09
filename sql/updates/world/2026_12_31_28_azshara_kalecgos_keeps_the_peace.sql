-- Azshara: Fade to Black (24467): Kalecgos no longer fights Twilight Lord Katrana and Malicion when they respawn beside him.
--
-- What the player sees: after his breath and his transform, Kalec stands at the altar as the quest ender for two minutes
-- without attacking (or being attacked by) Katrana 36638 and Malicion 36649 when they come back 13-15 yd from him, so the
-- next quester can still tag Katrana and earns his own Malicion credit.
-- Cause: 2026_12_30_30 gave Kalecgos 36689 faction 2110 (both TDBs; Legion had 35), hostile to their 2146 (FactionTemplate
-- 2110 EnemyGroup 8 holds 2146's FactionGroup 8; 2146's EnemyGroup 1 does not hold 2110's group 0, so only he would
-- start it), with an aggressive default react state and 120 s at the altar; Katrana respawns after 120 s.
-- SmartAI::MoveInLineOfSight (SmartAI.cpp:540-573) -> Creature::canStartAttack would start the fight.
-- TDB 12.1 has faction 2110, unit_flags 0 and no SmartAI for him (its scene is not scripted there), so nothing to copy.
-- Now: on Just Summoned he turns passive (SMART_ACTION_SET_REACT_STATE 8, REACT_PASSIVE 0): he starts no fight; his breath
-- is a scripted cast and needs no react state. After the transform he gets UNIT_FLAG_IMMUNE_TO_NPC 0x200 (SET_UNIT_FLAG
-- 18; UnitDefines.h:144), so neither side can attack the other (Unit::_IsValidAttackTarget, Unit.cpp:15230-15232). Not
-- before the transform: the flag would also make his Frostfire Breath 69841 (school damage) an invalid attack on Malicion.
-- Changes smart_scripts 36689 id 1 link 0 -> 10, id 9 link 0 -> 11 (rows of 2026_12_30_30); adds ids 10 and 11.
UPDATE `smart_scripts` SET `link` = 10 WHERE `entryorguid` = 36689 AND `source_type` = 0 AND `id` = 1 AND `event_type` = 61 AND `action_type` = 83;
UPDATE `smart_scripts` SET `link` = 11 WHERE `entryorguid` = 36689 AND `source_type` = 0 AND `id` = 9 AND `event_type` = 61 AND `action_type` = 41;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36689 AND `source_type` = 0 AND `id` IN (10,11);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36689,0,10,0,'',61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kalecgos - Linked - Set Reactstate Passive'),
(36689,0,11,0,'',61,0,100,0,0,0,0,0,0,18,512,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kalecgos - Linked - Set Unit Flag Immune To NPC');
