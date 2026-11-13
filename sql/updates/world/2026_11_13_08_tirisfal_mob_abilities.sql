-- Tirisfal Glades: mobs that cast nothing or the wrong spell now fight with their own abilities.
-- Sources: Legion's own creature_template_spell (UWOW, 7.x sniff) for the spells of every mob here except Devlin Agamand,
-- who has none; TrinityCore's Cataclysm and retail SmartAI (TDB 4.4.2 and 12.1.0 agree for these entries) for the rows and
-- timings; the MoP ports 6d8f6c15, d9db430a and d012613c for the selection.
-- Not in either TDB: the Scarlet Neophyte's flee (MoP d012613c), Muad's on-aggro Shock (Legion's own row, kept with TDB's
-- spell), Devlin's Arcane Missiles as a single bolt (MoP's form), the Scarlet Preserver's self-heal and the darkhounds'
-- Bite (ours, below).
-- Hungering Dead, Shambling Horror, Lost Soul, Farmer Solliden and Scarlet Preserver/Scout/Magician had AIName SmartAI and no
-- combat rows, so they only meleed (SmartAI does not read creature_template_spell).
-- Only the rows named below are deleted; every other Legion row of these creatures (source_type 0 and 13) stays.
-- No pet spells: Bite 17253 and Claw 16827 carry spell_hun_blink_strikes, which expects a hunter owner. The darkhounds use
-- the creature Bite 113687, as Legion's own Decrepit Darkhound (1547) already does.
-- Devlin Agamand: the single Arcane Missiles bolt 34447 every 4 s (MoP's tested choice; Legion has no
-- creature_template_spell for him), not the 5-missile channel 34446 of both TDBs. Both scale with the caster's level
-- (SPELL_ATTR0_LEVEL_DAMAGE_CALCULATION, spell level 20): about 31-38 per bolt at level 9. The channel would put 5 bolts in
-- 5 s and be recast at once, about 4x the damage against a level-9 player's few hundred HP.
-- Fellicent's Shade: the sniffed Arcane Bolt 13901 (Legion's creature_template_spell and both TDBs), but every 9.8-12.2 s,
-- Legion's own cadence for her bolt, instead of TDB's 3.4-4.7 s (ours, the user's decision). 13901 scales with her level
-- for the target (spell level 20): 85-99 per bolt at level 8-10, a quarter or more of a level 8-10 player's health; at TDB's
-- timer a solo player who can't interrupt her dies in about 15 s.

-- All of them already have AIName SmartAI and no ScriptName in world_legion; kept so the file stands on its own.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `ScriptName` = '' AND `entry` IN
(1523, 1527, 1528, 1531, 1536, 1538, 1539, 1548, 1549, 1657, 1664, 1910, 1936, 1941, 4280, 4281, 4282, 10358);

-- Legion rows replaced:
--  1523 id 0:  Shadow Word: Pain 589 on aggro (WotLK spell1; in 7.3.5 589 is the priest's spell). Legion's own sniff
--              (creature_template_spell 84282) and both TDBs: Slice of the Scourge.
--  1538 id 1:  2050 at 30 % health. In 7.3.5 spell 2050 is the priest's Holy Word: Serenity. No sniff or TDB has a heal for
--              the Scarlet Friar; Legion's sniff has Whirlwind 75967.
--  1664 id 0:  Improved Blocking 3248 (WotLK spell2). Legion's sniff (12169, 79732) and TDB: Shield Block and Shield Bash.
--  1910 id 1-2: Shock 2607 (WotLK spell1). Legion's sniff and TDB: Shock 11824.
--  1941 id 0-1: Shadowstep 45273 / Backstab 7159 on a gnoll (the Vile Fin Muckdweller's rows). Legion's sniff and TDB:
--              Curse of Thule 3237.
--  10358 id 2: Arcane Bolt 37361, not repeatable (cast once). Legion's sniff and TDB: Arcane Bolt 13901 as the main nuke.
-- The other ids in this DELETE do not exist in world_legion today (they are this file's own rows, for re-runs).
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND (
     (`entryorguid` = 1523 AND `id` = 0)
  OR (`entryorguid` = 1527 AND `id` = 0)
  OR (`entryorguid` = 1528 AND `id` = 0)
  OR (`entryorguid` = 1531 AND `id` = 0)
  OR (`entryorguid` = 1536 AND `id` = 5)
  OR (`entryorguid` = 1538 AND `id` IN (1, 4, 5))
  OR (`entryorguid` = 1539 AND `id` IN (4, 5))
  OR (`entryorguid` = 1548 AND `id` = 3)
  OR (`entryorguid` = 1549 AND `id` = 5)
  OR (`entryorguid` = 1657 AND `id` = 1)
  OR (`entryorguid` = 1664 AND `id` IN (0, 2, 3))
  OR (`entryorguid` = 1910 AND `id` IN (1, 2))
  OR (`entryorguid` = 1936 AND `id` IN (0, 1))
  OR (`entryorguid` = 1941 AND `id` IN (0, 1))
  OR (`entryorguid` = 4280 AND `id` IN (0, 1, 2))
  OR (`entryorguid` = 4281 AND `id` IN (0, 1, 2))
  OR (`entryorguid` = 4282 AND `id` IN (0, 1))
  OR (`entryorguid` = 10358 AND `id` = 2));

-- Events: 0 UPDATE_IC, 2 HEALTH_PCT, 4 AGGRO, 9 RANGE. Actions: 1 TALK, 11 CAST, 25 FLEE_FOR_ASSIST. Targets: 1 SELF, 2 VICTIM.
-- Cast flag 64 = SMARTCAST_COMBAT_MOVE (casters stand and cast, move when out of range or LoS).
-- Scarlet Preserver's heal: TDB uses FRIENDLY_HEALTH_PCT with target ACTION_INVOKER, which Legion's event never fills
-- (it searches only range-type targets); here she heals herself at 15-40 %.
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1523, 0, 0, 0, '', 0, 0, 100, 0, 4000, 5000, 5000, 6000, 0, 11, 84282, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cracked Skull Soldier - In Combat - Cast ''Slice of the Scourge'''),
(1527, 0, 0, 0, '', 0, 0, 100, 0, 1000, 1000, 5000, 5000, 0, 11, 3234, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Hungering Dead - In Combat - Cast ''Disease Touch'''),
(1528, 0, 0, 0, '', 0, 0, 100, 0, 4000, 4000, 8000, 8000, 0, 11, 3234, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Shambling Horror - In Combat - Cast ''Disease Touch'''),
(1531, 0, 0, 0, '', 9, 0, 100, 0, 0, 8, 12000, 18000, 0, 11, 7713, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Lost Soul - Within 0-8 Range - Cast ''Wailing Dead'''),
(1536, 0, 5, 0, '', 4, 0, 15, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Missionary - On Aggro - Say Line 0'),
(1538, 0, 4, 0, '', 0, 0, 100, 0, 3000, 4000, 20000, 25000, 0, 11, 75967, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Friar - In Combat - Cast ''Whirlwind'''),
(1538, 0, 5, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Friar - Between 0-15% Health - Flee For Assist (No Repeat)'),
(1539, 0, 4, 0, '', 4, 0, 15, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Neophyte - On Aggro - Say Line 0'),
(1539, 0, 5, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Neophyte - Between 0-15% Health - Flee For Assist (No Repeat)'),
(1548, 0, 3, 0, '', 0, 0, 100, 0, 2300, 4200, 6500, 7400, 0, 11, 113687, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Cursed Darkhound - In Combat - Cast ''Bite'''),
(1549, 0, 5, 0, '', 0, 0, 100, 0, 2300, 4200, 6500, 7400, 0, 11, 113687, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Ravenous Darkhound - In Combat - Cast ''Bite'''),
(1657, 0, 1, 0, '', 0, 0, 100, 0, 4000, 4000, 4000, 4000, 0, 11, 34447, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Devlin Agamand - In Combat - Cast ''Arcane Missiles'''),
(1664, 0, 0, 0, '', 0, 0, 100, 0, 3000, 6000, 8000, 12000, 0, 11, 12169, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Vachon - In Combat - Cast ''Shield Block'''),
(1664, 0, 2, 0, '', 0, 0, 100, 0, 4000, 4000, 6000, 6000, 0, 11, 79732, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Vachon - In Combat - Cast ''Shield Bash'''),
(1664, 0, 3, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Vachon - Between 0-15% Health - Flee For Assist (No Repeat)'),
(1910, 0, 1, 0, '', 4, 0, 100, 1, 0, 0, 0, 0, 0, 11, 11824, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Muad - On Aggro - Cast ''Shock'''),
(1910, 0, 2, 0, '', 9, 0, 100, 0, 0, 20, 5000, 8000, 0, 11, 11824, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Muad - Within 0-20 Range - Cast ''Shock'''),
(1936, 0, 0, 0, '', 9, 0, 100, 0, 0, 5, 7000, 10000, 0, 11, 11976, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Farmer Solliden - Within 0-5 Range - Cast ''Strike'''),
(1936, 0, 1, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Farmer Solliden - Between 0-15% Health - Flee For Assist (No Repeat)'),
(1941, 0, 0, 0, '', 0, 0, 100, 0, 2000, 18000, 30000, 45000, 0, 11, 3237, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Rot Hide Graverobber - In Combat - Cast ''Curse of Thule'''),
(4280, 0, 0, 0, '', 0, 0, 100, 0, 3000, 5000, 7000, 12000, 0, 11, 13953, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Preserver - In Combat - Cast ''Holy Strike'''),
(4280, 0, 1, 0, '', 2, 0, 100, 0, 15, 40, 12000, 18000, 0, 11, 13952, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Preserver - Between 15-40% Health - Cast ''Holy Light'''),
(4280, 0, 2, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Preserver - Between 0-15% Health - Flee For Assist (No Repeat)'),
(4281, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 6660, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Scout - In Combat CMC - Cast ''Shoot'''),
(4281, 0, 1, 0, '', 9, 0, 100, 0, 5, 30, 9000, 13000, 0, 11, 6979, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Scout - Within 5-30 Range - Cast ''Fire Shot'''),
(4281, 0, 2, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Scout - Between 0-15% Health - Flee For Assist (No Repeat)'),
(4282, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 3400, 4700, 0, 11, 9053, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Magician - In Combat CMC - Cast ''Fireball'''),
(4282, 0, 1, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Scarlet Magician - Between 0-15% Health - Flee For Assist (No Repeat)'),
(10358, 0, 2, 0, '', 0, 0, 100, 0, 0, 0, 9800, 12200, 0, 11, 13901, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Fellicent''s Shade - In Combat CMC - Cast ''Arcane Bolt''');
