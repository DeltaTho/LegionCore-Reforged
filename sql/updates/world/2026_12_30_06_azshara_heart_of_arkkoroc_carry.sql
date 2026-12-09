-- Azshara, Still Beating Heart (14487) and Shore Leave (24449): the Heart of Arkkoroc is carried on the player's back
-- while it is in his bags in Azshara, from the loot at the statue to the hand-in to Captain Tork, and again from
-- accepting Shore Leave to the hand-in to Uncle Bedlam. Needs the worldserver with spell_azshara_heart_of_arkkoroc,
-- npc_azshara_heart_of_arkkoroc and player_azshara_heart_carry (zone_azshara.cpp).
-- Before: item 49642's spell 69437 (SET_VEHICLE_ID 557, one seat 6527) is item spell trigger 7 (on pickup), which the
-- core never casts, and nothing ever sat in the seat: no Heart was to be seen.
-- 36854 keeps Legion's template (unit_flags 0 as in TDB 4.4.2 and 12.1; the template is used by nothing else): the
-- script makes the Heart it seats not selectable. Seat 6527 has PASSENGER_NOT_SELECTABLE, but the core sets the flag
-- only for seats that also hide their passenger (VehicleJoinEvent::Execute).
DELETE FROM `spell_script_names` WHERE `spell_id` = 69437 AND `ScriptName` = 'spell_azshara_heart_of_arkkoroc';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(69437, 'spell_azshara_heart_of_arkkoroc');

UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_heart_of_arkkoroc' WHERE `entry` = 36854;
