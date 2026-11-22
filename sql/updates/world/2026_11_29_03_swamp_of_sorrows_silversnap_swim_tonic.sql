-- Swamp of Sorrows, Maliciously Delicious 27587: the Silversnap Swim Tonic works under water, and Trade Baron Silversnap hands
-- out more. Ships with the C++ commit (spell_bogpaddle_silversnap_swim_tonic in zone_swamp_of_sorrows_bogpaddle.cpp).
--
-- What was wrong in Legion [V world_legion, 7.3.5 DB2]:
-- - The tonic (item 62795, spell 88026) is a bare marker aura (DUMMY, zone 8 only); its effects are in 88416 (run speed +60 %,
--   water breathing, linked 88008: swim speed, underwater walking 315, walking animations), which nothing applies: no
--   spell_area, no spell_linked_spell, no script. Drinking it did nothing.
-- - Silversnap 45786 had gossip_menu_id 0 (quests only, "Greetings, $N"): his menu 12103 (BT 46353 "On behalf of the
--   illustrious and always-neutral Steamwheedle Cartel, welcome to Bogpaddle!") and its two options (BT 47576 "Gimme some more
--   of that swim tonic!") existed but nothing showed or answered them.
-- What the player sees now: Silversnap's own greeting; after taking Maliciously Delicious "Gimme some more of that swim tonic!"
--   gives one tonic per click (option 0 while the quest is in the log, option 1 once it is rewarded: one line at a time); the
--   tonic makes him breathe and walk on the sea floor, faster, in the Swamp of Sorrows (event brief, dossier A section 3).
-- Sourced: TDB 12.1.0 and 4.4.2 creature_template_gossip (45786, 12103) and both TDBs' two options of menu 12103; the tonic's
--   effects and zone limit (comments 27587 2010-12-01 [+8], 2010-11-27 [+5], 2011-03-23 [+7]); more tonics again and again,
--   also after the quest (2012-04-29 [+2], 62795 2010-11-28 reply, 2011-02-10 [+6]); 88417 'Create Silversnap Swim Tonic'
--   (CREATE_ITEM 62795 on its target; Spell::DoCreateItem gives it to the target player).
-- Ours: the split of the two identical options by quest state (both TDBs have two, their split is unknown; Legion's rows are
--   kept, only conditioned), the SmartAI, the aura script's mechanism.
-- Legion rows overwritten (reason): creature_template 45786 gossip_menu_id 0 -> 12103 (the sourced menu), AIName '' ->
--   'SmartAI'. Nothing deleted (no smart_scripts, conditions 15 / 22 or spell_script_names existed for these ids). Legion's option
--   text "Give me another tonic!" stays: the client shows BT 47576 (Player::PrepareGossipMenu takes the broadcast text).
-- Ported-From: MoP 5.4.8 c0ed1b16 "Scripts/SwampOfSorrows: Let the Silversnap Swim Tonic walk the player on the sea floor, and
--   Silversnap hand out more".
-- Idempotent: absolute UPDATEs, DELETE + INSERT.

UPDATE `creature_template` SET `gossip_menu_id` = 12103, `AIName` = 'SmartAI', `ScriptName` = '' WHERE `entry` = 45786;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 12103;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12103, 0, 0, 0,  9, 0, 27587, 0, 0, 0, 0, '', 'Trade Baron Silversnap - swim tonic option 0 while Maliciously Delicious is taken'),
(15, 12103, 0, 0, 1, 28, 0, 27587, 0, 0, 0, 0, '', 'Trade Baron Silversnap - swim tonic option 0 while Maliciously Delicious is complete'),
(15, 12103, 1, 0, 0,  8, 0, 27587, 0, 0, 0, 0, '', 'Trade Baron Silversnap - swim tonic option 1 once Maliciously Delicious is rewarded');

-- The same gates on the SmartAI rows: Legion runs a creature's gossip-select AI before it checks the option was shown
-- (WorldSession::HandleGossipSelectOption), so a hidden option could still be answered.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 45786 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 45786, 0, 0,  9, 0, 27587, 0, 0, 0, 0, '', 'Trade Baron Silversnap - SmartAI 0 (tonic, option 0) while Maliciously Delicious is taken'),
(22, 1, 45786, 0, 1, 28, 0, 27587, 0, 0, 0, 0, '', 'Trade Baron Silversnap - SmartAI 0 (tonic, option 0) while Maliciously Delicious is complete'),
(22, 3, 45786, 0, 0,  8, 0, 27587, 0, 0, 0, 0, '', 'Trade Baron Silversnap - SmartAI 2 (tonic, option 1) once Maliciously Delicious is rewarded');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 45786 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45786, 0, 0, 1, '', 62, 0, 100, 0, 12103, 0, 0, 0, 0, 11, 88417, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Trade Baron Silversnap - On Gossip Option 0 Selected - Cast Create Silversnap Swim Tonic on Invoker (triggered)'),
(45786, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Trade Baron Silversnap - Linked - Close Gossip'),
(45786, 0, 2, 3, '', 62, 0, 100, 0, 12103, 1, 0, 0, 0, 11, 88417, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Trade Baron Silversnap - On Gossip Option 1 Selected - Cast Create Silversnap Swim Tonic on Invoker (triggered)'),
(45786, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Trade Baron Silversnap - Linked - Close Gossip');

DELETE FROM `spell_script_names` WHERE `spell_id` = 88026 AND `ScriptName` = 'spell_bogpaddle_silversnap_swim_tonic';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(88026, 'spell_bogpaddle_silversnap_swim_tonic');
