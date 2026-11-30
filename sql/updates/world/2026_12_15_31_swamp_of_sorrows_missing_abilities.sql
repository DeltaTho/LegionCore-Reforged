-- Swamp of Sorrows: Grunt Zuul and Grunt Tharlak shoot, Jarquia enrages, the Enthralled Siren flees and Warlock 17109 summons
-- its Succubus, as in MoP (mop_world smart_scripts). In Legion 5546, 5547, 17109 and 46366 had no AIName, no smart_scripts and no
-- spell list (the generic AI does not cast spell1-8 of an empty list), and 9916 Jarquia had AIName SmartAI with 0 rows.
-- Event 0 UPDATE_IC, 1 UPDATE_OOC, 2 HEALTH_PCT, action 1 TALK, 11 CAST, 25 FLEE_FOR_ASSIST, targets 1 SELF / 2 VICTIM and the
-- flags 1 NOT_REPEATABLE / cast flag 0x40 COMBAT_MOVE are the same names and numbers in both cores. Spells in 7.3.5: 95826 Shoot
-- (Effect 31 weapon-style hit), 8599 Enrage (aura 79 + 138), 8722 Summon Succubus (Effect 56 SUMMON_PET; with a creature caster
-- Spell::EffectSummonPet summons a guardian of 10928). All four creatures have ScriptName ''; no other smart_scripts row.
-- Grunt Zuul / Tharlak: Shoot every 2.3-3.9 s at the victim, no combat movement (stand and shoot); MoP's row has no range gate.
-- Jarquia: Enrage at 30 % hp once (MoP's creature_text 9916 "becomes enraged!" is never triggered by a TALK row in MoP either;
-- Legion has none, so none is added).
-- 46366: flee at 15 % hp once, with MoP's creature_text 46366 group 0 ("attempts to run away in fear!", emote text, broadcast 1150).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (5546, 5547, 17109, 46366, 9916) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (5546, 5547, 17109, 46366, 9916) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(5546, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 95826, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Grunt Zuul - In Combat - Cast ''Shoot'''),
(5547, 0, 0, 0, '', 0, 0, 100, 0, 0, 0, 2300, 3900, 0, 11, 95826, 64, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Grunt Tharlak - In Combat - Cast ''Shoot'''),
(9916, 0, 0, 0, '', 2, 0, 100, 1, 0, 30, 0, 0, 0, 11, 8599, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jarquia - Between 0-30% Health - Cast ''Enrage'' (No Repeat)'),
(17109, 0, 0, 0, '', 1, 0, 100, 1, 3000, 5000, 0, 0, 0, 11, 8722, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Warlock - Out of Combat - Cast ''Summon Succubus'' (No Repeat)'),
(46366, 0, 0, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Enthralled Siren - Between 0-15% Health - Flee For Assist (No Repeat)'),
(46366, 0, 1, 0, '', 2, 0, 100, 1, 0, 15, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Enthralled Siren - Between 0-15% Health - Say Line 0 (No Repeat)');
DELETE FROM `creature_text` WHERE `CreatureID` = 46366 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(46366, 0, 0, '%s attempts to run away in fear!', 16, 0, 100, 0, 0, 0, 1150, 0, 0, 0, 'Enthralled Siren - Combat Flee');
