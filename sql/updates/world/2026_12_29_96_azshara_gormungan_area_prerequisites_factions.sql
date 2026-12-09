-- Azshara B6 draft 96 (Legion only): prerequisites, a sniffed reward text, the Pathfinder shot, TDB factions and speeds.
-- C9: Befriending Giants after Mysterious Azsharite and A Gigantic Snack (warcraft.wiki.gg "previous"; the quest text uses the azsharite brought).
UPDATE `quest_template_addon` SET `PrevQuestID` = 14370 WHERE `ID` = 14377 AND `PrevQuestID` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 14377;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14377,0,0,8,0,14371,0,0,0,0,'','Befriending Giants - after A Gigantic Snack');
-- T2: Amberwind's Journal reward text, both TDB dumps (build 32305).
UPDATE `quest_offer_reward` SET `RewardText` = 'Amberwind was making use of an Arcane Construct? Hah! How delightfully inexperienced. It''s like watching children play with firearms.$B$BLet''s take a look at that journal, $n. Hold it up to the scrying stone... keep it still ...$B$B<A green beam of light scans across the text of the book as you hold it against the orb.>' WHERE `ID` = 14428;
-- TDB 12.1 = TDB 4.4.2 = MoP: the Ruined Reaches gnomes are faction 210 (Legion 14 is hostile to both sides).
UPDATE `creature_template` SET `faction` = 210 WHERE `entry` IN (36384, 36385, 36407) AND `faction` = 14;
-- Speeds, both TDBs (Legion carried the UWOW base value 1).
UPDATE `creature_template` SET `speed_walk` = 0.666668 WHERE `entry` = 36618;
UPDATE `creature_template` SET `speed_walk` = 1.4, `speed_run` = 1.42857 WHERE `entry` = 36304;
UPDATE `creature_template` SET `speed_walk` = 1.2, `speed_run` = 1.42857 WHERE `entry` = 36297;
