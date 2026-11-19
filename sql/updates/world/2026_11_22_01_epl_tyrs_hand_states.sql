-- Eastern Plaguelands, Tyr's Hand in four states (it never changed in Legion: all 143 creatures and 19 objects of area 2266
-- were unphased, so the commanders stood at the gate for the whole chain while the 7.3.5 quest POIs point at their forward
-- spots, the five named Scarlets stood there for everyone, and nothing changed after Like Rats).
--
--  definition  phase  a player in zone 139 has it when                     holds
--  139/80      209    Soft Landing 27460 not rewarded (and Like Rats not)  Korfax, Angela, Eligor at the gate; six Scarlets on the forward spots
--  139/81      282    Like Rats 27620 not rewarded                         the other 115 Scarlets
--  139/82      287    Soft Landing rewarded, Like Rats not rewarded        the three commanders forward, the five named Scarlets, both
--                                                                          Argent Portals (and, file _03, the portals' credit bunnies)
--  139/83      288    Like Rats rewarded                                   the three commanders forward, eight living Argent Centurions
--  unphased           always                                               the Crusader's Flare, its bunny, the fallen scout, the four
--                                                                          Battered Chests, the footlocker, Suffering Victims, benches, anvils
--
-- Legion's model (Maps\PhaseMgr.cpp, Entities\Object\Object.cpp InSamePhaseId): definitions are keyed by the player's zone, and
-- each of ours also needs the player in Tyr's Hand (area 2266) or the Scarlet Basilica (2267): CONDITION_AREAID in two ElseGroups.
-- Without it every player anywhere in zone 139 would hold these ids, and a creature summoned by a creature or object a player
-- summoned (Map::SummonCreature, WorldObject::SummonGameObject copy the ids) would follow creature rules with them: unable to
-- see unphased creatures, unseen by players in another Tyr's Hand state (the Darrowshire battle, the finale, group summons).
-- Outside 2266/2267 a player holds none of 209/282/287/288, so summons elsewhere are unphased as before. The cost: the town
-- pops in at the area border (Player::UpdateArea -> PHASE_UPDATE_FLAG_AREA_UPDATE -> Recalculate, ~100 ms after entering).
-- A definition whose source-23 conditions pass gives the player its phase ids
-- (server side through PhaseMgr::Recalculate -> SetPhaseId, client side through the phase shift). A creature or object with
-- PhaseId is seen only by a player holding one of its ids; unphased ones stay visible to everyone; player-owned units (pets)
-- follow player rules. Phase mask stays 0 (the player's server mask stays 1), flags 16 as the zone's other definitions
-- (2-22, 100: the Paladin class hall at Light's Hope, untouched; they keep working because phase ids add up and no
-- definition here has NO_MORE_PHASES or OVERWRITE). Every condition is "rewarded", so taking or abandoning a quest moves
-- nobody; the quest reward refreshes the phases (PhaseMgr NotifyConditionChanged, and Soft Landing's RewardSpell 82238
-- Update Phase Shift recalculates 100 ms later, SpellEffects.cpp EffectUpdatePlayerPhase).
-- Phase ids 209, 282, 287, 288 are MoP's (c4477735); all four exist in the 7.3.5 Phase DB2 (287 "Battle for Tyr's Hand 1",
-- 288 "... 2") and nothing in world_legion uses them (no definition, spawn, spell_phase row).
--
-- Sourced: the commanders stand at the gate (UWOW's and both TDBs' only spawns of each) and move in after the flare, each to
-- its quests' turn-in point (Legion's own 7.3.5 quest_poi_points: 27461 1740,-5380; 27462 1657,-5325; 27617/27618
-- 1679,-5355 = MoP's spots); Legion's sniff has a Scarlet Warder standing on each of those three spots (1 yd), i.e. the
-- garrison holds them before the attack; the named Scarlets are seen only on the chain (Wowhead comments on Mataus
-- 2011-03-10, 2012-10-21); after the chain the Scarlets are gone and friendly NPCs stand there (comments on 9451 2011-06-23,
-- 2013-10-20); the centurions' spots are the Wowhead pins of 46138 (as MoP).
-- Ours (as MoP, user-tested there 2026-11-13..15): which spawns each state holds; that the commanders stay after Like Rats and
-- that eight centurions are all that stands there; which Scarlets give way at the flare (every garrison spawn within 22 yd of
-- a forward spot: Legion's aggro radius for a level-scaled Scarlet is 15 yd + up to 2 levels, Creature::GetAttackDistance;
-- none of them moves); z from Legion's Warders on the spots; facings.
-- Legion rows changed: creature PhaseId of 121 Scarlets (127xxx), the gate trio 127761-127763, the named Scarlets
-- 240076-240079, 240092; gameobject PhaseId of the portals 103665, 103666; creature_template_addon 46138 auras '29266' -> ''
-- (moved to the scout's own new creature_addon row). Nothing is deleted or moved.
-- Ported-From: MoP 5.4.8 c4477735 "DB/Phasing: Give Tyr's Hand its four states"
-- Ported-From: MoP 5.4.8 a48d4a8c "DB/GameObject: Argent Centurions come through the Argent Portals" (the scout's aura only)

DELETE FROM `phase_definitions` WHERE `zoneId` = 139 AND `entry` BETWEEN 80 AND 83;
INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `PreloadMapID`, `VisibleMapID`, `UiWorldMapAreaID`, `flags`, `comment`) VALUES
(139, 80, 0, '209', 0, 0, 0, 16, 'Eastern Plaguelands - Tyr''s Hand before the flare: the Brotherhood at the gate, until Soft Landing'),
(139, 81, 0, '282', 0, 0, 0, 16, 'Eastern Plaguelands - Tyr''s Hand: the Scarlet garrison, until Like Rats'),
(139, 82, 0, '287', 0, 0, 0, 16, 'Eastern Plaguelands - Battle for Tyr''s Hand 1: commanders forward, named Scarlets, portals; Soft Landing to Like Rats'),
(139, 83, 0, '288', 0, 0, 0, 16, 'Eastern Plaguelands - Battle for Tyr''s Hand 2: Argent control, from Like Rats');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 139 AND `SourceEntry` BETWEEN 80 AND 83;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 139, 80, 0, 0, 8, 0, 27460, 0, 0, 1, 0, '', 'Tyr''s Hand before the flare - Soft Landing not rewarded'),
(23, 139, 80, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand before the flare - Like Rats not rewarded'),
(23, 139, 80, 0, 0, 23, 0, 2266, 0, 0, 0, 0, '', 'Tyr''s Hand before the flare - in Tyr''s Hand'),
(23, 139, 80, 0, 1, 8, 0, 27460, 0, 0, 1, 0, '', 'Tyr''s Hand before the flare - Soft Landing not rewarded'),
(23, 139, 80, 0, 1, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand before the flare - Like Rats not rewarded'),
(23, 139, 80, 0, 1, 23, 0, 2267, 0, 0, 0, 0, '', 'Tyr''s Hand before the flare - in the Scarlet Basilica'),
(23, 139, 81, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand Scarlet garrison - Like Rats not rewarded'),
(23, 139, 81, 0, 0, 23, 0, 2266, 0, 0, 0, 0, '', 'Tyr''s Hand Scarlet garrison - in Tyr''s Hand'),
(23, 139, 81, 0, 1, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand Scarlet garrison - Like Rats not rewarded'),
(23, 139, 81, 0, 1, 23, 0, 2267, 0, 0, 0, 0, '', 'Tyr''s Hand Scarlet garrison - in the Scarlet Basilica'),
(23, 139, 82, 0, 0, 8, 0, 27460, 0, 0, 0, 0, '', 'Battle for Tyr''s Hand 1 - Soft Landing rewarded'),
(23, 139, 82, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Battle for Tyr''s Hand 1 - Like Rats not rewarded'),
(23, 139, 82, 0, 0, 23, 0, 2266, 0, 0, 0, 0, '', 'Battle for Tyr''s Hand 1 - in Tyr''s Hand'),
(23, 139, 82, 0, 1, 8, 0, 27460, 0, 0, 0, 0, '', 'Battle for Tyr''s Hand 1 - Soft Landing rewarded'),
(23, 139, 82, 0, 1, 8, 0, 27620, 0, 0, 1, 0, '', 'Battle for Tyr''s Hand 1 - Like Rats not rewarded'),
(23, 139, 82, 0, 1, 23, 0, 2267, 0, 0, 0, 0, '', 'Battle for Tyr''s Hand 1 - in the Scarlet Basilica'),
(23, 139, 83, 0, 0, 8, 0, 27620, 0, 0, 0, 0, '', 'Battle for Tyr''s Hand 2 - Like Rats rewarded'),
(23, 139, 83, 0, 0, 23, 0, 2266, 0, 0, 0, 0, '', 'Battle for Tyr''s Hand 2 - in Tyr''s Hand'),
(23, 139, 83, 0, 1, 8, 0, 27620, 0, 0, 0, 0, '', 'Battle for Tyr''s Hand 2 - Like Rats rewarded'),
(23, 139, 83, 0, 1, 23, 0, 2267, 0, 0, 0, 0, '', 'Battle for Tyr''s Hand 2 - in the Scarlet Basilica');

-- The garrison: every spawn of the six Scarlet entries in Tyr's Hand (121 rows, all in area 2266).
UPDATE `creature` SET `PhaseId` = '282' WHERE `map` = 0 AND `zoneId` = 139 AND `areaId` = 2266 AND `id` IN (9447, 9448, 9449, 9450, 9451, 9452);
-- Before the flare only: the gate trio and the six Scarlets on and around the forward spots (Warders 127842 / 127837 at
-- Eligor's, 127792 / 127790 and Enchanter 127769 at Korfax's, 127788 at Angela's).
UPDATE `creature` SET `PhaseId` = '209' WHERE `guid` IN (127761, 127762, 127763) AND `id` IN (16112, 16115, 16116);
UPDATE `creature` SET `PhaseId` = '209' WHERE `guid` IN (127842, 127837, 127792, 127790, 127769, 127788) AND `id` IN (9447, 9452);
-- During the battle only: the named Scarlets and the two Argent Portals of Victory From Within.
UPDATE `creature` SET `PhaseId` = '287' WHERE `guid` IN (240076, 240077, 240078, 240079, 240092) AND `id` IN (46092, 46093, 46094, 46095, 46096);
UPDATE `gameobject` SET `PhaseId` = '287' WHERE `guid` IN (103665, 103666) AND `id` IN (205876, 205877);

-- The commanders forward, once for the battle and once for afterwards (copies of the gate rows: position, facing and phase
-- replaced), and eight living centurions on the street (copies of the fallen scout's row 127854: standing, no movement, the
-- template's four models at random).
DELETE FROM `creature` WHERE `guid` BETWEEN 146965200 AND 146965213;
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `currentwaypoint`, `curhealth`, `curmana`, `MovementType`, `npcflag`, `npcflag2`, `unit_flags`, `dynamicflags`, `AiID`, `MovementID`, `MeleeID`, `isActive`, `skipClone`, `personal_size`, `isTeemingSpawn`, `unit_flags3`)
SELECT n.`guid`, c.`id`, c.`map`, c.`zoneId`, c.`areaId`, c.`spawnMask`, c.`phaseMask`, n.`phase`, 0, c.`equipment_id`, n.`x`, n.`y`, n.`z`, n.`o`, c.`spawntimesecs`, 0, 0, c.`curhealth`, c.`curmana`, 0, c.`npcflag`, c.`npcflag2`, c.`unit_flags`, c.`dynamicflags`, c.`AiID`, c.`MovementID`, c.`MeleeID`, c.`isActive`, c.`skipClone`, c.`personal_size`, c.`isTeemingSpawn`, c.`unit_flags3`
FROM `creature` c JOIN (
  SELECT 146965200 `guid`, 127761 `src`, '287' `phase`, 1740.0 `x`, -5380.0 `y`, 81.0 `z`, 2.6 `o` UNION ALL -- Eligor outside the abbey (battle)
  SELECT 146965201, 127763, '287', 1657.0, -5325.0, 74.5, 5.5 UNION ALL                                    -- Korfax before the barracks (battle)
  SELECT 146965202, 127762, '287', 1678.0, -5355.0, 73.7, 1.0 UNION ALL                                    -- Angela in the courtyard (battle)
  SELECT 146965203, 127761, '288', 1740.0, -5380.0, 81.0, 2.6 UNION ALL                                    -- Eligor (afterwards)
  SELECT 146965204, 127763, '288', 1657.0, -5325.0, 74.5, 5.5 UNION ALL                                    -- Korfax (afterwards)
  SELECT 146965205, 127762, '288', 1678.0, -5355.0, 73.7, 1.0 UNION ALL                                    -- Angela (afterwards)
  SELECT 146965206, 127854, '288', 1662.6, -5545.6, 101.4, 4.7 UNION ALL                                   -- centurions before the cathedral
  SELECT 146965207, 127854, '288', 1658.3, -5508.3, 100.9, 3.5 UNION ALL
  SELECT 146965208, 127854, '288', 1710.0, -5286.8, 73.9, 3.1 UNION ALL                                    -- centurions, gate to cathedral
  SELECT 146965209, 127854, '288', 1672.4, -5302.9, 74.7, 0.5 UNION ALL
  SELECT 146965210, 127854, '288', 1683.2, -5319.0, 73.6, 0.5 UNION ALL
  SELECT 146965211, 127854, '288', 1710.0, -5359.3, 73.8, 3.1 UNION ALL
  SELECT 146965212, 127854, '288', 1645.5, -5367.4, 73.8, 0.5 UNION ALL
  SELECT 146965213, 127854, '288', 1634.8, -5472.2, 99.7, 0.5
) n ON n.`src` = c.`guid`;

-- The centurions stand: the template addon of 46138 carried 29266 Permanent Feign Death for the fallen scout at the flare
-- (127854, its only Legion spawn, = both TDBs). The aura moves to his own spawn row (bytes as the template addon: sheathed);
-- the copies above and the portal summons of file _03 then load the template addon without it.
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 46138;
DELETE FROM `creature_addon` WHERE `guid` = 127854;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(127854, 0, 0, 0, 1, 0, '29266');
