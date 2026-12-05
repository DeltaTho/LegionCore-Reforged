-- The Lost Isles (25123 Throw It On the Ground!): Delicia Whipsnaps yells "NOOOOOOO!" and dies when Blastshadow dies.
-- Her "only while alive" condition (source 22, event id 2) looked at condition target 0, the invoker. Blastshadow's death
-- reaches her through SET_DATA, which passes no invoker (SmartAI::SetData), so target 0 was empty and the condition always
-- failed (Condition::Meets returns false without an object): she never yelled and never died. Target 1 is Delicia herself.
UPDATE `conditions` SET `ConditionTarget` = 1
WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 3 AND `SourceEntry` = 39195 AND `SourceId` = 0
  AND `ElseGroup` = 0 AND `ConditionTypeOrReference` = 36;
