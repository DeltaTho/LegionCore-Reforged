-- Gilneas: six objects outside the city that held a phase id typed into phaseMask take the mask of their TDB phase.
-- TDB 4.4.2: 195579 (guid 236348) phase 181 = 0x1000 (68481, the Duskhaven stage after the pillory); 196400, 196401, 196404,
-- 206693 and King's Gate 196412 (guids 235514-235518, 235506) phase group 379 = phases 169-172 = 0x1|0x2|0x4|0x8 (the city's
-- opening stages). They get 0x2|0x4|0x8 = 14 without 0x1: definitions 4714/1-2 give every zone-4714 player 0x1 from 14386
-- on, which would show these closed doors after the quake. Legion's values (182, 190, 194) lit bits 0x10-0x80 that no
-- stage owns (phasing.md section 2).
UPDATE `gameobject` SET `phaseMask` = 4096 WHERE `guid` = 46958 AND `id` = 195579 AND `phaseMask` = 190;
UPDATE `gameobject` SET `phaseMask` = 14 WHERE `guid` = 47177 AND `id` = 196400 AND `phaseMask` = 190;
UPDATE `gameobject` SET `phaseMask` = 14 WHERE `guid` = 47023 AND `id` = 196401 AND `phaseMask` = 194;
UPDATE `gameobject` SET `phaseMask` = 14 WHERE `guid` = 47179 AND `id` = 196404 AND `phaseMask` = 182;
UPDATE `gameobject` SET `phaseMask` = 14 WHERE `guid` = 47152 AND `id` = 206693 AND `phaseMask` = 182;
UPDATE `gameobject` SET `phaseMask` = 14 WHERE `guid` = 47181 AND `id` = 196412 AND `phaseMask` = 194;
