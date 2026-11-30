-- Hillsbrad Foothills: about half the Generic Camera Targets (47943) showed as imps. The template lists display 20570
-- (CREATURE\IMP\IMP.M2) besides 11686 (InvisibleStalker), and ObjectMgr::ChooseDisplayId picks either at random for a creature
-- without the TRIGGER flag. MoP forces 11686 on all 24 spawns; do the same.
UPDATE `creature` SET `modelid` = 11686 WHERE `id` = 47943;
