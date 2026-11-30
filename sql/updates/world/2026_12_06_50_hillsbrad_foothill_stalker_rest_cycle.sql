-- Hillsbrad Foothills: the Foothill Stalkers 2385 roam a little, lie down for a while, get up and roam again.
--
-- Cause: in world_legion the 22 Hillsbrad spawns (map 0) stood still: MovementType 0, spawndist 0, no creature_addon, the
-- template addon standing (bytes1 0), AIName empty, no SmartAI. (The other 111 spawns of the entry are in Old Hillsbrad,
-- map 560, and already wander: MovementType 1, spawndist 3/7.)
--
-- Sources:
--  - TDB 12.1.0 and TDB 4.4.2: the same 22 map-0 positions with MovementType 0 / wander_distance 0, no creature_addon,
--    creature_template_addon StandState 0, and one SmartAI row: UPDATE_IC 5-8 s / 12-15 s cast Devour 89582 on the
--    victim. Neither scripts a rest cycle, so the sniffs give no stand-state evidence.
--  - mop_world: the same Devour row, wander_distance 0, StandState 0. No MoP commit for the entry.
--  - Map 560 spawns of the same entry in both TDBs: MovementType 1, wander_distance 3.
--  So the cycle is TrinityCore's usual idle-animal pattern, per entry with random timers so the cats do not sync.
--
-- Change:
--  - creature_template 2385: AIName SmartAI (template MovementType is already 1).
--  - The 22 map-0 spawns: MovementType 1, spawndist 5.
--  - SmartAI 2385 (this core's numbers, SmartScriptMgr.h):
--     0     UPDATE_IC 5-8 s, repeat 12-15 s: cast Devour 89582 on the victim (TDB row, Legion had lost it).
--     1-2   AGGRO: stand up (REMOVE_UNIT_FIELD_BYTES_1 3 from byte 0), event phase 0 so the cycle cannot lay the cat
--           down while it walks home after an evade (SmartAI only resets in JustReachedHome).
--     3-4   RESET (spawn, respawn, home after evade): stand up, event phase 1 (roaming).
--     5-7   phase 1, UPDATE_OOC 5-45 s, repeat 20-45 s: stop (RANDOM_MOVE 0 = MotionMaster::MoveIdle, which stops the
--           spline), lie down (SET_UNIT_FIELD_BYTES_1 3 = UNIT_STAND_STATE_SLEEP on byte 0), event phase 2.
--     8-10  phase 2, UPDATE_OOC 20-60 s, repeat 20-60 s: stand up, RANDOM_MOVE 5 (wander around the spawn point),
--           event phase 1.
--    A phase's timer only runs in that phase (SmartScript::UpdateTimer), so each rest and each roam is its own random
--    length. Unit::CombatStart also stands the cat up when a player hits it first.
--  - The entry SmartAI also runs on the Old Hillsbrad (map 560) cats; they wander already, now they rest too.

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=2385;

UPDATE `creature` SET `MovementType`=1, `spawndist`=5 WHERE `id`=2385 AND `map`=0 AND `guid` IN
(130446,130447,130508,130533,130605,130609,130610,130612,130626,130633,130682,130683,130690,130741,130755,130759,130851,
130852,130853,131013,131027,131260);

DELETE FROM `smart_scripts` WHERE `entryorguid`=2385 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`target_type`,`comment`) VALUES
(2385,0,0,0,0,0,100,0,5000,8000,12000,15000,11,89582,0,0,2,'Foothill Stalker - In Combat - Cast Devour'),
(2385,0,1,2,4,0,100,0,0,0,0,0,91,3,0,0,1,'Foothill Stalker - On Aggro - Stand Up'),
(2385,0,2,0,61,0,100,0,0,0,0,0,22,0,0,0,1,'Foothill Stalker - On Aggro - Set Event Phase 0'),
(2385,0,3,4,25,0,100,0,0,0,0,0,91,3,0,0,1,'Foothill Stalker - On Reset - Stand Up'),
(2385,0,4,0,61,0,100,0,0,0,0,0,22,1,0,0,1,'Foothill Stalker - On Reset - Set Event Phase 1'),
(2385,0,5,6,1,1,100,0,5000,45000,20000,45000,89,0,0,0,1,'Foothill Stalker - OOC (Phase 1) - Stop Moving'),
(2385,0,6,7,61,0,100,0,0,0,0,0,90,3,0,0,1,'Foothill Stalker - OOC (Phase 1) - Lie Down'),
(2385,0,7,0,61,0,100,0,0,0,0,0,22,2,0,0,1,'Foothill Stalker - OOC (Phase 1) - Set Event Phase 2'),
(2385,0,8,9,1,2,100,0,20000,60000,20000,60000,91,3,0,0,1,'Foothill Stalker - OOC (Phase 2) - Stand Up'),
(2385,0,9,10,61,0,100,0,0,0,0,0,89,5,0,0,1,'Foothill Stalker - OOC (Phase 2) - Random Move 5'),
(2385,0,10,0,61,0,100,0,0,0,0,0,22,1,0,0,1,'Foothill Stalker - OOC (Phase 2) - Set Event Phase 1');
