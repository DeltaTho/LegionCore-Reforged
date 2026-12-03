-- The Lost Isles (25023 Old Friends): Sassy's flight lines after the first two, among them "Get in the back seat...", at
-- which npc_flying_bomber now moves the player from the rope ladder into the back seat and takes the ladder away.
-- Sassy (38869, seat 0 of the summoned bomber 38918) had groups 0/1 only (2026_12_23_45). Groups 2-6 are her five other
-- 7.3.5 flight lines (BroadcastText 38955 38958 38970 38973 38992; MoP's 38928 groups 3-7 carry the same texts); the
-- waypoints that speak them (8, 11, 15, 19, 23) are MoP's placement. BroadcastTextID set: the client localizes them.
DELETE FROM `creature_text` WHERE `CreatureID` = 38869 AND `GroupID` IN (2,3,4,5,6);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`comment`) VALUES
(38869,2,0,'WE''RE ON FIRE!',14,0,100,0,0,0,38955,'Sassy Hardwrench - Old Friends flight, waypoint 8'),
(38869,3,0,'YEEEEEEEEEEE HAAAAAAAAAAAA!!!',14,0,100,0,0,0,38958,'Sassy Hardwrench - Old Friends flight, waypoint 11'),
(38869,4,0,'We''re coming up on the Town-In-A-Box now...',14,0,100,0,0,0,38970,'Sassy Hardwrench - Old Friends flight, waypoint 15'),
(38869,5,0,'Get in the back seat. We''re getting out of here. I know where our old friends, the orcs, are!',14,0,100,0,0,0,38973,'Sassy Hardwrench - Old Friends flight, waypoint 19 (back seat)'),
(38869,6,0,'First Kezan and now here. We are toast if we don''t find a way off of this island soon!',14,0,100,0,0,0,38992,'Sassy Hardwrench - Old Friends flight, waypoint 23');
