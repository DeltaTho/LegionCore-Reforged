-- Northern Barrens, Gazlowe's Fortune (14050): Baron Longshore's ambush when the treasure is dug up at the Curious Pirate
-- Landmark 195206 (zone_northern_barrens_s9.cpp: go_northern_barrens_curious_pirate_landmark).
-- What the player sees: opening the chest with the quest in progress brings Baron Longshore and a Southsea Cutthroat running in
-- from 23 yd; the Baron yells "Hold it, <race>! I promised told ye where the treasure is, but never promised ye could keep it!"
-- (BT 35060, emote 5) and both attack the digger; running off, they vanish 15 s after leaving the fight.
-- Sourced: Wowhead 14050 beta comment [+12], comments 2010-11-30 [+6], 2011-03-08 [+3], 2011-08-06, 2014-07-31 [+1], the wiki,
-- BT 35060. Legion's ambush copies 346700 / 338300 (templates, spots, the yell) are kept.
-- Removes Legion's smart_scripts 195206 source 1 ids 0-1 (summons on GOSSIP_HELLO with NOT_REPEATABLE, never reset on a
-- gameobject: one ambush per server start, quest or not, on the click), 338300 id 0 and 346700 ids 0-1 (attack / yell at any
-- player within 30 yd on spawn: the script now picks the digger). Overwrites 195206's AIName and ScriptName, and 346700/0's
-- emote (0 -> 5, the BT's). Keeps 338300's kill credit 34779 (Southsea Freebooters 887) and both copies' AIName.

UPDATE `gameobject_template` SET `AIName` = '', `ScriptName` = 'go_northern_barrens_curious_pirate_landmark' WHERE `entry` = 195206;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 195206 AND `source_type` = 1 AND `id` IN (0, 1);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 338300 AND `source_type` = 0 AND `id` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 346700 AND `source_type` = 0 AND `id` IN (0, 1);
UPDATE `creature_text` SET `Emote` = 5 WHERE `CreatureID` = 346700 AND `GroupID` = 0 AND `ID` = 0;
