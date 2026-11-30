-- Hillsbrad Foothills (zone 267, areas 267/271, the fields north of the Ruins of Southshore): the Dark Rangers 48269 and
-- their Battle Creepers 48268 roam in pairs and always stay together.
--
-- OUR OWN DESIGN, NOT RETAIL: the retail sniffs (TDB 12.1.0 / 4.4.2) and MoP have all of them standing still. The user
-- decided they should roam in pairs. Before this file all 46 spawns were MovementType 0, spawndist 0, with no addon, path
-- or formation.
--
-- Pairing: each creeper goes to its nearest ranger (24 creepers, 22 rangers). Every ranger gets at least one creeper, and
-- two rangers lead two: 130308 (130307, 130310) and 130456 (130455, 130544). Rangers 130295 and 130346 stand 0.6 yd apart
-- and lead one creeper each, as two separate pairs.
--
-- Mechanism: one creature_formations group per ranger. The ranger leads with random movement (MovementType 1) over a
-- 5 yd radius. Each time RandomMovementGenerator starts a leg for a formation leader it calls CreatureGroup::LeaderMoveTo
-- (RandomMovementGenerator.cpp:300-301). That sends every member to the leader's destination plus its dist/angle offset,
-- measured from the backward direction of the leg, so angle 0 means straight behind (CreatureGroups.cpp:298-358). A member
-- within dist+5 yd copies the leader's walk flag, and one further away runs to catch up. A lone creeper trails 2.5 yd
-- behind its ranger, and a pair of creepers trails 3 yd behind at 40/320 degrees. groupAI 2: when either one is attacked,
-- the other joins the fight (CreatureGroup::MemberAttackStart). The creepers keep MovementType 0, so they move only with
-- their ranger. Each ranger also needs its own leader row, because Creature::SearchFormation adds only listed GUIDs.
--
-- Terrain: within 8 yd of every ranger there is no liquid in the map tiles and no gameobject. Ground slopes are gentle,
-- up to about 0.7 yd per yd at 130112/130312/130541, and the wander path check already turns down steep legs. 5 yd keeps
-- each pair on its own patch of field.
--
-- Camouflage 89702 (ranger template aura) is not stealth. Its only effect is SPELL_AURA_ANIM_REPLACEMENT_SET 312 with
-- AnimReplacementSet 65: Stand->120, Walk->119, Run->223, the crouched stealth animations. Its AuraInterruptFlags are
-- 0x1003 (hit by spell, damage, melee attack), with no move or turn flag. So walking does not remove it, and the rangers
-- stalk through the fields in their crouched walk.
--
-- Six creepers stood more than 6 yd from their ranger: 130309 47.5 yd, 130544 35.3 yd, 130310 24.6 yd, 130506 9.9 yd,
-- 130348 9.2 yd, 130452 7.8 yd. They now spawn in their trailing slot, so a respawned creeper does not stand alone until the
-- ranger's next leg. Z comes from the map tiles' ground height plus 0.1, and the tile reader agrees with every existing
-- spawn of both entries to within 0.25 yd. The slot behind 130303 lies on Bloodfang Forsaken Hunter 130304, so 130309
-- stands on the ranger's other side instead.

DELETE FROM `creature_formations` WHERE `leaderGUID` IN (130112,130295,130299,130300,130303,130308,130312,130337,130346,130347,130388,130390,130393,130394,130449,130451,130454,130456,130489,130497,130503,130541) OR `memberGUID` IN (130112,130295,130299,130300,130303,130308,130312,130337,130346,130347,130388,130390,130393,130394,130449,130451,130454,130456,130489,130497,130503,130541,130106,130297,130298,130301,130307,130309,130310,130311,130338,130348,130387,130391,130392,130395,130396,130448,130452,130453,130455,130490,130498,130506,130540,130544);
INSERT INTO `creature_formations` (`leaderGUID`,`memberGUID`,`dist`,`angle`,`groupAI`) VALUES
(130112,130112,0,0,2),
(130112,130106,2.5,0,2),
(130295,130295,0,0,2),
(130295,130297,2.5,0,2),
(130299,130299,0,0,2),
(130299,130301,2.5,0,2),
(130300,130300,0,0,2),
(130300,130298,2.5,0,2),
(130303,130303,0,0,2),
(130303,130309,2.5,0,2),
(130308,130308,0,0,2),
(130308,130307,3.0,40,2),
(130308,130310,3.0,320,2),
(130312,130312,0,0,2),
(130312,130311,2.5,0,2),
(130337,130337,0,0,2),
(130337,130338,2.5,0,2),
(130346,130346,0,0,2),
(130346,130396,2.5,0,2),
(130347,130347,0,0,2),
(130347,130348,2.5,0,2),
(130388,130388,0,0,2),
(130388,130387,2.5,0,2),
(130390,130390,0,0,2),
(130390,130391,2.5,0,2),
(130393,130393,0,0,2),
(130393,130392,2.5,0,2),
(130394,130394,0,0,2),
(130394,130395,2.5,0,2),
(130449,130449,0,0,2),
(130449,130448,2.5,0,2),
(130451,130451,0,0,2),
(130451,130452,2.5,0,2),
(130454,130454,0,0,2),
(130454,130453,2.5,0,2),
(130456,130456,0,0,2),
(130456,130455,3.0,40,2),
(130456,130544,3.0,320,2),
(130489,130489,0,0,2),
(130489,130490,2.5,0,2),
(130497,130497,0,0,2),
(130497,130498,2.5,0,2),
(130503,130503,0,0,2),
(130503,130506,2.5,0,2),
(130541,130541,0,0,2),
(130541,130540,2.5,0,2);

-- The rangers lead: random movement, 5 yd around their spawn spot.
UPDATE `creature` SET `MovementType`=1, `spawndist`=5 WHERE `id`=48269 AND `guid` IN (130112,130295,130299,130300,130303,130308,130312,130337,130346,130347,130388,130390,130393,130394,130449,130451,130454,130456,130489,130497,130503,130541);

-- Creepers that stood away from their ranger spawn in their trailing slot.
UPDATE `creature` SET `position_x`=-571.646, `position_y`=-647.587, `position_z`=40.147, `orientation`=3.9889 WHERE `guid`=130309 AND `id`=48268; -- was (-589.493, -602.096, 41.973), 47.5 yd from 130303
UPDATE `creature` SET `position_x`=-646.386, `position_y`=-649.608, `position_z`=32.202, `orientation`=1.9072 WHERE `guid`=130310 AND `id`=48268; -- was (-626.441, -631, 34.1198), 24.6 yd from 130308
UPDATE `creature` SET `position_x`=-590.554, `position_y`=-658.272, `position_z`=39.212, `orientation`=6.1460 WHERE `guid`=130348 AND `id`=48268; -- was (-581.564, -652.182, 39.5994), 9.2 yd from 130347
UPDATE `creature` SET `position_x`=-525.133, `position_y`=-501.251, `position_z`=39.832, `orientation`=0.3184 WHERE `guid`=130452 AND `id`=48268; -- was (-530.497, -501.161, 39.3422), 7.8 yd from 130451
UPDATE `creature` SET `position_x`=-849.041, `position_y`=-310.130, `position_z`=33.467, `orientation`=1.2401 WHERE `guid`=130544 AND `id`=48268; -- was (-865.039, -338.56, 32.836), 35.3 yd from 130456
UPDATE `creature` SET `position_x`=-503.320, `position_y`=-482.565, `position_z`=39.906, `orientation`=5.8436 WHERE `guid`=130506 AND `id`=48268; -- was (-509.208, -489.261, 39.2597), 9.9 yd from 130503
