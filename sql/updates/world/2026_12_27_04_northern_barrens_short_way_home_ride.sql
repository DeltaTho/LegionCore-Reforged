-- Northern Barrens: The Short Way Home (29094) - Gyrotilt's lines follow the Silver Bullet X-831's flight, his four missing
-- lines are back, and a rider who leaves the rocket in the air floats down.
-- Legion: Gyrotilt 52204 speaks on fixed timers (10 s .. 345 s) while the rocket 52201 flies its 13 points at 15 yd/s
-- (speed_fly 2.14286, WAYPOINT_START run): the crash at point 13 comes about 214 s after the click, the rocket despawns there and
-- its minion accessory Gyrotilt with it, so his lines at 230-345 s (engine stalled, "Whoa!", "No, no, no...", the detour, the
-- green button) were never heard, and his "back at the Crossroads" came near the crash instead of over the Crossroads (point 7).
-- He also despawned himself after the last timer. The 7.3.5 broadcast texts 51022 51029 51035 51030 were never spoken.
-- Sourced: the lines and their order (BroadcastText 51020-51031, 51035, the wiki's order; MoP 5.4.8 ae392284), the route (Legion's
-- 13 points, unchanged), the credit and explosion at point 13 (Legion's rows 52201 5-7, unchanged).
-- Ours: which point starts which line (the BroadcastText order laid on the route: point 5 "guys back home", 7 over the Crossroads,
-- 8 the stall, 9 the dive, 10 "not part of the travel plan", 11 the climb into the detour, 12 the green button, then "Nothing's
-- working!" and "crash landing" 6 s apart on the 20 s dive, 13 the crash); the first three lines keep Legion's 10 / 30 / 60 s.
-- Ours: a rider who leaves the rocket while 29094 is still incomplete (the leave button of seat 9759) gets
-- People-Ported's 10 s Safe Fall (66002; cast by the rocket, its teleport effect does nothing for this caster:
-- spell_nb_people_ported). At the crash the quest is complete before the rocket despawns, so nothing is cast there. At a
-- logout the passenger is removed during map cleanup, where no aura can be applied: the login set-down below covers it.
-- A logout on the rocket sets the player down at the launch on login (player_nb_silver_bullet, zone_northern_barrens_s11.cpp).
-- Kept from Legion: the countdown, the route, the seats (Gyrotilt in seat 1 as accessory, the player in seat 0), the credit to
-- players within 3 yd at point 13 (MoP's "credit the summoner" does not translate: in Legion the summoner is the parked rocket
-- 52203, Spell::EffectSummonType SUMMON_CATEGORY_VEHICLE), Gyrotilt's first three timers.
-- Legion rows replaced: smart_scripts 52204 ids 3-9 (timers 205-345 s and the despawn after the last; now DATA_SET rows on the
-- same lines 3-8); 52201 id 5's link 6 -> 15 (id 15 tells Gyrotilt the crash, then links to Legion's id 6 explosion and 7 despawn).
-- frFR: every new text carries its BroadcastTextID, whose frFR text the core sends.

DELETE FROM `creature_text` WHERE `CreatureID` = 52204 AND `GroupID` IN (9, 10, 11, 12);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(52204, 9, 0, 'Wait until the guys back home find out about this! This is soooo totally geared out!', 12, 0, 100, 0, 0, 0, 51022, 0, 0, 0, 'Gyrotilt - The Short Way Home'),
(52204, 10, 0, 'Nothing''s working!', 12, 0, 100, 0, 0, 0, 51029, 0, 0, 0, 'Gyrotilt - The Short Way Home'),
(52204, 11, 0, 'I can''t stop it. We''re in for a crash landing!', 12, 0, 100, 0, 0, 0, 51035, 0, 0, 0, 'Gyrotilt - The Short Way Home'),
(52204, 12, 0, 'Oh no, Sputtervalve is going to kill me! Sigh...You''d better find your own transportation from here. I have to pick up the pieces and start the long walk back to camp...', 12, 0, 100, 0, 0, 0, 51030, 0, 0, 0, 'Gyrotilt - The Short Way Home');

