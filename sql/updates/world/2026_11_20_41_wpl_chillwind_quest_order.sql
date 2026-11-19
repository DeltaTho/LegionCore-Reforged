-- Western Plaguelands, Chillwind Camp: Commander Ashlam Valorfist offers Uther's Blessing once both Go Fletch! and A Mighty Hunger
-- are done, and Thurman Grant offers A Mighty Hunger only after Victory, For Now.
-- Before: Uther's Blessing 27169 had no prerequisite (Valorfist offered it on arrival, with Go Fletch!), and A Mighty Hunger 27167
-- none either (Thurman offered it to a newcomer before the battle for Andorhal).
-- Sourced: Wowhead comments on 27169 (2012: "completed Victory, For Now; and completed Go Fletch!; Valorfist is not giving ...
-- Uther's Blessing ... completed Thurman Grant's quest A Mighty Hunger and now Uther's Blessing is available"; "I had to do the
-- Mighty Hunger as well") and warcraft.wiki.gg's Alliance storyline (A Mighty Hunger in part 2, after Victory, For Now 27165).
-- Neither TDB links them.
-- Ours: the form. 27166 and 27167 point at 27169 with ExclusiveGroup -27166 (both must be rewarded, SatisfyQuestPreviousQuest);
-- 27167 gets PrevQuestID 27165 (27166 already has it). Both addon rows exist; only these columns change.
-- Ported-From: MoP 5.4.8 28b912bd "DB/Quest: Offer Uther's Blessing after Go Fletch! and A Mighty Hunger"
UPDATE `quest_template_addon` SET `NextQuestID`=27169, `ExclusiveGroup`=-27166 WHERE `ID`=27166;
UPDATE `quest_template_addon` SET `PrevQuestID`=27165, `NextQuestID`=27169, `ExclusiveGroup`=-27166 WHERE `ID`=27167;
