-- The Hinterlands, Shadra'Alor: the Deathstalker Lookout shows the PvP flag like the other Forsaken of Hiri'watha.
-- Legion before: creature_template_addon bytes2 1 (sheath only). Apothecary Surlis 42896 and Darkcleric Marnal 42898 already
-- carry 257 in Legion. The core applies the addon PvP bit since 8c60eb40 (set-only).
-- Sourced: TDB 4.4.2 and 1210 creature_template_addon PvPFlags 1 for 43299 (MoP c23d7f88).
-- Overwrites Legion's creature_template_addon 43299 bytes2 (1 -> 257); bit-only.
UPDATE `creature_template_addon` SET `bytes2`=`bytes2`|0x100 WHERE `entry`=43299;
