-- Gilneas, Duskhaven phases (scope B stages 0x1000/0x2000/0x4000; rules in R\phasing.md).
-- 1) Duskhaven after Last Chance at Humanity keeps its first state (phase 0x1000, id 181) across a relog, so Lord
-- Godfrey (Among Humans Again 14313) and the Slain Watchman (Invasion 14321) stay visible until the quake.
-- Before this, 68481 came only from King Genn 36332's SmartAI cast on the 14375 reward; the spell has a spell_area row
-- (-654, autocast 0), so its aura is never saved (SpellAuras.cpp:1641): after a relog both quest givers (mask 0x1000 only)
-- were gone for good.
-- Window from MoP's spell_area (68481 4714, 14375 rewarded -> 14386 not rewarded); end status in the TC allowed-set
-- convention (NONE|COMPLETE|INCOMPLETE = 11). Genn's SmartAI cast is kept (it refreshes the phase at once).
DELETE FROM `spell_area` WHERE `spell` = 68481 AND `area` = 4714;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(68481, 4714, 14375, 14386, 0, 0, 0, 0, 2, 1, 64, 11);

-- Duskhaven's invasion state (0x2000, 68482) ends at the quake, as on MoP and in the sniff (Godfrey's 14386 reward script
-- unauras it in TDB): phasing.md section 7. Before this the 4714 row had no end and the 4786 row (status 75 = every
-- status) was on for good, so post-quake Duskhaven showed the invasion layer over the evacuated one (two Gwens, Liams,
-- Godfreys). End status 43 = NONE|COMPLETE|INCOMPLETE|FAILED (TC allowed set). The non-autocast 14347 row is left alone.
UPDATE `spell_area` SET `quest_end` = 14386, `quest_end_status` = 43 WHERE `spell` = 68482 AND `area` = 4714 AND `quest_start` = 14321;
UPDATE `spell_area` SET `quest_start_status` = 74, `quest_end` = 14386, `quest_end_status` = 43 WHERE `spell` = 68482 AND `area` = 4786 AND `quest_start` = 14336;

