-- The Hinterlands, Jintha'Alor (Horde): Venomous Secrets is offered once Dark Vessels or Summit of Fate is done, and Darkcleric
-- Marnal (the tablet hand-off) only after Hunt the Keeper.
-- Legion before: Venomous Secrets 26368 had PrevQuestID 26524 (the Alliance Dark Vessels) and only 26524 pointed at it, so no Horde
-- character could ever take it. Darkcleric Marnal 26384 had no prerequisite: Eliza offered it at once, and its StartItem (the
-- Tablet of Shadra 58241) is the item Hunt the Keeper 26369 asks for, so taking it completed Hunt the Keeper without the kill.
-- Sourced: Wowhead series All That Skitters -> Dark Vessels -> Venomous Secrets; warcraft.wiki.gg "Previous: Summit of Fate";
-- a Wowhead comment on the Alliance Dark Vessels ("becomes available after Summit of Fate"). In Legion's prerequisite check
-- (Player::SatisfyQuestPreviousQuest) any rewarded positive previous quest is enough, so 26368 opens after 26309 or 26363.
-- 26384's gate is ours (MoP 8c495740), from its text "We can't toss that tablet aside just yet" and the zone's progression.
-- Overwrites Legion's quest_template_addon PrevQuestID of 26368 (26524) and 26384 (0) and NextQuestID of 26309 (0).
-- 26524's NextQuestID 26368 (Alliance, scope C) is left as it is: for Horde players it is one more alternative they can't satisfy.
UPDATE `quest_template_addon` SET `PrevQuestID`=26363 WHERE `ID`=26368;
UPDATE `quest_template_addon` SET `NextQuestID`=26368 WHERE `ID`=26309;
UPDATE `quest_template_addon` SET `PrevQuestID`=26369 WHERE `ID`=26384;
