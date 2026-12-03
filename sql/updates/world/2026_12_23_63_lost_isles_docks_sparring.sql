-- The Lost Isles (Gallywix Docks): Orc Battlesworn and Brute Bodyguards keep brawling without dying; Aggra stands by.
-- MoP's creature_sparring_template 85 %, adapted).
-- Legion has no creature_sparring_template; the zone-wide stand-in is wpl_sparring.h's npc_wpl_andorhal_sparring (a SmartAI
-- whose DamageTaken keeps a creature above 85 % against creatures nobody plays; players' blows are untouched, so a player
-- can still kill either). The bodyguards' own SmartAI rows (Uppercut, Acidic Sweat, the "orc within 5 yd" opener) keep
-- running; the orcs have no rows and melee as before (no creature_template_spell either).
-- Sourced: comment 2011-05-23 "only the people fighting around the outside are there"; TDB 12.1 puts orcs and bodyguards
-- on the same spots and the factions are hostile (2238/1619 -> 16). Ours (MoP's ruling R6): the 85 % floor.
-- Legion before: fights started at grid load end in a death, the corpse lies until the 120 s respawn, the respawned one
-- looks once 5 s later and the next fight ends the same way.
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_wpl_andorhal_sparring' WHERE `entry` IN (39589, 39591) AND `ScriptName` = '';

-- Aggra 39065 (LS hand-off H-21, lint L5 39065 x 39589): faction 1074 as TDB 4.4.2, TDB 12.1 and MoP. Legion's 2238 makes
-- her start on the Brute Bodyguard 2.9 yd from her dock copy (243068, mask 32768) at grid load; with the bodyguards capped
-- at 85 % above she could only lose. 1074 has no enemies (Horde group, friendly to players), so she stands as sniffed.
-- Her three spawns (16384 hub, 32768 and 65536 docks) all take the template value; no spawn row carries a faction.
UPDATE `creature_template` SET `faction` = 1074 WHERE `entry` = 39065 AND `faction` = 2238;
