-- The Hinterlands, Alliance: the Jintha'Alor camp, Quel'Danil Lodge and Gilda Cloudcaller quests come in their story order.
-- What the player sees: Doran offers Death to the Vilebranch only after Vilebranch Scum (and at its turn-in); Fraggar offers Summit of
-- Fate after Ongo'longo's Revenge, Hunt the Keeper and Venomous Secrets after Summit of Fate; Tracker Yoro offers Quel'Danil Lodge only
-- after Hunt the Keeper; Anchorite Traska's two quests wait for Quel'Danil Lodge; Gilda Cloudcaller offers The Eye of Shadra and
-- Can't Make An Omelette Without... only once both of Traska's quests are done; Talonaxe offers A Mangy Threat as Hero's Call is
-- handed in.
-- Legion before: all of these quests had PrevQuestID 0 (offered at once), Vilebranch Scum's RewardNextQuest pointed at the Horde
-- Death to the Vilebranch 26307 (never offered), Hero's Call had no RewardNextQuest.
-- Sourced: 27625/27626 after 27725 (TDB 4.4.2 and 12.1); 26498 after 26497, 26517 after 26515, 26526 after 26517 (Wowhead series,
-- warcraft.wiki.gg, and the Horde twins 26307/26363/26369 in both TDBs; a Wowhead comment: "I believe Vilebranch Scum is a
-- prerequisite to this quest"); 26525 after 26517 (Wowhead comment on 26524: "It is not available on completing this quest but
-- becomes available after Summit of Fate"); 27725 after Hunt the Keeper (Wowhead comments on 27725 and 27626: "Tracker Yoro will
-- give you the quest after you finish Hunt the Keeper"); Gilda after Traska's two quests (Wowhead comments on 26641/26532: "You pick
-- up two quests there, get phased, do those quests, and then you're able to pick the starter"); 26542 -> 26547 (TDB 12.1).
-- Ours: the Gilda gate (both TDBs leave her at Prev 0; retail hid her in a phase), 26497's RewardNextQuest pointing at the Alliance
-- 26498 instead of the TDB's Horde 26307. Dark Vessels 26524 keeps Legion's (TDB) links to 26368 (owned by the Horde scope).
-- Legion semantics (Player::SatisfyQuestPreviousQuest): a PrevQuestID whose quest has a negative ExclusiveGroup needs every member of
-- that group rewarded (other-faction members skipped), so Prev 27625 with group -27625 on 27625/27626 needs both of Traska's quests.
-- RewardNextQuest also fills prevChainQuests: 26498 can't be taken while 26497 is in the log (it needs 26497 rewarded anyway), and
-- 26542 closes once A Mangy Threat is taken (SatisfyQuestNextChain), as the breadcrumb comments describe.
-- Overwrites Legion quest_template_addon PrevQuestID 0 -> n on 26498, 26517, 26525, 26526, 27725, 27625, 27626, 26528, 26641,
-- ExclusiveGroup 0 -> -27625 on 27625/27626, and quest_template RewardNextQuest 26307 -> 26498 (26497), 0 -> 26547 (26542).
UPDATE `quest_template_addon` SET `PrevQuestID` = 26497 WHERE `ID` = 26498;
UPDATE `quest_template_addon` SET `PrevQuestID` = 26515 WHERE `ID` = 26517;
UPDATE `quest_template_addon` SET `PrevQuestID` = 26517 WHERE `ID` IN (26525,26526);
UPDATE `quest_template_addon` SET `PrevQuestID` = 26526 WHERE `ID` = 27725;
UPDATE `quest_template_addon` SET `PrevQuestID` = 27725, `ExclusiveGroup` = -27625 WHERE `ID` IN (27625,27626);
UPDATE `quest_template_addon` SET `PrevQuestID` = 27625 WHERE `ID` IN (26528,26641);
UPDATE `quest_template` SET `RewardNextQuest` = 26498 WHERE `ID` = 26497;
UPDATE `quest_template` SET `RewardNextQuest` = 26547 WHERE `ID` = 26542;
