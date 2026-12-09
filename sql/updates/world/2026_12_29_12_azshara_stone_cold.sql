-- Azshara, 14165 Stone Cold: the carried Mountainfoot Miner is scripted (lands WITH the C++ of the event brief in
-- dossier A2-mountainfoot-and-kalec-crossing, section 3; never without it: the rows deleted here are the only pickup
-- and delivery until the scripts exist). After 2026_12_29_11.
--
-- What the player sees: clicking a stone miner puts him, still stone, on the player's back. Mounting, clicking the
-- "Lugging a Goblin" buff off, shifting into an animal or flight form, boarding a vehicle, dying, logging out or
-- abandoning the quest drops him: he says "Oops." and is gone a moment later (back in the mine after his respawn
-- time); another one has to be fetched. Within 10 yd of Horzak the carrier's own miner is set down and the carrier
-- is credited. Before: the miner turned to flesh when picked up, a dropped one stood where it fell for ever (flesh,
-- clickable), and at Horzak every Stone Cold player within 5 yd of any miner was credited.
--
-- Sourced: Wowhead 2010-11-23 [+50] (mount -> the goblin falls off and shatters, "Oops"), 2014-05-13 [+1] (removing
-- the buff shatters him); broadcast text 36768 "Oops."; 7.3.5 DB2: 67032 Lugging a Goblin (kit 464, periodic 83023
-- "Shapeshift Check" every 2 s, a script effect), 69621 Goblin Shatter Cue (dummy on a nearby entry, visual 98).
-- Ours (as on MoP): the look of the shatter and the shapeshift rule (the forms 67032 cannot be cast in).
-- Idempotent: DELETE + INSERT; absolute UPDATE.
DELETE FROM `spell_script_names` WHERE `spell_id` IN (67032, 83023, 67362) AND `ScriptName` IN ('spell_azshara_lugging_a_goblin', 'spell_azshara_lugging_pickup', 'spell_azshara_lugging_shapeshift_check', 'spell_azshara_refleshification');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(67032,'spell_azshara_lugging_a_goblin'),
(67032,'spell_azshara_lugging_pickup'),
(83023,'spell_azshara_lugging_shapeshift_check'),
(67362,'spell_azshara_refleshification');

-- 69621 Goblin Shatter Cue: TARGET_UNIT_NEARBY_ENTRY (38), which takes its entry from conditions.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69621;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,69621,0,0,31,0,3,35257,0,0,0,'','Goblin Shatter Cue - on a Mountainfoot Miner');

DELETE FROM `creature_text` WHERE `CreatureID` = 35257 AND `GroupID` = 1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(35257,1,0,'Oops.',12,0,100,0,0,0,36768,0,0,0,'Mountainfoot Miner - dropped by its carrier (14165)');

-- UWOW's pickup and delivery, replaced by the scripts:
--   35257/0   on spellclick -> timed list 3525700 (take the stone aura off, cast Ride Vehicle on the clicker): it also
--             ran when the click's own cast had failed (mounted, shapeshifted), leaving a flesh miner;
--   3525700   the two list rows;
--   35257/6-8 on SET_DATA 0/1 (sent by Horzak every 1-3 s to miners within 6 yd): quest event 14165 for, and 67032
--             off, every player within 5 yd; despawn;
--   35091/0   Horzak's SET_DATA ping, his only row (so his AIName goes back to '' as in both TDBs).
-- Rows 1-5 and 9-11 (Refleshification) stay.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35257 AND `source_type` = 0 AND `id` IN (0, 6, 7, 8);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3525700 AND `source_type` = 9;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35091 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 45;
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 35091;
