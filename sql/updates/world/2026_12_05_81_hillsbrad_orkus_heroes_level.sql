-- Hillsbrad Foothills, Heroes of the Horde!: Kingslayer Orkus (48503) hit like a wet noodle while holding off Vanndar, Balinda and
-- Ivar (48508/48507, level 83). His template is level 1, so Creature::SelectLevel built level-1 weapon damage and attack power for
-- him; npc_hillsbrad_orkus_heroes::IsSummonedBy then sets level 80 and 600000 health, but Unit::SetLevel does not rebuild the
-- damage (only SelectLevel does). Give the template the level the script means him to have, so that his stats are built for level
-- 80 from the start (the script's SetLevel(80) then changes nothing). He is only ever summoned by that script (no spawns, no
-- SmartAI summons); MoP's template is level 1 too, with the same script-side level.
UPDATE `creature_template` SET `minlevel` = 80, `maxlevel` = 80 WHERE `entry` = 48503;
