-- Gilneas / Gilneas City (zones 4714, 4755): dormant SmartAI templates (internal notes ported-zones-ek.md).
-- Their smart_scripts rows never ran: creature_template.AIName was '' (CreatureAISelector picks SmartAI only for AIName
-- 'SmartAI'). Decisions for the zone's eight templates:
--   35505 Bloodfang Ripper  FIX+ENABLE  source: TDB 12.1 = TDB 4.4.2 = MoP (rows and text 10677). Legion's one UWOW row cast
--                                       Enrage at 5-20 % every 7-8 s; the generic AI meanwhile cast it at any health from
--                                       creature_template_spell. Now: once per fight at 30 %, with "%s becomes enraged!".
--   34851 Panicked Citizen   LEAVE      UWOW rows are combat-only (RANGE needs a victim); nothing fights the citizens
--                                       (phase 1, rippers phase 4; friendly to players); TALK 1 has no text. TDB has paths.
--   42722 Young Mastiff      LEAVE      OOC TALK 0 every 20 s with no creature_text anywhere (Legion, TDB, MoP).
--   35869 / 36652 / 38797 / 44469 Vitus Darkwalker  LEAVE  UWOW "Summon Imp Company" (44163) on spawn: no sniff source
--                                       (TDB has no cast and no Fizzle 24656 spawn).
-- Guarded (AIName '' AND ScriptName ''); the row fix is DELETE + INSERT of the two rows replaced, so a replay is a no-op.

-- 35505 Bloodfang Ripper: TDB's 30 % Enrage with its emote, replacing UWOW's row 0 (5-20 %, repeating, interrupt flag)
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35505 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`,
  `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`,
  `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`,
  `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35505, 0, 0, 1, '', 2, 0, 100, 1, 0, 30, 0, 0, 0, 11, 8599, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Bloodfang Ripper - Between 0-30% Health - Cast Enrage (No Repeat)'),
(35505, 0, 1, 0, '', 61, 0, 100, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Bloodfang Ripper - Between 0-30% Health - Say Line 0 (No Repeat)');

DELETE FROM `creature_text` WHERE `CreatureID` = 35505 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`,
  `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(35505, 0, 0, '%s becomes enraged!', 16, 0, 100, 0, 0, 0, 10677, 0, 0, 0, 'Bloodfang Ripper - combat Enrage');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 35505 AND `AIName` = '' AND `ScriptName` = '';
