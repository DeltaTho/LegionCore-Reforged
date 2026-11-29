-- Echo Isles: Young and Vicious 24626. Taking it from Kijara, the player gets his own Swiftclaw running laps round her island; the
-- Raptor Rope seats him on it, he steers it to the raptor pens, Notera or Kortin's pen credits him and sets him down; riding onto the
-- Durotar coast throws him off (zone_echo_isles_rides.cpp: npc_echo_isles_swiftclaw, npc_echo_isles_kijara, player_echo_isles_rides).
-- What was wrong in Legion: the only Swiftclaw was the static 37989, one for the whole server, standing still; its SmartAI seated the
-- roper (Ride Vehicle Hardcoded) and credited the capture, and eight Echo Isles Quest Bunnies 38003 pulsed a data every 5 s to a 37989
-- within 10 yd, which credited the return to the closest player and despawned it (respawn 120 s): one player at a time, nothing ran.
-- Sourced: the running raptor, the steering, the pen dismount and the coast throw-off (Wowhead 24626 and npc 38002 comments, quoted
-- in the script); 70898 / SummonProperties 492 (personal), 48678 and the objectives' credits 37989 / 38002 (7.3.5 DB2, Legion's
-- quest_objectives 266030 / 266031). The Raptor Rope 70927 in 7.3.5 hits every unit within 15 yd (effect 0: caster destination,
-- area entry) where MoP's had an explicit target: the condition below keeps it on Swiftclaw 38002 (MoP's condition 17 would fail).
-- Ours: the static 37989 is hidden from players while 24626 is in their log, so a player on the quest sees only his own Swiftclaw
-- (Generic Quest Invisibility 2, type 8, on 37989; its detection 49417 in Bloodtalon Shore 4863 while 24626 is not taken or after it is
-- rewarded). mop_world had these two 49417 rows but put 49414 (type 7, which 49417 does not detect) on 37989, so there the static
-- raptor was hidden from everybody; here the pair matches. Racemask 0 (mop: 128) so non-trolls on the quest are treated alike.
-- Legion rows removed: smart_scripts 37989 ids 0-3 (the static ride and return credit, replaced by the script) and 38003 id 0 (the
-- 5 s data pulse to 37989, which only fed 37989's ids 2-3); 37989 AIName 'SmartAI' -> '' (no rows left; VehicleId 349 stays, it is
-- scenery now). 38003 keeps AIName SmartAI (a bunny with no rows does nothing; other sections may give it rows). The 38003 delete
-- names the row by its event, action and target so that it cannot hit a different row with the same id. Also removed: Legion's
-- npc_spellclick_spells (38002, 46598) (UWOW's; neither TDB nor mop has it). Dead until now because nothing spawned 38002, it would
-- let a click seat the player in seat 0 (7346: no steering, no exit) of his own Swiftclaw; the Raptor Rope is the way on.
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_echo_isles_kijara' WHERE `entry` = 37969;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_echo_isles_swiftclaw' WHERE `entry` = 38002;
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 37989;

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 38002 AND `spell_id` = 46598;

DELETE FROM `smart_scripts` WHERE `entryorguid` = 37989 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38003 AND `source_type` = 0 AND `id` = 0 AND `event_type` = 60 AND `action_type` = 45 AND `target_type` = 19 AND `target_param1` = 37989;

UPDATE `creature_template_addon` SET `auras` = '49415' WHERE `entry` = 37989;

DELETE FROM `spell_area` WHERE `spell` = 49417 AND `area` = 4863;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(49417, 4863, 0, 24626, 0, 0, 0, 0, 2, 1, 0, 1),
(49417, 4863, 24626, 0, 0, 0, 0, 0, 2, 1, 64, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 70927;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 70927, 0, 0, 31, 0, 3, 38002, 0, 0, 0, '', 'Raptor Rope (effect 0) hits only Swiftclaw 38002');
