-- Silverpine Forest / Ruins of Gilneas: abilities of the mobs Legion does not spawn yet (Forsaken Front, Battlefront and Dalaran
-- Crater forces that the arc scopes C, D and E spawn). Without spawns these rows do nothing; with them the mobs fight as in the
-- sniff (TDB 4.4.2 / 12.1.0 rows; MoP's rows where TDB has none: 45280, 45375, 45376, 45535 with each spell in Legion's
-- own creature_template_spell for the entry, 44111 and 45374 from MoP alone). Arc scopes: drop an entry here if your event scripts it. Insert-only: none of
-- these entries has group-0 texts in Legion; the one Legion smart_scripts row replaced is 45375 id 0 (Leaping Rush on aggro), which
-- never loaded: Difficulties "1,3" do not exist on the open world.

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `ScriptName` = '' AND `entry` IN (44111, 45280, 45374, 45375, 45376, 45535, 45860, 45861, 46037, 46038, 46039, 46040, 46048, 46050, 46059, 46061, 46063, 46064, 46065, 46086);
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND (
  (`entryorguid` = 44111 AND `id` IN (0))
  OR (`entryorguid` = 45280 AND `id` IN (0, 1))
  OR (`entryorguid` = 45374 AND `id` IN (0))
  OR (`entryorguid` = 45375 AND `id` IN (0))
  OR (`entryorguid` = 45376 AND `id` IN (0, 1, 2))
  OR (`entryorguid` = 45535 AND `id` IN (0))
  OR (`entryorguid` = 45860 AND `id` IN (0, 1, 2))
  OR (`entryorguid` = 45861 AND `id` IN (0, 1, 2))
  OR (`entryorguid` = 46037 AND `id` IN (0, 1, 2))
  OR (`entryorguid` = 46038 AND `id` IN (0, 1, 2))
  OR (`entryorguid` = 46039 AND `id` IN (0, 1))
  OR (`entryorguid` = 46040 AND `id` IN (0, 1, 2, 3, 4))
  OR (`entryorguid` = 46048 AND `id` IN (0, 1, 2, 3, 4))
  OR (`entryorguid` = 46050 AND `id` IN (0, 1, 2))
  OR (`entryorguid` = 46059 AND `id` IN (0, 1, 2, 3, 4))
  OR (`entryorguid` = 46061 AND `id` IN (0, 1, 2, 3, 4))
  OR (`entryorguid` = 46063 AND `id` IN (0, 1))
  OR (`entryorguid` = 46064 AND `id` IN (0, 1))
  OR (`entryorguid` = 46065 AND `id` IN (0, 1))
  OR (`entryorguid` = 46086 AND `id` IN (0, 1)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(44111, 0, 0, 0, 2, 0, 100, 1, 0, 30, 0, 0, 11, 8599, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Worgen Invader - Between 0-30% Health - Cast ''Enrage'' (No Repeat)'),
(45280, 0, 0, 0, 0, 0, 100, 0, 2000, 4000, 8000, 12000, 11, 9080, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Vanguard - In Combat - Cast ''Hamstring'''),
(45280, 0, 1, 0, 0, 0, 100, 0, 6000, 8000, 12000, 16000, 11, 32736, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Vanguard - In Combat - Cast ''Mortal Strike'''),
(45374, 0, 0, 0, 0, 0, 100, 0, 2000, 5000, 25000, 30000, 11, 13730, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Blightspreader - In Combat - Cast ''Demoralizing Shout'''),
(45375, 0, 0, 0, 9, 0, 100, 0, 8, 25, 15000, 20000, 11, 75002, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Worgen Rusher - Within 8-25 Range - Cast ''Leaping Rush'''),
(45376, 0, 0, 0, 0, 0, 100, 0, 5000, 8000, 10000, 14000, 11, 80012, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Sharpshooter - In Combat - Cast ''Chimera Shot'''),
(45376, 0, 1, 0, 0, 0, 100, 0, 6000, 9000, 15000, 20000, 11, 79721, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Sharpshooter - In Combat - Cast ''Explosive Shot'''),
(45376, 0, 2, 0, 0, 0, 100, 0, 0, 0, 2300, 3900, 11, 6660, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Sharpshooter - In Combat - Cast ''Shoot'''),
(45535, 0, 0, 0, 9, 0, 100, 0, 8, 25, 15000, 20000, 11, 75002, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Worgen Rusher - Within 8-25 Range - Cast ''Leaping Rush'''),
(45860, 0, 0, 0, 2, 0, 100, 1, 0, 30, 0, 0, 11, 63227, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Bloodfang Berserker - Between 0-30% Health - Cast ''Enrage'' (No Repeat)'),
(45860, 0, 1, 0, 2, 0, 100, 1, 0, 30, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Bloodfang Berserker - Between 0-30% Health - Say Line 0 (No Repeat)'),
(45860, 0, 2, 0, 0, 0, 100, 0, 4000, 7000, 18000, 20000, 11, 79881, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Bloodfang Berserker - In Combat - Cast ''Slam'''),
(45861, 0, 0, 0, 0, 0, 100, 0, 0, 0, 2300, 3900, 11, 87603, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Worgen Commando - In Combat - Cast ''Shoot'''),
(45861, 0, 1, 0, 0, 0, 100, 0, 7000, 8000, 15000, 20000, 11, 79721, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Worgen Commando - In Combat - Cast ''Explosive Shot'''),
(45861, 0, 2, 0, 0, 0, 100, 0, 9000, 12000, 22000, 25000, 11, 80003, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Worgen Commando - In Combat - Cast ''Black Arrow'''),
(46037, 0, 0, 0, 2, 0, 100, 1, 0, 30, 0, 0, 11, 63227, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Worgen Warbringer - Between 0-30% Health - Cast ''Enrage'' (No Repeat)'),
(46037, 0, 1, 0, 2, 0, 100, 1, 0, 30, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Worgen Warbringer - Between 0-30% Health - Say Line 0 (No Repeat)'),
(46037, 0, 2, 0, 0, 0, 100, 0, 4000, 7000, 18000, 20000, 11, 79881, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Worgen Warbringer - In Combat - Cast ''Slam'''),
(46038, 0, 0, 0, 0, 0, 100, 0, 0, 0, 2300, 3900, 11, 87603, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Worgen Commando - In Combat - Cast ''Shoot'''),
(46038, 0, 1, 0, 0, 0, 100, 0, 7000, 8000, 15000, 20000, 11, 79721, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Worgen Commando - In Combat - Cast ''Explosive Shot'''),
(46038, 0, 2, 0, 0, 0, 100, 0, 9000, 12000, 22000, 25000, 11, 80003, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Worgen Commando - In Combat - Cast ''Black Arrow'''),
(46039, 0, 0, 0, 9, 0, 100, 0, 0, 8, 15000, 18000, 11, 17207, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dwarven Infantry - Within 0-8 Range - Cast ''Whirlwind'''),
(46039, 0, 1, 0, 0, 0, 100, 0, 9000, 15000, 25000, 28000, 11, 7020, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Dwarven Infantry - In Combat - Cast ''Stoneform'''),
(46040, 0, 0, 0, 11, 0, 100, 0, 0, 0, 0, 0, 11, 84442, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, '7th Legion Scout - On Respawn - Cast ''Stealth'''),
(46040, 0, 1, 0, 7, 0, 100, 0, 0, 0, 0, 0, 11, 84442, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, '7th Legion Scout - On Evade - Cast ''Stealth'''),
(46040, 0, 2, 0, 0, 0, 100, 0, 9000, 12000, 6000, 9000, 11, 79862, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, '7th Legion Scout - In Combat - Cast ''Backstab'''),
(46040, 0, 3, 0, 9, 0, 100, 0, 0, 12, 13600, 14500, 11, 79584, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, '7th Legion Scout - Within 0-12 Range - Cast ''Fan of Knives'''),
(46040, 0, 4, 0, 2, 0, 100, 1, 0, 30, 0, 0, 11, 80576, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, '7th Legion Scout - Between 0-30% Health - Cast ''Shadowstep'' (No Repeat)'),
(46048, 0, 0, 0, 0, 0, 100, 0, 0, 0, 3400, 4700, 11, 79858, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Mage - In Combat - Cast ''Frostbolt'''),
(46048, 0, 1, 0, 1, 0, 100, 0, 500, 1000, 1800000, 1800000, 11, 79865, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Mage - Out of Combat - Cast ''Frost Armor'''),
(46048, 0, 2, 0, 9, 0, 100, 0, 0, 8, 13600, 14500, 11, 79850, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Mage - Within 0-8 Range - Cast ''Frost Nova'''),
(46048, 0, 3, 0, 0, 0, 100, 0, 6000, 9000, 25000, 28000, 11, 79860, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Mage - In Combat - Cast ''Blizzard'''),
(46048, 0, 4, 0, 0, 0, 100, 0, 11000, 11000, 22000, 23000, 11, 79859, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Mage - In Combat - Cast ''Ice Lance'''),
(46050, 0, 0, 0, 2, 0, 100, 1, 0, 30, 0, 0, 11, 63227, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Bloodfang Berserker - Between 0-30% Health - Cast ''Enrage'' (No Repeat)'),
(46050, 0, 1, 0, 2, 0, 100, 1, 0, 30, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Bloodfang Berserker - Between 0-30% Health - Say Line 0 (No Repeat)'),
(46050, 0, 2, 0, 0, 0, 100, 0, 4000, 7000, 18000, 20000, 11, 79881, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Bloodfang Berserker - In Combat - Cast ''Slam'''),
(46059, 0, 0, 0, 0, 0, 100, 0, 0, 0, 3400, 4700, 11, 34446, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Phin Odelic - In Combat - Cast ''Arcane Missiles'''),
(46059, 0, 1, 0, 9, 0, 100, 0, 0, 8, 14000, 16000, 11, 22938, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Phin Odelic - Within 0-8 Range - Cast ''Arcane Explosion'''),
(46059, 0, 2, 0, 0, 0, 100, 0, 6000, 8000, 18000, 20000, 11, 79880, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Phin Odelic - In Combat - Cast ''Slow'''),
(46059, 0, 3, 0, 2, 0, 100, 1, 0, 30, 0, 0, 11, 21655, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Phin Odelic - Between 0-30% Health - Cast ''Blink'' (No Repeat)'),
(46059, 0, 4, 0, 0, 0, 100, 0, 9000, 12000, 28000, 32000, 11, 79868, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Phin Odelic - In Combat - Cast ''Arcane Blast'''),
(46061, 0, 0, 0, 0, 0, 100, 0, 0, 0, 3400, 4700, 11, 34446, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Loremaster Dibbs - In Combat - Cast ''Arcane Missiles'''),
(46061, 0, 1, 0, 9, 0, 100, 0, 0, 8, 14000, 16000, 11, 22938, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loremaster Dibbs - Within 0-8 Range - Cast ''Arcane Explosion'''),
(46061, 0, 2, 0, 0, 0, 100, 0, 6000, 8000, 18000, 20000, 11, 79880, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Loremaster Dibbs - In Combat - Cast ''Slow'''),
(46061, 0, 3, 0, 2, 0, 100, 1, 0, 30, 0, 0, 11, 21655, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Loremaster Dibbs - Between 0-30% Health - Cast ''Blink'' (No Repeat)'),
(46061, 0, 4, 0, 0, 0, 100, 0, 9000, 12000, 28000, 32000, 11, 79868, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Loremaster Dibbs - In Combat - Cast ''Arcane Blast'''),
(46063, 0, 0, 0, 2, 0, 100, 1, 0, 25, 0, 0, 11, 32714, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Worgen - Between 0-25% Health - Cast ''Enrage'' (No Repeat)'),
(46063, 0, 1, 0, 2, 0, 100, 1, 0, 25, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Worgen - Between 0-25% Health - Say Line 0 (No Repeat)'),
(46064, 0, 0, 0, 2, 0, 100, 1, 0, 25, 0, 0, 11, 32714, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Worgen - Between 0-25% Health - Cast ''Enrage'' (No Repeat)'),
(46064, 0, 1, 0, 2, 0, 100, 1, 0, 25, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Hillsbrad Worgen - Between 0-25% Health - Say Line 0 (No Repeat)'),
(46065, 0, 0, 0, 0, 0, 100, 0, 0, 0, 2300, 3900, 11, 86249, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, '7th Legion Submariner - In Combat - Cast ''Throw'''),
(46065, 0, 1, 0, 9, 0, 100, 0, 0, 5, 12000, 17000, 11, 81087, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, '7th Legion Submariner - Within 0-5 Range - Cast ''Puncture Wound'''),
(46086, 0, 0, 0, 0, 0, 100, 0, 5000, 8000, 15000, 18000, 11, 32736, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Vanguard - In Combat - Cast ''Mortal Strike'''),
(46086, 0, 1, 0, 9, 0, 100, 0, 0, 5, 11000, 12000, 11, 9080, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Forsaken Vanguard - Within 0-5 Range - Cast ''Hamstring''');
DELETE FROM `creature_text` WHERE `GroupID` = 0 AND `CreatureID` IN (45860, 46037, 46050, 46063, 46064);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(45860, 0, 0, '%s becomes enraged!', 16, 0, 100, 0, 0, 0, 10677, 0, 0, 0, 'combat Enrage'),
(46037, 0, 0, '%s becomes enraged!', 16, 0, 100, 0, 0, 0, 10677, 0, 0, 0, 'combat Enrage'),
(46050, 0, 0, '%s becomes enraged!', 16, 0, 100, 0, 0, 0, 10677, 0, 0, 0, 'combat Enrage'),
(46063, 0, 0, '%s becomes enraged!', 16, 0, 100, 0, 0, 0, 10677, 0, 0, 0, 'combat Enrage'),
(46064, 0, 0, '%s becomes enraged!', 16, 0, 100, 0, 0, 0, 10677, 0, 0, 0, 'combat Enrage');
