-- Northern Barrens, Into the Raptor's Den (905): each of the three raptor nests glows in its own colour, the nest bunny is
-- never drawn as a visible model, and the red and blue nests credit their own colour.
--
-- Sourced: the nest spots (Wowhead 905 comment 2010-07-07 [+214] and replies: Yellow 47,76 up the hill, Blue 48,74,
-- Red 49,75; the MoP dossier's map conversion: yellow (-1106.8,-2557.2) = 48.0,76.2, blue (-1056.5,-2588.5) = 48.6,74.8,
-- red (-1068.4,-2652.1) = 49.7,75.1); spells 66544 Yellow Aura, 66601 Blue Aura, 66602 Red Aura (7.3.5 Spell); the
-- bunny's invisible display 20024 (Raptor Nest Bunny 34967 displays 328 / 20024: Legion has no model probabilities, so the
-- visible 328 can be drawn); both TDBs keep the three bunnies on their template with no colour aura on the template.
-- Ours: one colour aura per bunny on the matching nest (MoP's placement, which matches the coordinates above).

-- Template addon of 34967 carried Red Aura for all three bunnies; the colour is per spawn now (its other fields stay 0).
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 34967;

-- Each bunny draws the invisible display and carries its nest's colour.
UPDATE `creature` SET `modelid` = 20024 WHERE `guid` IN (87721, 87710, 87639) AND `id` = 34967;
DELETE FROM `creature_addon` WHERE `guid` IN (87721, 87710, 87639);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(87721, 0, 0, 0, 1, 0, '66544'),   -- yellow nest (-1106.8,-2557.2), up the hill
(87710, 0, 0, 0, 1, 0, '66601'),   -- blue nest (-1056.5,-2588.5)
(87639, 0, 0, 0, 1, 0, '66602');   -- red nest (-1068.4,-2652.1)

-- The two credit actors stood at each other's nest: Blue Raptor Quest Credit 34963 at the red nest, Red 34964 at the blue
-- one, so the feather at the red nest gave "Visit Blue Raptor Nest". Swap their entries in place (positions unchanged).
UPDATE `creature` SET `id` = 34964 WHERE `guid` = 250656;   -- (-1068.61,-2652.07): the red nest
UPDATE `creature` SET `id` = 34963 WHERE `guid` = 250657;   -- (-1056.68,-2588.32): the blue nest
