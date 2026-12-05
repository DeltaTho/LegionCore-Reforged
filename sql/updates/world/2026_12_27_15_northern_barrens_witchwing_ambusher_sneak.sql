-- Northern Barrens: Witchwing Ambushers lie in wait stealthed, as their name says.
-- Sourced: TDB 12.1.0 and 4.4.2 template addon auras '7939 22766'; MoP sets '22766' (16869f8c). 7939 is not a 7.3.5 spell
-- (nor a 5.4.8 one); 22766 Sneak is (aura 16 MOD_STEALTH, aura 33 -50% speed on self, unchanged). Legion's template addon
-- for 3279 has auras NULL; its 4 spawns (zone 17) have no guid creature_addon, so the template aura reaches all of them,
-- and creature addon auras are re-applied after each evade (LoadCreaturesAddon).
-- Overwrites Legion creature_template_addon 3279 auras NULL -> '22766' (the other fields stay: bytes2 1).
UPDATE `creature_template_addon` SET `auras` = '22766' WHERE `entry` = 3279;
