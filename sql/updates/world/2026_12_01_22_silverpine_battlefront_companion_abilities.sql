-- Silverpine Forest, the Battlefront: Lord Godfrey (45878), Lord Walden (45879) and Baron Ashbury (45880) fight with their spells
-- while they go with the player (2026_11_14_63). Legion's sniffed creature_template_spell lists their kits: Godfrey a fire mage
-- (Molten Armor 79849, Fireball 79854, Flamestrike 79856, Blast Wave 79857), Walden a holy priest (Inner Fire 48168, Holy Smite
-- 9734, Power Word: Shield 11974, Holy Nova 85965, Penance), Ashbury a shadow priest (Shadowform 16592, Shadow Word: Pain 262387,
-- Mind Blast 13860, Psychic Scream 22884). In game (2026-11-29) they cast nothing: Legion's only row, Godfrey id 4, cast
-- Fireball on aggro at himself (target SELF). MoP (mop_world) gives each one only an aggro buff, plus Walden's shield.
-- Timers are ours (no sniffed timings). Left out: Psychic Scream (an area fear would scatter mobs into more pulls), Penance
-- 54520/262879 (the channel's triggered damage halves, implicit target CHANNEL_TARGET: they don't cast alone) and 79848 (Molten
-- Armor's proc damage).
-- Legion before this file: 45878 id 4 only (replaced here); no rows for 45879 or 45880.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (45878, 45879, 45880) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45878, 0, 0, 0, 4, 0, 100, 0, 0, 0, 0, 0, 11, 79849, 32, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Lord Godfrey - On Aggro - Cast ''Molten Armor'''),
(45878, 0, 1, 0, 0, 0, 100, 0, 0, 0, 3000, 4000, 11, 79854, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Lord Godfrey - In Combat - Cast ''Fireball'''),
(45878, 0, 2, 0, 0, 0, 100, 0, 8000, 12000, 18000, 24000, 11, 79856, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Lord Godfrey - In Combat - Cast ''Flamestrike'''),
(45878, 0, 3, 0, 9, 0, 100, 0, 0, 8, 15000, 20000, 11, 79857, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Lord Godfrey - Within 0-8 Range - Cast ''Blast Wave'''),
(45879, 0, 0, 0, 4, 0, 100, 0, 0, 0, 0, 0, 11, 48168, 32, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Lord Walden - On Aggro - Cast ''Inner Fire'''),
(45879, 0, 1, 0, 0, 0, 100, 0, 0, 0, 3000, 4500, 11, 9734, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Lord Walden - In Combat - Cast ''Holy Smite'''),
(45879, 0, 2, 0, 0, 0, 100, 0, 1000, 3000, 30000, 35000, 11, 11974, 32, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 'Lord Walden - In Combat - Cast ''Power Word: Shield'' on the player'),
(45879, 0, 3, 0, 0, 0, 100, 0, 10000, 14000, 15000, 20000, 11, 85965, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Lord Walden - In Combat - Cast ''Holy Nova'''),
(45880, 0, 0, 0, 4, 0, 100, 0, 0, 0, 0, 0, 11, 16592, 32, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Baron Ashbury - On Aggro - Cast ''Shadowform'''),
(45880, 0, 1, 0, 0, 0, 100, 0, 0, 1000, 15000, 18000, 11, 262387, 32, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Baron Ashbury - In Combat - Cast ''Shadow Word: Pain'''),
(45880, 0, 2, 0, 0, 0, 100, 0, 2000, 3000, 6000, 8000, 11, 13860, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 'Baron Ashbury - In Combat - Cast ''Mind Blast''');
