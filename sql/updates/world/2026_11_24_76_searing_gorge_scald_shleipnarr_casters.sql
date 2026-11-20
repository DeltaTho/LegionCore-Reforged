-- Searing Gorge: the rares Scald 8281 and Shleipnarr 8280 cast their spells (Scald's Immolate 11962 and the others that cost
-- mana) instead of never.
-- Legion: both have unit_class 1 (warrior: no mana), so the mana-cost spells of their SmartAI rows (file _69) fail every time.
-- Sourced: TDB 4.4.2 = 12.1.0 creature_template unit_class 2 (paladin: mana) for 8280 and 8281 (and so does mop_world for 8281).
-- The other 40 entries of file _69 already match the TDB's unit_class.
-- Legion rows overwritten: creature_template 8280, 8281 unit_class 1 -> 2.
UPDATE `creature_template` SET `unit_class`=2 WHERE `entry` IN (8280,8281) AND `unit_class`=1;