DELETE FROM `smart_scripts` WHERE (`source_type` = 0 AND ((`entryorguid` = 52204 AND `id` IN (3, 4, 5, 6, 7, 8, 9, 10)) OR (`entryorguid` = 52201 AND `id` BETWEEN 8 AND 16)))
  OR (`source_type` = 9 AND `entryorguid` IN (5220400, 5220401));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(52204, 0, 3, 0, '', 38, 0, 100, 0, 0, 5, 0, 0, 0, 1, 9, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gyrotilt - On Data Set 0 5 (point 5) - Say Line 9'),
(52204, 0, 4, 0, '', 38, 0, 100, 0, 0, 7, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gyrotilt - On Data Set 0 7 (point 7, over the Crossroads) - Say Line 3'),
(52204, 0, 5, 0, '', 38, 0, 100, 0, 0, 8, 0, 0, 0, 1, 4, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gyrotilt - On Data Set 0 8 (point 8) - Say Line 4'),
(52204, 0, 6, 0, '', 38, 0, 100, 0, 0, 9, 0, 0, 0, 1, 5, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gyrotilt - On Data Set 0 9 (point 9) - Say Line 5'),
(52204, 0, 7, 0, '', 38, 0, 100, 0, 0, 10, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gyrotilt - On Data Set 0 10 (point 10) - Say Line 6'),
(52204, 0, 8, 0, '', 38, 0, 100, 0, 0, 11, 0, 0, 0, 1, 7, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gyrotilt - On Data Set 0 11 (point 11) - Say Line 7'),
(52204, 0, 9, 0, '', 38, 0, 100, 0, 0, 12, 0, 0, 0, 80, 5220400, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gyrotilt - On Data Set 0 12 (point 12) - Run Script'),
(52204, 0, 10, 0, '', 38, 0, 100, 0, 0, 13, 0, 0, 0, 1, 12, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gyrotilt - On Data Set 0 13 (the crash) - Say Line 12'),
(5220400, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 8, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gyrotilt - On Script - Say Line 8'),
(5220400, 9, 1, 0, '', 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gyrotilt - On Script - Say Line 10'),
(5220400, 9, 2, 0, '', 0, 0, 100, 0, 6000, 6000, 0, 0, 0, 1, 11, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Gyrotilt - On Script - Say Line 11'),
(52201, 0, 8, 0, '', 40, 0, 100, 0, 5, 52201, 0, 0, 0, 45, 0, 5, 0, 0, 0, 0, 19, 52204, 10, 0, 0, 0, 0, 0, 0, 'Silver Bullet X-831 - On Waypoint 5 Reached - Set Data 0 5 (Gyrotilt)'),
(52201, 0, 9, 0, '', 40, 0, 100, 0, 7, 52201, 0, 0, 0, 45, 0, 7, 0, 0, 0, 0, 19, 52204, 10, 0, 0, 0, 0, 0, 0, 'Silver Bullet X-831 - On Waypoint 7 Reached - Set Data 0 7 (Gyrotilt)'),
(52201, 0, 10, 0, '', 40, 0, 100, 0, 8, 52201, 0, 0, 0, 45, 0, 8, 0, 0, 0, 0, 19, 52204, 10, 0, 0, 0, 0, 0, 0, 'Silver Bullet X-831 - On Waypoint 8 Reached - Set Data 0 8 (Gyrotilt)'),
(52201, 0, 11, 0, '', 40, 0, 100, 0, 9, 52201, 0, 0, 0, 45, 0, 9, 0, 0, 0, 0, 19, 52204, 10, 0, 0, 0, 0, 0, 0, 'Silver Bullet X-831 - On Waypoint 9 Reached - Set Data 0 9 (Gyrotilt)'),
(52201, 0, 12, 0, '', 40, 0, 100, 0, 10, 52201, 0, 0, 0, 45, 0, 10, 0, 0, 0, 0, 19, 52204, 10, 0, 0, 0, 0, 0, 0, 'Silver Bullet X-831 - On Waypoint 10 Reached - Set Data 0 10 (Gyrotilt)'),
(52201, 0, 13, 0, '', 40, 0, 100, 0, 11, 52201, 0, 0, 0, 45, 0, 11, 0, 0, 0, 0, 19, 52204, 10, 0, 0, 0, 0, 0, 0, 'Silver Bullet X-831 - On Waypoint 11 Reached - Set Data 0 11 (Gyrotilt)'),
(52201, 0, 14, 0, '', 40, 0, 100, 0, 12, 52201, 0, 0, 0, 45, 0, 12, 0, 0, 0, 0, 19, 52204, 10, 0, 0, 0, 0, 0, 0, 'Silver Bullet X-831 - On Waypoint 12 Reached - Set Data 0 12 (Gyrotilt)'),
(52201, 0, 15, 6, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 0, 13, 0, 0, 0, 0, 19, 52204, 10, 0, 0, 0, 0, 0, 0, 'Silver Bullet X-831 - Linked (point 13, after the credit) - Set Data 0 13 (Gyrotilt)'),
(52201, 0, 16, 0, '', 28, 0, 100, 0, 0, 0, 0, 0, 0, 11, 66002, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Silver Bullet X-831 - On Passenger Removed (29094 incomplete) - Cast People-Ported (Safe Fall)');
-- Legion's point 13 row: credit, then Gyrotilt's crash line (id 15), then Legion's explosion (6) and despawn (7).
UPDATE `smart_scripts` SET `link` = 15 WHERE `entryorguid` = 52201 AND `source_type` = 0 AND `id` = 5 AND `event_type` = 40;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 17 AND `SourceEntry` = 52201 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 17, 52201, 0, 0, 9, 0, 29094, 0, 0, 0, 0, '', 'Silver Bullet X-831 - Safe Fall only for a rider who leaves with The Short Way Home still incomplete');
