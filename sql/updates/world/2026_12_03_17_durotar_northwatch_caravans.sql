-- Durotar, Northwatch Foothold: Breaking the Chain (25167): the Northwatch Lugs carry the supply crates in from the shore (data half of
-- the event brief E-1 in dossiers\B-...md section 3; the C++ npc_northwatch_caravan_spawner / npc_northwatch_caravan is the coder's).
-- Sourced (MoP 5077c048, user play-test request 2026-11-23 "the northwatch lugs are probably supposed to be carrying the supply
-- crates"): Wowhead 25167 2010-11-23 [+3], 2010-12-12 [+4]; wiki notes ("spawn at regular intervals ... a chain of mobs ... three to a
-- crate"); 7.3.5 DB2 73691/73736/73737 Summon Northwatch Caravan A/B/C, Vehicle 680/684/685 with VehicleSeat 7603 7604 7605(crate,
-- z 0.47) 7607 / 7615 7616(crate) / 7617 7621 7619(crate), unchanged from 5.4.8. Legion's caravan accessory rows (sniff-like seat
-- layout, kept) already match those seats.
-- Legion before: 39 static lugs/crates (39245 x11, 39249 x15, 39251 x13: the TDB snapshots of the caravans, crates floating 4.7 yd
-- over a lug), 3 idle spawners 39255 with no script, no caravan spawned. The crate was faction 35 (friendly) with npcflag SPELLCLICK
-- and SmartAI "on spellclick give credit, despawn" (UWOW): clicked, not destroyed. Both TDBs: faction 1075, npcflag 0, no SmartAI.
-- Removes: the 39 static spawns (no addon, event, pool, formation or guid SmartAI uses them: checked), Legion's 39251 smart_scripts
-- ids 0-1 (click credit; replaced by kill credit by entry, objective 266185 type 0 ObjectID 39251).
-- Overwrites: Legion's vehicle_template_accessory minion 1 / summontype 8 on the caravans -> minion 0 (a minion accessory is
-- unsummoned when it leaves its seat, Unit::_ExitVehicle UNIT_MASK_ACCESSORY) and summontype 1 / 600000 ms (MoP's backstop).
-- Ours: as MoP 5077c048 (timings, caps, stop-and-fight, clear-up).
DELETE FROM `creature` WHERE `id` IN (39245, 39249, 39251) AND `map` = 1 AND `guid` IN (80430,80431,80432,80433,80439,80440,80442,80443,80444,80445,
 80446,80459,80460,80461,80462,80463,80464,80465,80466,80467,80479,80480,80481,80482,80493,80494,80495,80496,80497,80498,80499,80500,80501,
 81607,81608,81609,81610,81612,81613);
UPDATE `creature_template` SET `faction` = 1075, `npcflag` = 0, `AIName` = 'NullCreatureAI' WHERE `entry` = 39251;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39251 AND `source_type` = 0 AND `id` IN (0, 1);
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_northwatch_caravan_spawner' WHERE `entry` = 39255;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_northwatch_caravan' WHERE `entry` IN (39244, 39318, 39319);
UPDATE `vehicle_template_accessory` SET `minion` = 0, `summontype` = 1, `summontimer` = 600000 WHERE `EntryOrAura` IN (39244, 39318, 39319);
