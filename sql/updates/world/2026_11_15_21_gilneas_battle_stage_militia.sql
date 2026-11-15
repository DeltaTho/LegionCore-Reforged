-- Gilneas: Ten Gilnean Militia 38221 (Livery Outpost gate, the jail, Greymane Court) stood in 0x44000, so they showed from 14386
--    on, long before the battle. TDB 4.4.2 has all 84 of its 38221 spawns in phase 187 = 0x40000 (69485, the battle
--    stage); the four at the gate stand on TDB spots exactly.
UPDATE `creature` SET `phaseMask` = 262144 WHERE `id` = 38221 AND `map` = 654 AND `phaseMask` = 278528 AND `guid` IN (148030, 148031, 148108, 148109, 148111, 148112, 148116, 148117, 148118, 148119);
