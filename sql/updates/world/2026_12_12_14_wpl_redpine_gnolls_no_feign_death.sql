-- Western Plaguelands: the Redpine Gnolls 44478 (28 spawns) and Redpine Shamans 44479 (17) no longer lie in Permanent Feign
-- Death 70628. UWOW's import put the aura in creature_template_addon, so every gnoll of the camps lay feigned and never used
-- its combat SmartAI rows (Hamstring; Lava Burst, Unleash Earth, flee). MoP (mop_world, no template addon, same unit_flags
-- 32768 / unit_flags2 2048) and both TDBs carry no aura on any of these spawns. Nothing relies on it: neither entry has
-- anything but combat rows (an aggro text and the casts) in smart_scripts, none of the 45 spawns has a creature_addon, no
-- quest objective, condition or src script names the entries or the aura for them.
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` IN (44478,44479) AND `auras` = '70628';
