-- Gilneas: the herb and copper nodes of the Blackwald, Tal'doren and the hills around them show, and Knee-Deep's torch
-- kills the tunnel's Graveyard Rats.
-- 1. 46 gathering nodes (Silverleaf 1617, Peacebloom 1618, Earthroot 1619, Copper Vein 1731) in areas 4714/4730/4732/4734/
--    4794/4841/4842 held the phase id 194 typed into phaseMask (0x2|0x40|0x80: only the city's attack stage, never granted
--    out here), so they were invisible. TDB 4.4.2 has every node of these areas in phase 186 (0x20000), which doesn't fit
--    gameobject's uint16 phase mask in the core and is never granted in Legion (gate ruling G2); 0x4000 (68483, from 14386
--    rewarded, never ends) is the stage the player has here from Duskhaven on, as the Duskhaven part of the port does for its
--    four nodes (47008, 47045, 47183, 47191).
UPDATE `gameobject` SET `phaseMask` = 16384 WHERE `map` = 654 AND `phaseMask` = 194 AND `id` IN (1617, 1618, 1619, 1731) AND `guid` IN (46997, 47220, 47218, 47024, 47217, 47026, 47027, 47216, 47030, 47106, 47103, 47104, 47086, 47111, 47100, 47101, 47031, 47033, 47058, 47059, 47075, 47076, 47077, 47079, 47084, 47182, 47223, 47192, 47193, 47194, 47219, 47120, 47125, 47105, 47109, 47112, 47113, 47212, 47184, 47028, 47025, 47006, 47069, 47199, 47200, 47102);
-- 2. Knee-Deep (24678): Swing Torch (70631, the torch 50220's DUMMY on TARGET_UNIT_SRC_AREA_ENTRY) kills the Graveyard Rats
--    37889 it hits, as MoP's rows (mop_world smart_scripts 37889 id 0, conditions 13/1/70631). The quest has no objectives
--    (complete on accept, ended by Krennan 38144): the credit does not depend on it.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 37889 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37889 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37889, 0, 0, 0, '', 8, 0, 100, 0, 70631, 0, 0, 0, 0, 37, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Graveyard Rat - On Spellhit Swing Torch - Die');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 70631;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 70631, 0, 0, 31, 0, 3, 37889, 0, 0, 0, '', 'Swing Torch - targets Graveyard Rat');
