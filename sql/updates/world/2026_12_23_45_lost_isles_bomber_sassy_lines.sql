-- The Lost Isles (25023 Old Friends): Sassy (38869, the summoned bomber's pilot in seat 0) speaks on the flight.
-- npc_flying_bomber sends groups 0 and 1 from its seat-0 passenger at waypoints 1 and 3; 38869 had no creature_text, so
-- the flight was silent. Group 0 is TDB 12.1's row (BroadcastText 38874); group 1 is her 7.3.5 flight line 38943.
DELETE FROM `creature_text` WHERE `CreatureID` = 38869 AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`) VALUES
(38869,0,0,'Hang on, $n! We have to get out of here, NOW!',14,0,100,0,0,0,38874),
(38869,1,0,'OH MY GOSH! BEHIND YOU!!!',14,0,100,0,0,0,38943);
