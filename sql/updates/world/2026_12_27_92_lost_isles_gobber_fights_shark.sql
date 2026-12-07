-- Lost Isles, the mine cart crash site (map 648, area 4951, phaseMask 32768): Gobber (38746, guid 242694) and the Steamwheedle Shark
-- beside him (39354, guid 242690, 3.6 yd away, the two facing each other) fight without end. Neither loses health; a player
-- kills this shark as any other (full health, his tap, his credit) and two minutes later its respawn takes up the fight again.
--
-- Legion before: both stood idle. Three causes:
--   * factions 2231 (Gobber) and 16 (shark) are neutral to each other both ways (7.3.5 FactionTemplate: 2231 = Bilgewater,
--     Horde group, enemies: Alliance group + faction 1157 Pygmy; 16 = Monster, enemies: players) and Legion lets two creatures
--     fight only when one is hostile to the other (Unit::_IsValidAttackTarget, "CvC case") or one carries
--     UNIT_FLAG_PVP_ATTACKABLE;
--   * nothing starts a fight between two creatures that stand still (sight checks run on movement only);
--   * Gobber's template unit_flags 559104 = IN_COMBAT 0x80000 | 0x8000 | PET_IN_COMBAT 0x800 (the sniffed state, baked in): a
--     creature that already "is in combat" is not made to fight back (Unit::CombatStart).
--
-- Sourced: the pair itself. TDB 4.4.2 / 12.1 and Legion's own spawns (another sniff) both place Gobber and one shark 3.6 yd
-- apart, each facing the other, at two spots 25 yd apart (TDB 394540 + 394547 at 2349 1904, Legion / TDB 394876 at 2363 1922);
-- Gobber's sniffed unit_flags carry PET_IN_COMBAT 0x800 in both data sets (and IN_COMBAT in Legion's); TDB has a yell
-- "Doc! Help!" for him (BroadcastText 38772, place unknown, not added here).
-- NOT sourced: that the fight never ends and how retail kept it going. Wowhead (NPC 38746, no comments) and
-- warcraft.wiki.gg (Gobber: the bank of the Lost Isles) say nothing about it; no sniffed aura, script or formation.
-- Ours, from the user's memory of retail (decision 2026-12-06): everything below.
--
-- How (this pair only; the templates of 38746, six spawns, and 39354, 24 spawns, are untouched):
--   * Gobber's spawn: unit_flags 32776 = 0x8000 (the template's) | PVP_ATTACKABLE 0x8, without the baked combat bits. The flag
--     makes him and a creature neutral to him valid targets for each other; factions stay, so he is as friendly to the player
--     as before, still the banker (npcflag untouched), and no other camp goblin can be drawn in (they and the shark stay CvC).
--   * Gobber's spawn addon: 224031 "100% Damage Reduction" (permanent, not shown in the aura bar) and 207650 "Battle Fatigue"
--     (permanent, hidden, -99% damage done): he takes 0 and deals 0 (0.01 x a level 8 swing rounds down to 0), so he never
--     dies, never wears the shark down, never taps it and never lands a killing blow. The core re-applies addon auras after
--     every evade and respawn. bytes2 1 as on his template addon, which a guid row replaces.
--   * The shark's guid script (a guid script replaces the entry's: rows 0-3 are 39354's own four rows, unchanged):
--       4  on reset (spawn, respawn, after every evade): faction 47 (Venture Company: monster group, enemies players, as 16, but
--          not the other sharks' faction; no creature on map 648 uses it). The other sharks are then no friends of this one, so
--          none of them joins in on Gobber when a player drags it past him.
--     5-6  out of combat, 1 s after reset and every 3 s: root Gobber (he stays on his spot when a player pulls the shark away,
--          and swings from there: 3.6 yd is inside melee reach) and attack him. Gobber answers the first blow (generic AI).
--   The shark keeps Gobber as its only target at 0 threat, so the first hit of a player takes it over; while it fights Gobber
--   it does not aggro players on sight (it did before, 10 yd from the quest givers).
--
-- Overwrites creature 242694 unit_flags 0 -> 32776. Inserts creature_addon 242694 and smart_scripts -242690 0-6 (none
-- existed).

UPDATE `creature` SET `unit_flags` = 32776 WHERE `guid` = 242694 AND `id` = 38746;

DELETE FROM `creature_addon` WHERE `guid` = 242694;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(242694,0,0,0,1,0,'224031 207650');

DELETE FROM `smart_scripts` WHERE `entryorguid` = -242690 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-242690,0,0,0,4,0,100,1,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Steamwheedle Shark - On Aggro - Stop Combat Movement (entry row 0)'),
(-242690,0,1,0,9,0,100,0,30,50,0,0,0,21,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Steamwheedle Shark - Victim at 30-50 yd - Allow Combat Movement (entry row 1)'),
(-242690,0,2,0,9,0,100,0,0,40,3700,4500,0,11,32735,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Steamwheedle Shark - Victim at 0-40 yd - Cast Saw Blade (entry row 2)'),
(-242690,0,3,0,0,0,100,0,1000,1000,9000,11000,0,11,75962,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Steamwheedle Shark - In Combat - Cast Shred Armor (entry row 3)'),
(-242690,0,4,0,25,0,100,0,0,0,0,0,0,2,47,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Steamwheedle Shark (crash site) - On Reset - Set Faction 47 (no friend of the other sharks)'),
(-242690,0,5,6,1,0,100,0,1000,1000,3000,3000,0,103,1,0,0,0,0,0,10,242694,38746,0,0,0,0,0,0,'Steamwheedle Shark (crash site) - Out of Combat - Root Gobber'),
(-242690,0,6,0,61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,10,242694,38746,0,0,0,0,0,0,'Steamwheedle Shark (crash site) - Out of Combat - Attack Gobber');
