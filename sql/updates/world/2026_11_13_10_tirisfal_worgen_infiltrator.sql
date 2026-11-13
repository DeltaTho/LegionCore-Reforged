-- Tirisfal Glades: a Decrepit or Cursed Darkhound that a player pulls makes that player summon, 5 seconds later, the Worgen
-- Infiltrator who gives him Escaped From Gilneas (24992), once. Before, every Cursed or Ravenous Darkhound at 40-70 % health
-- had a 10 % chance to vanish mid-fight (no kill, no loot, no Darkhound Blood for 24990), and its worgen pushed 24992 into
-- the log of every player within 15 yards with no check: players who had done it got it again and could never hand it in,
-- players who had it got a second copy, Alliance players and players under level 5 got a quest they cannot take.
--
-- Sourced: TDB 4.4.2 (Cataclysm Classic) smart_scripts 1547 id 2 / 1548 id 2 (aggro -> action list), 154700 / 154800
-- (after 5 s the aggressor casts Summon Worgen Infiltrator 73150), 38949 ids 0-1 (just summoned -> say, add 24992 to the
-- summoner) and conditions 22/3/1547 and 22/3/1548 (24992 not taken, complete or rewarded); warcraft.wiki.gg Escaped From
-- Gilneas: start "Automatic", "a Worgen Infiltrator stands a chance of spawning on players". The Ravenous Darkhound has no
-- summon in TDB, so it loses Legion's.
--
-- Ours:
-- - The puller is stored on aggro and casts the summon on himself from the stored list. TDB's INVOKER_CAST uses the
--   darkhound's last invoker, which Legion's Leaping Bite row (RANGE, passes the victim) resets to whoever it is fighting:
--   a pet or group mate tanking would have taken the summon.
-- - A pending summon is dropped when the darkhound dies (the target store and the action list survive death and respawn,
--   so it would otherwise fire after the respawn, wherever the puller is by then).
-- - One QUEST_NONE condition instead of TDB's three negated ones (false for a pet, so a pet that pulls first summons
--   nothing); the quest's race mask and minimum level, because the direct add skips CanTakeQuest; map 0 only (Legion reuses
--   the Cursed Darkhound in the Death Knight campaign scenario, map 1617).
-- - The same checks on the worgen's just-summoned say + add, as a second line; his despawn 8 s after the summon does not
--   depend on them (the summon itself lasts 15 s). Legion's 8 s line duration is kept.
-- - A triggered summon, so a player who is casting, stunned or on global cooldown still gets it.
--
-- Replaces Legion smart_scripts 1548 ids 1-2 and 1549 ids 1-2 (HEALTH_PCT 40-70 %, 10 % -> self-cast 73150 + FORCE_DESPAWN)
-- and 38949 ids 0-2 (just summoned -> say; on text over -> OFFER_QUEST 24992 directAdd to PLAYER_DISTANCE 15; despawn).
-- Kept: 1547 ids 0-1, 1548 id 0, 1549 ids 0 and 3-4 (Leaping Bite, Bite, Shadow Nova -> Shadowy Aura + die), and the Bite
-- rows of 2026_11_13_08 (1548 id 3, 1549 id 5).

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `ScriptName` = '' AND `entry` IN (1547, 1548, 38949);

DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND (
     (`entryorguid` = 1547 AND `id` IN (2, 3, 4))
  OR (`entryorguid` = 1548 AND `id` IN (1, 2, 4))
  OR (`entryorguid` = 1549 AND `id` IN (1, 2))
  OR (`entryorguid` = 38949 AND `id` IN (0, 1, 2)));
DELETE FROM `smart_scripts` WHERE `source_type` = 9 AND `entryorguid` IN (154700, 154800);

