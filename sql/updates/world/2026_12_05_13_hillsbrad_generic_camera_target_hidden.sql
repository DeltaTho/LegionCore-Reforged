-- Hillsbrad Foothills: the Generic Camera Targets (47943; Burnside's Arcane Storm targets and the Sludge Fields camera target)
-- showed a Moonbeam Visual (84660, template addon aura) and could be selected. Retail (TDB 1210) and MoP have no aura on them
-- and unit_flags 0x2000100 (NOT_SELECTABLE | IMMUNE_TO_PC). Arcane Storm (89160) still finds them: with a condition (13/1/89160
-- -> 47943) WorldObjectSpellTargetCheck decides by the condition alone.
UPDATE `creature_template` SET `unit_flags` = 33554688 WHERE `entry` = 47943;
UPDATE `creature_template_addon` SET `auras` = NULL WHERE `entry` = 47943;
