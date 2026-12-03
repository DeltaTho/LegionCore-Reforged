-- The Lost Isles, Oomlot (24929 Send a Message): Yngwie yells once and vanishes behind his illusion at half health.
-- What the player sees: Yngwie 38696 yells "Echuta, gobin!" as the fight starts and, at half health, says "GOBIN!!!" and
-- casts Voodoo Illusion (75942: summon 40722 + 72343 Hallucination), once per fight.
-- Legion today: his only SmartAI row (id 0) casts 75942 1 s into every fight and again every 30 s; he has no texts.
-- Sourced: TDB 12.1 / 4.4.2 creature_text 38696 groups 0/1 (BroadcastText 38555 yell, 38552 say); wiki note "spawns a
-- Voodoo Illusion at 50% health"; comments 2010-12-25 [+7] (the aggro yell), 2012-04-02 ("GOBIN!!!"). TDB 12.1 has no
-- SmartAI for him. Ours: the rows (as MoP), triggered cast.
-- Replaces Legion's smart_scripts 38696 id 0 (UPDATE_IC 1 s / 30 s cast of 75942).
DELETE FROM `creature_text` WHERE `CreatureID` = 38696 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(38696, 0, 0, 'Echuta, gobin!', 14, 0, 100, 0, 0, 0, 38555, 0, 0, 0, 'Yngwie - aggro'),
(38696, 1, 0, 'GOBIN!!!', 12, 0, 100, 0, 0, 0, 38552, 0, 0, 0, 'Yngwie - Voodoo Illusion at 50%');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38696 AND `source_type` = 0 AND `id` IN (0, 1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38696, 0, 0, 0, '', 4, 0, 100, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Yngwie - On Aggro - Yell Line 0 (No Repeat)'),
(38696, 0, 1, 2, '', 2, 0, 100, 1, 0, 50, 0, 0, 0, 11, 75942, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Yngwie - Between 0-50% Health - Cast Voodoo Illusion (No Repeat)'),
(38696, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Yngwie - Linked - Say Line 1');

-- Scaling for the Voodoo Illusion 40722 he summons (no creature_template_scaling row, legion_lint L7/L9): Yngwie's own
-- sniffed row (5-20). Ours: the copy; VerifiedBuild 0 marks it.
DELETE FROM `creature_template_scaling` WHERE `Entry` = 40722;
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`, `VerifiedBuild`) VALUES
(40722, 5, 20, 0, 0, 0, 0);
