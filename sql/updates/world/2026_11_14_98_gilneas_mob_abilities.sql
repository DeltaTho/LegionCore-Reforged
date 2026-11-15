-- Gilneas and Gilneas City: the Forsaken invaders, the Northgate Rebels and the Gilneas nobles use their abilities.
-- None of these mobs had a running AI with combat rows: they had no AIName, so the generic AggressorAI fired their
-- creature_template_spell spells on a 5-40 s timer at any range, or (Forsaken Sailor 36396 and the three Forsaken Infantry
-- 37692 / 38192 / 38616) had no spells at all and only meleed. Rows follow the sniff-based TrinityCore rows of TDB 4.4.2 /
-- 12.1.0 (identical for these entries), which are also what MoP's 6d8f6c15 file 006 carries, except: Forsaken Assassin 36207
-- takes TDB's in-combat Backstab timer (MoP: "victim behind me" plus on-summon talk/attack-summoner rows; nothing in Legion
-- casts its summon spell 68491), the Howling Banshee's Banshee Screech goes on the victim as MoP has it (TDB self-casts it, which fails in TC, but
-- Legion's CheckExplicitTarget lets a caster target itself with an enemy spell: the banshee would silence itself), and
-- Baron Ashbury's enrage emote is Legion's own group 4 ("%s becomes enraged!" / "%s falls into a frenzy!", BT 24144 / 30726).
-- Replaces Legion's Northgate Rebel 36057 ids 0-3 (Shoot 59146, Multi-Shot 21390, Cleave 15496 every 0.6-2.9 s and a
-- Demoralizing Shout at 40-70 %), which never ran (AIName empty): TDB's Shoot 6660 and Cleave 15496 at 0-5 yd instead.
-- Not written here: Gilneas City Guard 35504 (MoP's rows instakill the victim with 67595 every 2 s and send the guard after
-- Bloodfang Rippers; no sniff row, and the 14204 Bloodfang Lurkers stand within 40 yd), Celestine 44459 (no spawn),
-- Vitus Darkwalker 44469 (MoP's Shadow Channelling has no sniff source; Legion has its own Summon Visual aura and imp row),
-- Rampaging Worgen 35660 (C++ npc_rampaging_worgen2, no spawn), Wounded Guard 47091 (46577 Wounded is a script effect with
-- no handler in Legion: the cast would do nothing).

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `ScriptName` = '' AND `entry` IN (36057, 36207, 36396, 36488, 36671, 36813, 37692, 37733, 37735, 37757, 38022, 38192, 38210, 38616);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND (
  (`entryorguid` = 36057 AND `id` IN (0, 1, 2, 3))
  OR (`entryorguid` IN (36207, 36396, 36488, 36671, 36813, 37692, 37733, 38210, 38192, 38616) AND `id` = 0)
  OR (`entryorguid` IN (37735, 37757, 38022) AND `id` IN (0, 1)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(36057, 0, 0, 0, 0, 0, 100, 0, 0, 0, 2300, 3900, 11, 6660, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Northgate Rebel - In Combat - Cast ''Shoot'''),
(36057, 0, 1, 0, 9, 0, 100, 0, 0, 5, 12000, 14500, 11, 15496, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Northgate Rebel - Within 0-5 Range - Cast ''Cleave'''),
(36207, 0, 0, 0, 0, 0, 100, 0, 9000, 12000, 6000, 9000, 11, 75360, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Assassin - In Combat - Cast ''Backstab'''),
(36396, 0, 0, 0, 0, 0, 100, 0, 3500, 4500, 14000, 20000, 11, 75361, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Sailor - In Combat - Cast ''Swashbuckling Slice'''),
(36488, 0, 0, 0, 0, 0, 100, 0, 6000, 9000, 18000, 27000, 11, 75395, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Castaway - In Combat - Cast ''Planked'''),
(36671, 0, 0, 0, 0, 0, 100, 0, 4000, 7000, 17000, 22000, 11, 75388, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Scout - In Combat - Cast ''Rusty Cut'''),
(36813, 0, 0, 0, 0, 0, 100, 0, 5000, 6000, 18500, 21500, 11, 744, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Vilebrood Skitterer - In Combat - Cast ''Poison'''),
(37692, 0, 0, 0, 0, 0, 100, 0, 2500, 4500, 12000, 13000, 11, 57846, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Infantry - In Combat - Cast ''Heroic Strike'''),
(37733, 0, 0, 0, 0, 0, 100, 0, 4000, 7000, 15000, 19000, 11, 75359, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Lord Walden - In Combat - Cast ''Seasoned Brandy'''),
(37735, 0, 0, 1, 2, 0, 100, 1, 0, 30, 0, 0, 11, 8599, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Baron Ashbury - Between 0-30% Health - Cast ''Enrage'' (No Repeat)'),
(37735, 0, 1, 0, 61, 0, 100, 1, 0, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Baron Ashbury - Between 0-30% Health - Say Line 4 (No Repeat)'),
(37757, 0, 0, 0, 0, 0, 100, 0, 0, 0, 3400, 4700, 11, 9613, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Howling Banshee - In Combat - Cast ''Shadow Bolt'''),
(37757, 0, 1, 0, 0, 0, 100, 0, 8000, 12000, 25000, 27000, 11, 75438, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Howling Banshee - In Combat - Cast ''Banshee Screech'''),
(38022, 0, 0, 0, 0, 0, 100, 0, 0, 0, 2300, 3900, 11, 6660, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Veteran Dark Ranger - In Combat - Cast ''Shoot'''),
(38022, 0, 1, 0, 0, 0, 100, 0, 8500, 12000, 18500, 24000, 11, 75439, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Veteran Dark Ranger - In Combat - Cast ''Black Shot'''),
(38192, 0, 0, 0, 0, 0, 100, 0, 2500, 4500, 12000, 13000, 11, 57846, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Infantry - In Combat - Cast ''Heroic Strike'''),
(38210, 0, 0, 0, 0, 0, 100, 0, 0, 0, 2300, 3900, 11, 6660, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Crossbowman - In Combat - Cast ''Shoot'''),
(38616, 0, 0, 0, 0, 0, 100, 0, 2500, 4500, 12000, 13000, 11, 57846, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Infantry - In Combat - Cast ''Heroic Strike''');
