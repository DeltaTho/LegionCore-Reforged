-- Searing Gorge, Spider Rider 27959 / Cranky Little Dwarfs 27983: Lunk takes a Glassweb Spider or Dark Iron Steamsmith the player
-- has weakened to half health: he yells, runs to it, lies on the spider while it walks a few yards (credit, venom on his tummy
-- to click for 2 Glassweb Venom) or sits on the steamsmith, who falls asleep with a line (credit, the dwarf's pickpocket loot,
-- and the Smithing Tuyere for Recon Essentials) (C++ npc_sg_lunk_adventurer, same commit).
-- Sourced: the credit spells and entries (DB2 88154 / 88320, quest_objectives 47279 / 47381), the lines (BT 47405-47416,
-- 47525-47530, 47498-47514), the comments and screenshots of the MoP dossier (ride, sit, venom click, exactly 14 venom).
-- Ours (MoP 619dcff3): the ride pose and timings, the sleep, the mail on full bags, the Tuyere for the group, VehicleId 0.
-- Legion rows overwritten: creature_template 47281 / 47333 ScriptName npc_sg_lunk_follower -> npc_sg_lunk_adventurer (the
-- follower with the ride / sit); 5840 VehicleId 1262 -> 0: the seat served only the old sit, and Legion's Vehicle constructor
-- gives every steamsmith a spellclick gear cursor that does nothing (no npc_spellclick_spells row) and the vehicle immunities,
-- while the sniffed npcflag 0 shows retail had no cursor. New: creature_text 47281 g11-13, 47333 g11, 5840 g10 (Legion's own
-- rows stay: they hold these lines one per group, mixed or as timer chatter). Idempotent.

UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_sg_lunk_adventurer' WHERE `entry` IN (47281,47333);

UPDATE `creature_template` SET `VehicleId`=0 WHERE `entry`=5840;

DELETE FROM `creature_text` WHERE `CreatureID`=47281 AND `GroupID` IN (11,12,13);
DELETE FROM `creature_text` WHERE `CreatureID`=47333 AND `GroupID`=11;
DELETE FROM `creature_text` WHERE `CreatureID`=5840 AND `GroupID`=10;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(47281,11,0,'Lunk will ride you now!',14,0,100,0,0,0,47409,0,0,0,'Lunk - spider ride'),
(47281,11,1,'Look out spider!  Here come Lunk!',14,0,100,0,0,0,47405,0,0,0,'Lunk - spider ride'),
(47281,11,2,'Lunk ride spider now!',14,0,100,0,0,0,47406,0,0,0,'Lunk - spider ride'),
(47281,11,3,'You hold still, spider!',14,0,100,0,0,0,47408,0,0,0,'Lunk - spider ride'),
(47281,11,4,'Spider tummy time!',14,0,100,0,0,0,47407,0,0,0,'Lunk - spider ride'),
(47281,12,0,'Spider left some venom on Lunk''s tummy.  You want?',12,0,100,0,0,0,47414,0,0,0,'Lunk - venom'),
(47281,12,1,'I got some venom for you.',12,0,100,0,0,0,47411,0,0,0,'Lunk - venom'),
(47281,12,2,'Lunk got you some venom with his tummy.',12,0,100,0,0,0,47412,0,0,0,'Lunk - venom'),
(47281,12,3,'See?  No kill spider for venom.  Just ride.',12,0,100,0,0,0,47413,0,0,0,'Lunk - venom'),
(47281,12,4,'Here, I got you this.',12,0,100,0,0,0,47415,0,0,0,'Lunk - venom'),
(47281,12,5,'Here, you can scrape venom off Lunk''s tummy.',12,0,100,0,0,0,47416,0,0,0,'Lunk - venom'),
(47281,13,0,'Ha ha ha!',14,0,100,0,0,0,47410,0,0,0,'Lunk - on the spider'),
(47333,11,0,'Here, I stealed this from little dwarf.',12,0,100,0,0,0,47525,0,0,0,'Lunk - the dwarf''s things'),
(47333,11,1,'He will be sleepy for a while.  Lunk know.  Lunk do before.',12,0,100,0,0,0,47526,0,0,0,'Lunk - the dwarf''s things'),
(47333,11,2,'Here, you can have dwarf''s things.',12,0,100,0,0,0,47527,0,0,0,'Lunk - the dwarf''s things'),
(47333,11,3,'You take dwarf''s things.  No need to kill.',12,0,100,0,0,0,47528,0,0,0,'Lunk - the dwarf''s things'),
(47333,11,4,'Sitting easier than killing.',12,0,100,0,0,0,47529,0,0,0,'Lunk - the dwarf''s things'),
(47333,11,5,'Here you go.',12,0,100,0,0,0,47530,0,0,0,'Lunk - the dwarf''s things'),
(5840,10,0,'This is... worse... than death...',12,0,100,0,0,0,47498,0,0,0,'Dark Iron Steamsmith - Lunk sits on him'),
(5840,10,1,'Ugh!  Why are you WET!?',12,0,100,0,0,0,47499,0,0,0,'Dark Iron Steamsmith - Lunk sits on him'),
(5840,10,2,'Light... fading... dying?  No, just sleeping...',12,0,100,0,0,0,47501,0,0,0,'Dark Iron Steamsmith - Lunk sits on him'),
(5840,10,3,'Where... did... he... come from...',12,0,100,0,0,0,47506,0,0,0,'Dark Iron Steamsmith - Lunk sits on him'),
(5840,10,4,'But... but...',12,0,100,0,0,0,47509,0,0,0,'Dark Iron Steamsmith - Lunk sits on him'),
(5840,10,5,'That''s... one... giant... keester...',12,0,100,0,0,0,47510,0,0,0,'Dark Iron Steamsmith - Lunk sits on him'),
(5840,10,6,'Why did it have to be... a smelly ogre...',12,0,100,0,0,0,47512,0,0,0,'Dark Iron Steamsmith - Lunk sits on him'),
(5840,10,7,'I can''t feel my legs...',12,0,100,0,0,0,47514,0,0,0,'Dark Iron Steamsmith - Lunk sits on him');
