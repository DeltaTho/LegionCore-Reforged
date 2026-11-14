-- Silverpine Forest and the Ruins of Gilneas: the quest chain from To Forsaken Forward Command to Cities in Dust
-- Ported from MoP 986_26 (2026_10_27_40, "Restore the Silverpine quest chain after the Sepulcher"); prerequisites as in the
-- retail and Cataclysm Classic world databases and warcraft.wiki.gg.
-- Legion reads the chain as TrinityCore did (Player::SatisfyQuestPreviousQuest, QuestData.cpp:1123-1147): a quest is
-- available once ANY of its previous quests (its own PrevQuestID, plus every quest whose NextQuestID points to it) is
-- rewarded, and when that previous quest has a negative ExclusiveGroup every quest of the group must be rewarded. So
-- "PrevQuestID=X, NextQuestID=N, ExclusiveGroup=-G" on several quests still means "all of them are needed for N", as on MoP.
-- What players saw before: Losing Ground, The F.C.D., On Whose Orders?, Resistance is Futile, The Great Escape, Rise, Godfrey,
-- Unyielding Servitors, Practical Vengeance, A Wolf in Bear's Clothing, Taking the Battlefront, Of No Consequence, Lessons in
-- Fear, Pyrewood's Fall and Cities in Dust had no prerequisite at all, Break in Communications: Dreadwatch Outpost needed only
-- one of Losing Ground and The F.C.D., and The Great Escape needed nothing.
-- The wrong quest givers MoP removed (45525/27438, 45617/27484, 45752/27512, 45617/27513, 45474/27423, 2215/27746) do not
-- exist in Legion: nothing to delete.

INSERT IGNORE INTO `quest_template_addon` (`ID`) VALUES
(27423),(27472),(27475),(27483),(27510),(27542),(27547);

-- Scope C (Ruins of Gilneas and the Forsaken Front)
-- In Time, All Will Be Revealed, Losing Ground and The F.C.D. all need To Forsaken Forward Command, and all three are needed
-- for Break in Communications: Dreadwatch Outpost (Legion: 27333 0/27349/0, 27342 27290/0/0, 27345 0/27349/0, 27349 prev 27345)
UPDATE `quest_template_addon` SET `PrevQuestID`=27290, `NextQuestID`=27349, `ExclusiveGroup`=-27333 WHERE `ID` IN (27333,27342,27345);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=27349;
-- On Whose Orders? needs Break in Communications: Rutsak's Guard (wiki) (Legion: prev 0)
UPDATE `quest_template_addon` SET `PrevQuestID`=27350 WHERE `ID`=27364;
-- A Man Named Godfrey and Resistance is Futile both need Fall Back! and are both needed for The Great Escape
UPDATE `quest_template_addon` SET `PrevQuestID`=27405, `NextQuestID`=27438, `ExclusiveGroup`=-27406 WHERE `ID` IN (27406,27423);
-- The Forsaken Front
UPDATE `quest_template_addon` SET `PrevQuestID`=0, `NextQuestID`=27472 WHERE `ID`=27438;
UPDATE `quest_template_addon` SET `PrevQuestID`=27438 WHERE `ID`=27472;

-- Scope D (Ambermill): Breaking the Barrier and Unyielding Servitors both need Rise, Godfrey and are both needed for Dalar
-- Dawnweaver; Relios the Relic Keeper and Practical Vengeance are both needed for Only One May Enter
UPDATE `quest_template_addon` SET `PrevQuestID`=27472, `NextQuestID`=27476, `ExclusiveGroup`=-27474 WHERE `ID` IN (27474,27475);
UPDATE `quest_template_addon` SET `PrevQuestID`=27476, `NextQuestID`=27484, `ExclusiveGroup`=-27478 WHERE `ID` IN (27478,27483);
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID`=27484;
UPDATE `quest_template_addon` SET `PrevQuestID`=27484 WHERE `ID`=27510;
UPDATE `quest_template_addon` SET `NextQuestID`=27542 WHERE `ID`=27518;

-- Scope E (Battlefront): Of No Consequence, Lessons in Fear and Pyrewood's Fall all need Taking the Battlefront and are all
-- needed for Sowing Discord; 7th Legion Battle Plans and Sowing Discord are both needed for On Her Majesty's Secret Service.
-- Replaces Legion's Lessons in Fear -> 7th Legion Battle Plans link (27548 NextQuestID 27577, 27577 PrevQuestID 27548): the
-- battle plans drop from the 7th Legion's dwarves and the wiki and both world databases have them after Pyrewood's Fall.
UPDATE `quest_template_addon` SET `PrevQuestID`=27518 WHERE `ID`=27542;
UPDATE `quest_template_addon` SET `PrevQuestID`=27542, `NextQuestID`=27580, `ExclusiveGroup`=-27550 WHERE `ID` IN (27547,27548,27550);
UPDATE `quest_template_addon` SET `PrevQuestID`=27550, `NextQuestID`=27594, `ExclusiveGroup`=-27580 WHERE `ID` IN (27577,27580);
UPDATE `quest_template_addon` SET `NextQuestID`=27601 WHERE `ID`=27594;
UPDATE `quest_template_addon` SET `PrevQuestID`=27594 WHERE `ID`=27601;
