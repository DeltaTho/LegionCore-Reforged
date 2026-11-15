-- Gilneas: In Need of Ingredients (14320) - handing in the crate plays the cutscene of the Forsaken ships (cinematic 168).
-- The reward spell 69296 effect 1 (ACTIVATE_OBJECT 8 = Open -> GameObject::Use -> camera) found no target: no implicit
-- target condition (Spell.cpp:703, TARGET_CHECK_ENTRY without conditions selects nothing for a GO), and the camera
-- 197337 (Legion guid 47156) has phaseMask 181, a phase id stored as a mask (bits 1|4|16|32|128), which a Duskhaven
-- player (1024|4096|8192) never shares.
-- Adapted from the MoP fork's 2026_10_09_13 (not in the ledger: came with the 38c50133 import).
-- The camera's mask (181 -> 0x1000, its TDB phase) is set in 87 with the other Duskhaven objects.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 2 AND `SourceEntry` = 69296;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 2, 69296, 0, 0, 31, 0, 5, 197337, 0, 0, 0, '', 'Invasion Camera effect 1 - targets Gilneas Invasion Camera 197337');