-- Duskhaven - Stormglen gameobjects whose phaseMask holds a phase id (UWOW import; phasing.md section 2/7): mapped
-- through the TDB 4.4.2 phase of the same object (entry, < 3 yd), else through the Gilneas auras (179->0x400, 181->0x1000,
-- 182->0x2000, 183->0x4000). TDB phase 186 (0x20000: not granted in Legion, does not fit the uint16 GO mask) -> 0x4000, the
-- mask of every Legion Stormglen spawn (ours; phasing.md says leave 194 without a TDB phase: those 10 are left, as are
-- 196404/206693 (TDB phase group 379 = city phases) and the carriage-area gate 196864 (TDB 184)). Guarded by the old mask.
-- no TDB match; id 179 mapped: 7 rows, was 179
UPDATE `gameobject` SET `phaseMask` = 1024 WHERE `phaseMask` = 179 AND `guid` IN (46950, 46951, 46952, 46953, 46954, 46955, 46956);
-- TDB phase 181: 4 rows, was 181 (47156 = the Invasion Camera of 14320; draft 86 adds its target condition)
UPDATE `gameobject` SET `phaseMask` = 4096 WHERE `phaseMask` = 181 AND `guid` IN (46959, 46961, 47154, 47156);
-- TDB phase 181, two Gilneas City doors left by scope A's review (195580 guid 46957 at Greymane Court 4758, was 190 =
-- bits 0x2-0x80; 195581 guid 47153 in 4756, was 191, incl. 0x1 = shown in every stage): both TDBs put them in phase 181
-- only, a Duskhaven stage the player never has in the city, so the sniff shows neither door at any city stage. 0x1000
-- does the same here (granted only in 4714).
UPDATE `gameobject` SET `phaseMask` = 4096 WHERE `guid` = 46957 AND `id` = 195580 AND `phaseMask` = 190;
UPDATE `gameobject` SET `phaseMask` = 4096 WHERE `guid` = 47153 AND `id` = 195581 AND `phaseMask` = 191;
-- TDB phase 181: 5 rows, was 182
-- (47155, a second Crate of Mandrake Essence on the TDB spot, stays hidden: Legion's visible crate 46921 is 13 yd away.)
UPDATE `gameobject` SET `phaseMask` = 4096 WHERE `phaseMask` = 182 AND `guid` IN (46945, 46946, 46947, 46960, 47150);
-- TDB phase 182: 4 rows, was 182
UPDATE `gameobject` SET `phaseMask` = 8192 WHERE `phaseMask` = 182 AND `guid` IN (46965, 46975, 47158, 47160);
-- no TDB match; id 182 mapped: 23 rows, was 182
UPDATE `gameobject` SET `phaseMask` = 8192 WHERE `phaseMask` = 182 AND `guid` IN (46942, 46943, 46944, 46948, 46976, 46978, 46995, 46996, 46998, 47000, 47002, 47004, 47005, 47009, 47013, 47015, 47016, 47018, 47019, 47151, 47159, 47161, 47171);
-- TDB phase 183: 38 rows, was 182
UPDATE `gameobject` SET `phaseMask` = 16384 WHERE `phaseMask` = 182 AND `guid` IN (46977, 46979, 46980, 46981, 46982, 46983, 46984, 46985, 46986, 46987, 46988, 46989, 46990, 46991, 46992, 46993, 46994, 46999, 47001, 47003, 47010, 47011, 47012, 47014, 47163, 47164, 47165, 47166, 47167, 47168, 47169, 47170, 47172, 47173, 47174, 47175, 47176, 47180);
-- TDB phase 186: 6 rows, was 194
UPDATE `gameobject` SET `phaseMask` = 16384 WHERE `phaseMask` = 194 AND `guid` IN (47008, 47034, 47035, 47045, 47183, 47191);

-- Greymane Manor 6545: Legion's Exodus stagecoach (24438: clicking the Stagecoach Carriage 44928, SmartAI id 0 on
-- spellclick, teleports the player to Prince Liam in Stormglen) with its passengers belongs to the post-quake manor, where
-- the player takes Exodus; UWOW's own copies of the tableau (watchman 149390, mastiff 149393) are 0x4000 already. Before
-- this it was 8374 (0x2000 + 182) / 182 / 0x2000, visible after the quake only because 0x2000 never ended (ended at 14386
-- above). -> 0x4000: carriage 148523, horses 148526 / 149389, Krennan 148528, Lorna 148940, watchman 148984, Gwen 44460
-- 148529, Marie Allen 149056. The 182 copies of Marie Allen 148762 and the horse 148583 stand on their twins' spots and
-- stay hidden. The Stagecoach Harness 148584 is removed in 88 (its accessories doubled the carriage and horses).
UPDATE `creature` SET `phaseMask` = 16384 WHERE `phaseMask` = 8374 AND `guid` IN (148523, 148526, 148528, 148940, 148984);
UPDATE `creature` SET `phaseMask` = 16384 WHERE `phaseMask` = 182 AND `guid` = 148529 AND `id` = 44460;
UPDATE `creature` SET `phaseMask` = 16384 WHERE `phaseMask` = 8192 AND `guid` IN (149056, 149389) AND `id` IN (38853, 43338);

-- Melinda Hammond 36291 (388385), giver and ender of Save the Children! (14368), is in TDB 4.4.2 phase group 471 = {182, 183}
-- (both Duskhaven stages, as Lord Godfrey 36290 and the watchmen 36690 at the same farm, Legion 0x6000): 0x2000 -> 0x6000,
-- so a player who still has 14368 after the quake can hand it in (review B W1).
UPDATE `creature` SET `phaseMask` = 24576 WHERE `phaseMask` = 8192 AND `guid` = 388385 AND `id` = 36291;

-- Spawns that the sniff puts in the post-quake state (TDB 4.4.2 phase 183 = 0x4000, same entry within 5 yd) but Legion
-- had in 0x2000 only: with 0x2000 ending at 14386 they would vanish, among them Chance 36459 (Grandma's Cat 14401) and
-- Koroth 36528 (The Hungry Ettin). Entries 1412, 36459, 36460, 36512, 36528, 36671, 50260.
UPDATE `creature` SET `phaseMask` = 16384 WHERE `phaseMask` = 8192 AND `guid` IN (149230, 149241, 149244, 149245, 149249, 149256, 149260, 149261, 149262, 149263, 149264, 149265, 149266, 149267, 149268, 149269, 149270, 149271, 149272, 149273, 149274, 149276, 149277, 149278, 149279, 149280, 149281, 149282, 149284, 149287, 149291, 149295, 149308, 149312, 149371, 149373);

-- Spirit healers 6491 of Duskhaven (148214, area 4788) and of the pillory square (149850, 4786) had mask 1, which a player
-- with any phase aura does not have (PhaseMgr: 1 only if no other bit): they vanished at every Duskhaven/Stormglen stage.
-- All bits, as scope A did for the city healers (walk w1).
UPDATE `creature` SET `phaseMask` = 4294967295 WHERE `phaseMask` = 1 AND `id` = 6491 AND `guid` IN (148214, 149850);
