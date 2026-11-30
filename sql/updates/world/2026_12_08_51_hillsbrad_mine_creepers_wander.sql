-- Hillsbrad Foothills, Azurelode Mine: the Domesticated Mine Creepers and their Baby roam around their spawn points, as the
-- zone's Domesticated Creepers 2349 do (2026_12_07_33: wander 3, so they stay in their spots).
-- Cause: all ten 47205 spawns and the one 47565 had MovementType 0 / spawndist 0, no addon path or formation. They were left
-- static in 2026_12_07_33 because moving would start fights with the webbed humans; the webs now keep the creepers off
-- (2026_12_08_50), and a freed human is meant to be their target.
UPDATE `creature` SET `MovementType`=1,`spawndist`=3 WHERE `id`=47205 AND `guid` IN
(130716,130938,130947,130950,130972,131196,131198,131199,131215,131227);
UPDATE `creature` SET `MovementType`=1,`spawndist`=3 WHERE `id`=47565 AND `guid`=131186;
