-- The Lost Isles: the Teraptor Matriarch 36735 (one spawn at the crash site, 170-172) is a level-20 elite, not level 63.
-- Legion's 63 has no source and no scaling row; TDB 4.4.2 and MoP: 20.
UPDATE `creature_template` SET `minlevel` = 20, `maxlevel` = 20 WHERE `entry` = 36735;
