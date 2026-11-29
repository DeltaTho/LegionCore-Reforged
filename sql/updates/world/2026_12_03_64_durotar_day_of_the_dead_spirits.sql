-- Durotar, Razor Hill, Day of the Dead (game_event 51): the Cheerful Orc Spirit 34477, Cheerful Troll Spirit 34482 and the Ghostly
-- Orc Celebrants 35251 are ghosts seen only with the Orange Marigold, and the Celebrants dance. Legion's template addons had no
-- auras (visible to everyone, no ghost look) and no emote.
-- Sourced: both TDBs (4.4.2, 12.1.0) creature_template_addon auras '4986 33900' on all three (4986 Unseen: invisibility type 0
-- value 200; 33900 Shroud of Death: the ghost look) and emote 10 (STATE_DANCE) on 35251. 7.3.5 DB2: Flowers of the Dead 65393, the
-- spell of the Orange Marigold 46718 and the Bouquet 46861 (ItemEffect), is detect invisibility type 0 value 1000, so a player
-- holding the flower's buff sees them (WorldObject::CanDetectInvisibilityOf); players have no type-0 detection otherwise. The
-- marigold is sold in Razor Hill on the same event (npc_vendor 34382, spawns 259660/259712 on event 51); the quests' objective
-- Bread of the Dead 46691 is cooked (the same vendor sells 46710, inferred to be its recipe). (MoP had 55848 22650 instead; the TDBs are followed.)
UPDATE `creature_template_addon` SET `auras` = '4986 33900' WHERE `entry` IN (34477, 34482, 35251);
UPDATE `creature_template_addon` SET `emote` = 10 WHERE `entry` = 35251;
