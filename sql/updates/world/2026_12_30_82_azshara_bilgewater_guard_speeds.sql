-- Azshara: Bilgewater Bruiser 51509, Valormok Guard 51508 and Palace Mook 52018 move at their sniffed speeds.
-- Legion carries the old 8/7 base value (1.14286) where both TDBs (12.1 and 4.4.2) have 1: speed_walk on 51508 / 51509,
-- speed_run on 52018 (port-diff "TDB 12.1 vs Legion", STRONG minor). No script depends on either value (none of the three has
-- an AIName, ScriptName or SmartAI row). Overwrites those three template fields, nothing else.
UPDATE `creature_template` SET `speed_walk` = 1 WHERE `entry` IN (51508, 51509) AND ABS(`speed_walk` - 1.14286) < 0.001;
UPDATE `creature_template` SET `speed_run` = 1 WHERE `entry` = 52018 AND ABS(`speed_run` - 1.14286) < 0.001;
