-- Gilneas, 24681 "They Have Allies, But So Do We": the Wolfmaw Outriders 37938 and Orcish War Machines 37921 on the
-- Headlands (area 4725) were in phaseMask 65535, so every Gilneas stage saw them (a Duskhaven-era player too). TDB 4.4.2
-- and 12.1.0 put them in phase 189 with the Orc Raiders 37916, which Legion holds in 0x100000 (70695, 24679 rewarded).
UPDATE `creature` SET `phaseMask` = 1048576 WHERE `map` = 654 AND `areaId` = 4725 AND `id` IN (37921, 37938) AND `phaseMask` = 65535;
-- Two of those outriders (239880, 239881) stand 1.3-1.5 yd from a Riding War Wolf 37939 (148069, 148077), whose
-- vehicle_template_accessory row already seats a Wolfmaw Outrider 37938 on it: a second, loose rider on each wolf. Removed
-- (no addon, SmartAI, formation, pool, event or linked-respawn row). TDB 4.4.2 / 12.1.0 spawn no static outrider there (their three stand 40+ yd away).
DELETE FROM `creature` WHERE `guid` IN (239880, 239881) AND `id` = 37938;
