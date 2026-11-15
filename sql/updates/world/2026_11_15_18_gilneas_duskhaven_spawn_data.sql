-- Gilneas, Duskhaven - Stormglen: spawn data put back in line with the sniff (TDB 4.4.2, same entry within 6 yd; phase ids
-- mapped through the Gilneas auras 181->0x1000, 182->0x2000, 183->0x4000, 186 (Stormglen) -> 0x4000 as gate G2).

-- 3.8: four Swamp Crocolisks 36882 of the marsh had 29697 (0x7401: phase 1, 0x400, 0x1000, 0x2000, 0x4000), visible in
-- every stage and outside Gilneas' phasing; their four neighbours are 0x4000 (TDB 186). -> 0x4000.
UPDATE `creature` SET `phaseMask` = 16384 WHERE `id` = 36882 AND `phaseMask` = 29697 AND `guid` IN (239865, 239866, 239867, 239868);

-- 4.20: pre-quake Duskhaven people that Legion had in 0x7000 (so they stayed after the quake, beside their post-quake
-- copies): the sniff has them in 181 only (-> 0x1000, from the pillory reward to the quake): Krennan Aranas 36132 148794,
-- Duskhaven Watchmen 36602 148551 / 148555, Gilnean Mastiffs 36713 149049 / 149051 / 149137 / 149143 / 149147, Duskhaven
-- Villagers 36453 149043 / 149044 / 149060 / 149134; villager 149070 (TDB 181 + 182) -> 0x3000; villager 149045 (TDB 182 +
-- 183) -> 0x6000. Left: villager 149115 (no TDB match) and the Greymane Manor villagers (TDB 184, the manor stage: 0x7000
-- keeps them post-quake there).
UPDATE `creature` SET `phaseMask` = 4096 WHERE `phaseMask` = 28672 AND `id` IN (36132, 36602, 36713, 36453) AND `guid` IN (148794, 148551, 148555, 149049, 149051, 149137, 149143, 149147, 149043, 149044, 149060, 149134);
UPDATE `creature` SET `phaseMask` = 12288 WHERE `phaseMask` = 28672 AND `id` = 36453 AND `guid` = 149070;
UPDATE `creature` SET `phaseMask` = 24576 WHERE `phaseMask` = 28672 AND `id` = 36453 AND `guid` = 149045;

-- 4.19: Aderic's Repose (24602 Laid to Rest): each of 15 Disturbed Soil 201871 had a 65535 copy and a mask-1 copy on the
-- same spot (TDB: one mound each, phase 188). Phase definition 4714/1 adds 0x1 after the quake, so both showed. The
-- 65535 copies (which include 0x1) stay; the mask-1 copies go: 47943-47957.
DELETE FROM `gameobject` WHERE `id` = 201871 AND `phaseMask` = 1 AND `guid` BETWEEN 47943 AND 47957;

-- 4.16: the Drowning Watchmen 36440 float with the Drowning aura 68730 (TDB template addon; dummy aura, visual only). The
-- watchman AI removes it when he is picked up. No guid addon exists for them.
DELETE FROM `creature_template_addon` WHERE `entry` = 36440;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(36440, 0, 0, 0, 1, 0, '68730');
