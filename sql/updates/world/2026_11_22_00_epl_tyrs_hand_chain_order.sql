-- Eastern Plaguelands, Tyr's Hand: the order of "The Brotherhood of Light" (27459-27462, 27612-27620).
-- Before (Legion): only Soft Landing 27460 had a prerequisite (PrevQuestID 27459). The Crusader's Flare offered To Take the
-- Abbey 27461 / To Take the Barracks 27462 to anyone, Eligor and Korfax offered their six quests to any character, and each
-- wrap-up opened after one feeder: Player::SatisfyQuestPreviousQuest opens a quest when any positive previous quest is
-- rewarded and that quest's ExclusiveGroup is >= 0 (prevQuests = PrevQuestID plus every quest whose NextQuestID names it,
-- QuestData.cpp LoadQuests), and every ExclusiveGroup here was 0.
-- Sourced (warcraft.wiki.gg zone progression; Wowhead comment 2010-12-04 [+32] "you must first complete ... Soft Landing, To
-- Take the Abbey"): Soft Landing -> To Take the Abbey + To Take the Barracks; Abbey -> Victory From Within + The Assassin ->
-- Befouled No More; Barracks -> Scarlet Salvage + The Wrathcaster + The Huntsman + The Commander -> Argent Upheaval; both ->
-- Like Rats. A negative ExclusiveGroup on the quests that share a NextQuestID means "every member rewarded" in Legion's
-- SatisfyQuestPreviousQuest (the each-from-all branch), as on MoP.
-- Ours: once Like Rats is rewarded none of the chain's other quests is offered (a character that ran the chain out of order
-- before this fix; the town has nothing left for it then).
-- Ours too: the abbey and barracks quests and their wrap-ups (27612-27620) are offered only once Soft Landing 27460 is rewarded:
-- their targets, the forward commanders and portals stand only in the battle phase 287, which needs 27460 (file _01), and a
-- character that took To Take the Abbey / the Barracks before this fix (no prerequisite then) would otherwise be offered them
-- by the gate commanders without being able to do them. Quests already in a log stay there (turn in Soft Landing first).
-- Legion rows changed: quest_template_addon 27461, 27462, 27612-27616, 27617, 27618, 27619 (PrevQuestID / ExclusiveGroup;
-- Legion's NextQuestID values and the PrevQuestIDs of 27617 27613, 27618 27619, 27620 27618 are kept: with the groups they
-- mean the same). No Legion condition existed on these quests.
-- Ported-From: MoP 5.4.8 96a98b08 "DB/Quest: Put The Brotherhood of Light in order"
-- Ported-From: MoP 5.4.8 c4477735 "DB/Phasing: Give Tyr's Hand its four states" (the quest-accept guards only)
UPDATE `quest_template_addon` SET `PrevQuestID` = 27460 WHERE `ID` IN (27461, 27462);
UPDATE `quest_template_addon` SET `PrevQuestID` = 27461, `NextQuestID` = 27617, `ExclusiveGroup` = -27612 WHERE `ID` IN (27612, 27613);
UPDATE `quest_template_addon` SET `PrevQuestID` = 27462, `NextQuestID` = 27618, `ExclusiveGroup` = -27614 WHERE `ID` IN (27614, 27615, 27616, 27619);
UPDATE `quest_template_addon` SET `NextQuestID` = 27620, `ExclusiveGroup` = -27617 WHERE `ID` IN (27617, 27618);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (27459, 27460, 27461, 27462, 27612, 27613, 27614, 27615, 27616, 27617, 27618, 27619) AND `ConditionTypeOrReference` = 8 AND `ConditionValue1` = 27620;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 27459, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand - not offered once Like Rats is rewarded'),
(19, 0, 27460, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand - not offered once Like Rats is rewarded'),
(19, 0, 27461, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand - not offered once Like Rats is rewarded'),
(19, 0, 27462, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand - not offered once Like Rats is rewarded'),
(19, 0, 27612, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand - not offered once Like Rats is rewarded'),
(19, 0, 27613, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand - not offered once Like Rats is rewarded'),
(19, 0, 27614, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand - not offered once Like Rats is rewarded'),
(19, 0, 27615, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand - not offered once Like Rats is rewarded'),
(19, 0, 27616, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand - not offered once Like Rats is rewarded'),
(19, 0, 27617, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand - not offered once Like Rats is rewarded'),
(19, 0, 27618, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand - not offered once Like Rats is rewarded'),
(19, 0, 27619, 0, 0, 8, 0, 27620, 0, 0, 1, 0, '', 'Tyr''s Hand - not offered once Like Rats is rewarded');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (27612, 27613, 27614, 27615, 27616, 27617, 27618, 27619, 27620) AND `ConditionTypeOrReference` = 8 AND `ConditionValue1` = 27460;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 27612, 0, 0, 8, 0, 27460, 0, 0, 0, 0, '', 'Tyr''s Hand - offered only once Soft Landing is rewarded (targets in the battle phase)'),
(19, 0, 27613, 0, 0, 8, 0, 27460, 0, 0, 0, 0, '', 'Tyr''s Hand - offered only once Soft Landing is rewarded (targets in the battle phase)'),
(19, 0, 27614, 0, 0, 8, 0, 27460, 0, 0, 0, 0, '', 'Tyr''s Hand - offered only once Soft Landing is rewarded (targets in the battle phase)'),
(19, 0, 27615, 0, 0, 8, 0, 27460, 0, 0, 0, 0, '', 'Tyr''s Hand - offered only once Soft Landing is rewarded (targets in the battle phase)'),
(19, 0, 27616, 0, 0, 8, 0, 27460, 0, 0, 0, 0, '', 'Tyr''s Hand - offered only once Soft Landing is rewarded (targets in the battle phase)'),
(19, 0, 27617, 0, 0, 8, 0, 27460, 0, 0, 0, 0, '', 'Tyr''s Hand - offered only once Soft Landing is rewarded (targets in the battle phase)'),
(19, 0, 27618, 0, 0, 8, 0, 27460, 0, 0, 0, 0, '', 'Tyr''s Hand - offered only once Soft Landing is rewarded (targets in the battle phase)'),
(19, 0, 27619, 0, 0, 8, 0, 27460, 0, 0, 0, 0, '', 'Tyr''s Hand - offered only once Soft Landing is rewarded (targets in the battle phase)'),
(19, 0, 27620, 0, 0, 8, 0, 27460, 0, 0, 0, 0, '', 'Tyr''s Hand - offered only once Soft Landing is rewarded (targets in the battle phase)');
