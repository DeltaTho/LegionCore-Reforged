-- Northern Barrens: Nozzlepot offers They Call Him Swiftdagger. He Kills Harpies. (28877) after Read the Manual (14006), like
-- its twin breadcrumb, the rocket ride 29094, instead of to any passer-by.
-- Legion: 28877 PrevQuestID 0, so Nozzlepot 34698 offers it on first contact, ahead of the Samophlange chain it closes.
-- 29094 already has PrevQuestID 14006 in Legion (nothing to do for it). Sourced: both TDBs (28877 / 29094 follow 14006;
-- G-I G16, MoP 94039024, which also sets BreadcrumbForQuestId 867, a column Legion lacks).
-- Needs S1's 2026_12_26_04 (867 PrevQuestID 28877 -> 0, 28877/29094 NextQuestID 867 -> 0): with it 867 no longer depends on
-- 28877, so this gate only moves the breadcrumb. 14006 is reachable (14004 -> 14006, Sputtervalve 3442).
UPDATE `quest_template_addon` SET `PrevQuestID` = 14006 WHERE `ID` = 28877;
