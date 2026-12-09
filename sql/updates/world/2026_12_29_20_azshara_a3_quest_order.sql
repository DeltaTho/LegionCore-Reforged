-- Azshara (A3): quest order at Lake Mennar, the southern coast and the Northern Rocketway. PORT of MoP and
--; the same model and form as the gating spine's file (scope F2, 2026_12_30_65_azshara_bilgewater_line_hub_by_hub),
-- which leaves these five rows to this scope.
-- Sources: Wowhead quest 14201 2010-11-26 and reply, 14202 2010-12-31, 24453 2011-11-06; wiki Mortar_the_Point,
-- To_Gut_a_Fish, Investigating_the_Sea_Shrine, Ice_Cold, Turning_the_Tables; Wowhead 14267 2013-02-03; the 7.3.5 client's
-- QuestLineXQuest line 500 lists 24453 (17) before 14201 (18) and 14202 (21), 14258 (24) before 14262 (25) and 14267 (26),
-- 14391 (73) before 14261 (75). All seven quests are Horde-only (AllowableRaces 234881970).
-- Legion today: the five quest_template_addon rows exist with PrevQuestID 0. 14262 and 14267 stay parallel (quest-checks C4).
UPDATE `quest_template_addon` SET `PrevQuestID` = 24453 WHERE `ID` IN (14201, 14202);
UPDATE `quest_template_addon` SET `PrevQuestID` = 14258 WHERE `ID` IN (14262, 14267);
-- scope B3's conditions on Farewell, Minnow (14392) rely on this row
UPDATE `quest_template_addon` SET `PrevQuestID` = 14391 WHERE `ID` = 14261;
