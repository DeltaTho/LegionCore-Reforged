-- Hillsbrad Foothills, Ruins of Southshore: Studies in Lethality 28324 fills its Blight Sample meter one sample at a time,
-- and the Blight Slimes grow angry as it fills.
-- 7.3.5 data: the Lethality Analyzer 63426 casts Collect Specimen 89752 (channel, 250 ms periodic trigger of Depleted 89756
-- on the slime); Specimen Collected 88769 = energize alternate power +1, KILL_CREDIT 48290 (the objective "Blight Sample
-- taken" x250); Lethality Analyzer 88375 = aura 346 with UnitPowerBar 24 "Blight Sample" 0..250, start 0, no regeneration,
-- castable in zone 267 (area group 2822). Nothing applied 88375 or cast 88769: Legion credited 20 samples in 8 s from a
-- timed list on the first Collect Specimen hit, 60 s per slime (no meter, no anger).
-- Replaces Legion's smart_scripts 48136 id 0 (SPELLHIT 89752 -> action list 4813600, "timekillcredit") and the 20 rows of
-- list 4813600 (KILLEDMONSTER 48290 every 500 ms): the same 20 samples per 5 s channel now come from the sourced spell, one
-- per Depleted tick, and fill the meter. Row 0 is now the slime's Corrosive Ooze 9459 (its creature_template_spell list,
-- which SmartAI never cast; MoP's row after TDB 4.4.2).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 48136 AND `source_type` = 0 AND `id` IN (0, 1);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 4813600 AND `source_type` = 9;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 48136 AND `ScriptName` = '';
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48136, 0, 0, 0, '', 0, 0, 100, 0, 5000, 8000, 15000, 16000, 0, 11, 9459, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Blight Slime - In Combat - Cast ''Corrosive Ooze'''),
(48136, 0, 1, 0, '', 8, 0, 100, 0, 89756, 0, 0, 0, 0, 11, 88769, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Blight Slime - On Spellhit ''Depleted'' - Cast ''Specimen Collected'' on Invoker');

-- The meter comes with the quest while it is in progress in Hillsbrad (spell_area: applied and removed on every quest status
-- change by Player::SetQuestUpdate, never saved). A relog or leaving the zone gives a fresh, empty bar while the samples
-- already counted stay: as the Wowhead comments of 2012-2015 on 28324 describe ("logout resets the meter to 0").
-- quest_start_status 8 = in progress (TrinityCore convention: the statuses the quest must be in).
DELETE FROM `spell_area` WHERE `spell` = 88375;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(88375, 267, 28324, 0, 0, 0, 0, 0, 2, 1, 8, 0);

-- The anger levels follow the meter (C++, zone_hillsbrad_purgation.cpp): Slime Anger 89783/89784/89785 (force reaction of
-- faction 1179 "Slime", the Blight Slimes' faction through template 2357, to Unfriendly/Unfriendly/Hostile); Levels II and III
-- fall a level when they run out. Their warnings, to the sampler only (boss whispers, broadcast_text 48491-48493).
DELETE FROM `spell_script_names` WHERE `spell_id` IN (88769, 89784, 89785);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(88769, 'spell_hillsbrad_specimen_collected'),
(89784, 'spell_hillsbrad_slime_anger'),
(89785, 'spell_hillsbrad_slime_anger');
DELETE FROM `creature_text` WHERE `CreatureID` = 48136 AND `GroupID` IN (0, 1, 2);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(48136, 0, 0, 'The Blight Slimes are beginning to react negatively towards your prodding.', 42, 0, 100, 0, 0, 0, 48491, 0, 0, 0, 'Blight Slime - Studies in Lethality, Slime Anger Level I'),
(48136, 1, 0, 'The Blight Slimes are getting ANGRY!', 42, 0, 100, 0, 0, 0, 48492, 0, 0, 0, 'Blight Slime - Studies in Lethality, Slime Anger Level II'),
(48136, 2, 0, 'The Blight Slimes want your blood!', 42, 0, 100, 0, 0, 0, 48493, 0, 0, 0, 'Blight Slime - Studies in Lethality, Slime Anger Level III');
