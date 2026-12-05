-- Northern Barrens, Mutiny, Mon! (14063): Tony Two-Tusk and his crew take the Maiden's Dagger from Alicia Cuthbert
-- (zone_northern_barrens_s10.cpp: npc_nb_tony_two_tusk, npc_nb_alicia_cuthbert, npc_nb_southsea_mutineer).
-- Legion's start stays: the horn 46838 / 66204 (spell focus 1617, refused while a Tony stands within 50 yd: the lock),
-- event 21888 summoning Tony's copy on the deck for 240 s, the credit spell 66226 (25 yd area KILL_CREDIT2 34782), Tony's
-- way below decks (smart waypoints 34749, now walked by the script) and the texts Legion has.
-- What changes: Alicia is no longer standing (and killable for the credit) on the ship before the horn: Tony's copy brings
-- her into her cabin; he and four mutineers fight the deck pirates, he goes below, duels her, and the credit comes when she
-- falls; if he dies, the quest fails for the players with it near him. Before, Tony walked straight down and stood by while
-- the static Alicia, switched to faction 14 for good on the first horn, fought the player alone.
-- Sourced: BT 35072-35085 and the lines' order (wiki; beta comment [+24]; comments 2011-03-29 [+4], 2012-01-14 [+4]); Alicia
-- only with the horn (2012-01-14 [+4], 2011-03-29 reply [+2]); neither TDB spawns 34782 or 34790 (event summons); the fail
-- when Tony dies (2011-03-29 [+4]). Ours: see the script's header (spots, timings, balance, fail range).

UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_nb_tony_two_tusk' WHERE `entry`=34749;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34749 AND `source_type`=0 AND `id` BETWEEN 0 AND 8;
DELETE FROM `smart_scripts` WHERE `entryorguid`=3474900 AND `source_type`=9 AND `id` IN (0,1);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_nb_alicia_cuthbert' WHERE `entry`=34782;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34782 AND `source_type`=0 AND `id` BETWEEN 0 AND 2;
UPDATE `creature_template` SET `ScriptName`='npc_nb_southsea_mutineer' WHERE `entry`=34790;

-- Legion's static Alicia in the cabin (the event's summon takes her place at the same spot)
DELETE FROM `creature` WHERE `guid`=201141 AND `id`=34782;

DELETE FROM `creature_text` WHERE `CreatureID`=34749 AND `GroupID` BETWEEN 4 AND 7;
DELETE FROM `creature_text` WHERE `CreatureID`=34782 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(34749,4,0,'Mutiny!',41,0,100,0,0,0,35074,0,0,0,'Tony Two-Tusk - Mutiny, Mon!, the horn (boss emote)'),
(34749,5,0,'Help me out here, mon!',12,0,100,0,0,0,35082,0,0,0,'Tony Two-Tusk - Mutiny, Mon!, hurt in the fight'),
(34749,6,0,'I''m countin'' on it!',12,0,100,0,0,0,35083,0,0,0,'Tony Two-Tusk - Mutiny, Mon!, Alicia fallen'),
(34749,7,0,'You tell Dizzywig that I''m open to negotiations....',12,0,100,0,0,0,35085,0,0,0,'Tony Two-Tusk - Mutiny, Mon!, the end'),
(34782,2,0,'Another mutiny put to rest. Now get this blood off my decks!',12,0,100,396,0,0,35079,0,0,0,'Alicia Cuthbert - Mutiny, Mon!, Tony fallen');
