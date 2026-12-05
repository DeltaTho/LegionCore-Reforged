-- Northern Barrens: Break Samophlange 13727 (Sputtervalve 29024, Wenikee 29027) aims at the samophlange only, and Wenikee's
-- samophlange lasts until she breaks it.
-- 13727 effect 0 targets TARGET_GAMEOBJECT_NEARBY_ENTRY with no conditions row in Legion, so it took the nearest gameobject of
-- any entry within 5 yd (in practice the summoned samophlange: nothing else stands that close). 2026_12_27_02 cited a Legion
-- condition 13/1/13727 that does not exist (review S11 M1); this adds it (CONDITION_OBJECT_ENTRY 31, TYPEID_GAMEOBJECT 5,
-- Samophlange 162024). Wenikee's samophlange was summoned for 7 s and broken at 7 s; the despawn timer has second granularity,
-- so it could be gone first (review M2): now 10 s. Ours: both. Only this section's own rows change.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 13727 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 13727, 0, 0, 31, 0, 5, 162024, 0, 0, 0, '', 'Break Samophlange - target the Samophlange');
UPDATE `smart_scripts` SET `action_param2` = 10, `comment` = 'Wenikee Boltbucket - On Script - Summon Samophlange beside her (10 s)'
  WHERE `entryorguid` = 931600 AND `source_type` = 9 AND `id` = 1 AND `action_type` = 50;
