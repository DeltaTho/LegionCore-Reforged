-- Gilneas City: Krennan calls for help from his tree and Crowley shouts during the Sacrifices ride
-- The sniffed lines sat in creature_text group 3, which no script uses: npc_greymane_horse makes Krennan 35753 say group 0
-- (SAY_NPC_KRENNAN_ARANAS_TREE), npc_crowley_horse makes Crowley 35230 say group 0 (SAY_CROWLEY_HORSE_1, waypoint 4) and
-- group 1 (SAY_CROWLEY_HORSE_2, waypoints 11 and 16). One 35230 row held the German text of 35497 as an enUS row: removed
-- (the client localises by BroadcastTextID). Group 1 gets the two other yells the script names, BroadcastText 35495/35496
-- (7.3.5 hotfixes broadcast_text, sounds 19503/19504), beside the sniffed 35497.
DELETE FROM `creature_text` WHERE `CreatureID`=35230 AND `GroupID`=3 AND `ID`=0 AND `BroadcastTextID`=35497 AND `Text`='Ihr kriegt uns nie, ihr verfluchten Bastarde!';
UPDATE `creature_text` SET `GroupID`=0 WHERE `CreatureID`=35230 AND `GroupID`=3 AND `ID`=0 AND `BroadcastTextID`=35498;
UPDATE `creature_text` SET `GroupID`=1 WHERE `CreatureID`=35230 AND `GroupID`=3 AND `ID`=0 AND `BroadcastTextID`=35497;
UPDATE `creature_text` SET `GroupID`=0 WHERE `CreatureID`=35753 AND `GroupID`=3 AND `ID`=0 AND `BroadcastTextID`=46756;
DELETE FROM `creature_text` WHERE `CreatureID`=35230 AND `GroupID`=1 AND `ID` IN (1,2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(35230,1,1,'Come and get us, you motherless beasts!',14,0,100,0,0,19503,35495,0,0,0,'Lord Darius Crowley - Sacrifices ride'),
(35230,1,2,'Over here, you fleabags!',14,0,100,0,0,19504,35496,0,0,0,'Lord Darius Crowley - Sacrifices ride');
