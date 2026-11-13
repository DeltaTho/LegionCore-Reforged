-- Tirisfal Glades: the Deathguards see stealthed and invisible units, as the gate guards of Deathknell already do
-- Both TDBs (4.4.2 and 12.1.0) and MoP give every Forsaken Deathguard Invisibility and Stealth Detection (18950: stealth and
-- invisibility detection 100000 in 7.3.5); Legion had it only on 1736, 1739 and 1741. Not needed for any quest: the stealthed
-- Worgen Infiltrators of Annihilate the Worgen (24993) are faction 7, neutral to the guards (FactionTemplate 71), so a guard who
-- sees one still leaves it alone until it fights a player (Creature::_IsTargetAcceptable), and then the player keeps the credit
-- (Unit::Kill: loot recipient with player damage). What changes: stealthed enemy players and stealthed hostile mobs are seen by
-- the Deathguards of Deathknell, Brill, the Bulwark road and the Undercity entrance.
-- Sourced (both TDBs): the aura on the templates 1737, 1738, 1743, 2210, 5725, 7980 and 39196, whose Legion auras are NULL.
-- Ours: the same aura on the four spawns whose own creature_addon row (patrol paths) replaces the template's in Legion
-- (Creature::GetCreatureAddon), so they would be the only ones of their kind without it: Deathguard Lundmark 5725 guid 134609
-- and Deathguard Elites 7980 guids 134975, 135326, 135366. Their path, mount and bytes stay as they are.
UPDATE `creature_template_addon` SET `auras` = '18950' WHERE `entry` IN (1737, 1738, 1743, 2210, 5725, 7980, 39196) AND (`auras` IS NULL OR `auras` = '');
UPDATE `creature_addon` SET `auras` = '18950' WHERE `guid` IN (134609, 134975, 135326, 135366) AND (`auras` IS NULL OR `auras` = '');