-- Events: 4 AGGRO (invoker = the enemy), 61 LINK, 6 DEATH, 0 in a type-9 action list (the timer type decides),
-- 54 JUST_SUMMONED (invoker = the summoner).
-- Actions: 64 STORE_TARGET_LIST (param1 = store id), 80 CALL_TIMED_ACTIONLIST (param1 = list, 0 = none: clears a pending
-- list; param2 2 = timers run in and out of combat, as TDB), 11 CAST (flags 2 triggered + 16 CAST_FORCE_TARGET_SELF: the
-- target casts on itself), 41 FORCE_DESPAWN, 1 TALK, 7 OFFER_QUEST (param2 1 = add directly).
-- Targets: 1 SELF, 7 ACTION_INVOKER, 12 STORED (param1 = store id).
-- A darkhound that dies within the 5 s summons nothing (as TDB: a dead creature's AI does not update); the next one does.
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(1547, 0, 2, 3, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Decrepit Darkhound - On Aggro - Store Puller (Worgen Infiltrator)'),
(1547, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 154700, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Decrepit Darkhound - Linked - Run Script (Worgen Infiltrator)'),
(1547, 0, 4, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 80, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Decrepit Darkhound - On Death - Drop A Pending Worgen Infiltrator'),
(1548, 0, 1, 2, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Cursed Darkhound - On Aggro - Store Puller (Worgen Infiltrator)'),
(1548, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 154800, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cursed Darkhound - Linked - Run Script (Worgen Infiltrator)'),
(1548, 0, 4, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 80, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cursed Darkhound - On Death - Drop A Pending Worgen Infiltrator'),
(154700, 9, 0, 0, '', 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 73150, 18, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Decrepit Darkhound - Action list - Puller Casts ''Summon Worgen Infiltrator'' On Himself'),
(154800, 9, 0, 0, '', 0, 0, 100, 0, 5000, 5000, 0, 0, 0, 11, 73150, 18, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Cursed Darkhound - Action list - Puller Casts ''Summon Worgen Infiltrator'' On Himself'),
(38949, 0, 0, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 41, 8000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Worgen Infiltrator - Just Summoned - Despawn In 8 s'),
(38949, 0, 1, 2, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 8000, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Worgen Infiltrator - Just Summoned - Say Line 0'),
(38949, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 7, 24992, 1, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Worgen Infiltrator - Linked - Add Quest ''Escaped From Gilneas'' To Summoner');

-- SmartAI conditions: source 22, SourceGroup = event id + 1, SourceEntry = entry, SourceId = source_type; ConditionTarget 0 =
-- the event's invoker (the aggressor for 1547/1548, the summoner for 38949). Types: 22 MAPID, 14 QUEST_NONE (player only,
-- false when the quest is in the log, complete or rewarded), 16 RACE (24992's AllowableRaces), 27 LEVEL (value2 3 = >=,
-- 24992's MinLevel 5). The 38949 group 3 in the DELETE is an earlier draft's key, for databases that ran it.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceId` = 0 AND (
     (`SourceEntry` = 1547 AND `SourceGroup` = 3)
  OR (`SourceEntry` = 1548 AND `SourceGroup` = 2)
  OR (`SourceEntry` = 38949 AND `SourceGroup` IN (2, 3)));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 3, 1547, 0, 0, 22, 0, 0, 0, 0, 0, 0, '', 'Decrepit Darkhound - Worgen Infiltrator only in the open world (not the DK scenario)'),
(22, 3, 1547, 0, 0, 14, 0, 24992, 0, 0, 0, 0, '', 'Decrepit Darkhound - Worgen Infiltrator only for a player who never had Escaped From Gilneas'),
(22, 3, 1547, 0, 0, 16, 0, 234881970, 0, 0, 0, 0, '', 'Decrepit Darkhound - Worgen Infiltrator only for a race that can take Escaped From Gilneas'),
(22, 3, 1547, 0, 0, 27, 0, 5, 3, 0, 0, 0, '', 'Decrepit Darkhound - Worgen Infiltrator only from level 5 (Escaped From Gilneas MinLevel)'),
(22, 2, 1548, 0, 0, 22, 0, 0, 0, 0, 0, 0, '', 'Cursed Darkhound - Worgen Infiltrator only in the open world (not the DK scenario)'),
(22, 2, 1548, 0, 0, 14, 0, 24992, 0, 0, 0, 0, '', 'Cursed Darkhound - Worgen Infiltrator only for a player who never had Escaped From Gilneas'),
(22, 2, 1548, 0, 0, 16, 0, 234881970, 0, 0, 0, 0, '', 'Cursed Darkhound - Worgen Infiltrator only for a race that can take Escaped From Gilneas'),
(22, 2, 1548, 0, 0, 27, 0, 5, 3, 0, 0, 0, '', 'Cursed Darkhound - Worgen Infiltrator only from level 5 (Escaped From Gilneas MinLevel)'),
(22, 2, 38949, 0, 0, 14, 0, 24992, 0, 0, 0, 0, '', 'Worgen Infiltrator - say and add Escaped From Gilneas only if the summoner never had it'),
(22, 2, 38949, 0, 0, 16, 0, 234881970, 0, 0, 0, 0, '', 'Worgen Infiltrator - say and add Escaped From Gilneas only for a race that can take it'),
(22, 2, 38949, 0, 0, 27, 0, 5, 3, 0, 0, 0, '', 'Worgen Infiltrator - say and add Escaped From Gilneas only from level 5');
