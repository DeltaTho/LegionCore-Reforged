-- The Lost Isles: the Town-in-a-Box terrain (swap 661) gives way to the eruption terrain (swap 659) when Volcanoth dies.
-- phase_definitions 4720/1 (661, world map 681) was on from 14245 complete; its else group 0 already stopped at 24958
-- complete, but else group 1 (14245 rewarded) had no end, so from Volcanoth's death on both swaps were sent for tile 30_27
-- (Legion sends every active definition's swap, no priority). The client data shows 659 is the town after the eruption:
-- 0659_30_27 matches 661's ground on 41 of the 46 cells where 661 differs from 648 and holds 67 of its 94 models, burnt.
-- Now else group 1 also needs 24958 neither complete nor rewarded (as else group 0). Adds rows only, deleted by key first.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 4720 AND `SourceEntry` = 1 AND `SourceId` = 0
  AND `ElseGroup` = 1 AND `ConditionTypeOrReference` IN (8, 28) AND `ConditionTarget` = 0 AND `ConditionValue1` = 24958
  AND `ConditionValue2` = 0 AND `ConditionValue3` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
  `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 4720, 1, 0, 1, 28, 0, 24958, 0, 0, 1, 0, '', 'Lost Isles: Town in a Box terrain (661) ends when the eruption terrain (659) starts'),
(23, 4720, 1, 0, 1,  8, 0, 24958, 0, 0, 1, 0, '', 'Lost Isles: Town in a Box terrain (661) ends when the eruption terrain (659) starts');
