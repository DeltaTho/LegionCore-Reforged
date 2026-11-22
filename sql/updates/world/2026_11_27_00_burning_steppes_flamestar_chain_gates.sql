-- Burning Steppes: the quest chain from Flamestar Post to Chiselgrip in its sourced order.
-- - Hero's Call / Warchief's Command: Burning Steppes! (28666 / 28667) are optional: Keeshan and Ariok offer Burning Vengeance
--   without them, and the boards stop offering them once Burning Vengeance (either Alliance copy) or Done Nothing Wrong
--   (28172 / 28417, the other quest of the Flamestar hub) is taken (Wowhead 28667 2012-09-04; the TDBs do not gate the boards).
-- - Keeshan offers one Burning Vengeance only: 28416 (the Bravo Company version) to players who finished Redridge (Triumphant
--   Return 26726 rewarded), 28174 to everyone else, never both.
-- - Stocking Up, A Future Project and Mud Hunter come after Burning Vengeance, and all three are needed for The Sand, the Cider,
--   and the Orb; Gorzeeki's Warlocks Have the Neatest Stuff and Shadow Boxing come after The Sand, the Cider, and the Orb, and
--   both are needed for Return to Keeshan / Ariok; Chiselgrip needs Done Nothing Wrong; Stebben's Prove Yer Allegiance and
--   Scrapped Golems come after Chiselgrip, and both are needed for Golem Training.
-- Legion before [V]: 28174 PrevQuestID 28666 and 28418 PrevQuestID 28667 (with the boards' NextQuestID 28174 / 28418), so only a
-- board holder got Burning Vengeance from Keeshan / Ariok, while 28416 had no gate (every Alliance player got it, board holders
-- both copies); 28177-28179 / 28419-28421, 28181/28182 / 28423/28424 and 28225/28226 had no prerequisite at all; any one of three
-- (two) quests unlocked the follow-up (Legion: PrevQuestID, plus every quest whose NextQuestID points here, any one rewarded;
-- QuestData.cpp ~1131-1143, Player.cpp SatisfyQuestPreviousQuest); Chiselgrip did not need Done Nothing Wrong.
-- Sourced: wiki quest boxes (Burning Vengeance "previous = ... (all optional)"; Stocking Up / A Future Project / Mud Hunter
-- previous = Burning Vengeance; The Sand, the Cider, and the Orb previous = all three; Return previous = both Gorzeeki quests;
-- Chiselgrip next "after completing Done Nothing Wrong"; Stebben's quests previous = Chiselgrip; Golem Training previous = both);
-- Wowhead 28667 2012-09-04 (boards close once the chain is started), 28184 2010-12-13 / 28426 2010-11-28 (Done Nothing Wrong
-- needed), 28174 2011-04-21 / 28416 2010-12-03 (28416 after Redridge), as MoP 1104af92.
-- Ours (as MoP 1104af92): the encoding; the Redridge quest that decides 28416 / 28174 (26726 Triumphant Return, inferred). Legion's
-- condition 47 is TERRAIN_SWAP, so MoP's QUESTSTATE mask 1 rows are QUEST_NONE 14 here; the boards also close through Legion's
-- SatisfyQuestNextChain (RewardNextQuest 28174 / 28418 taken), the explicit rows cover 28416 and keep the rule visible.
-- Negative ExclusiveGroup: SatisfyQuestPreviousQuest needs every member of the rewarded previous quest's group (Player.cpp).
-- Not here: Mouton Flamestar / Done Nothing Wrong (28514/28515/28172/28417), ported by Searing Gorge (2026_11_24_34). Legion's
-- own PrevQuestID 28177 (28180), 28181 (28183), 28183 (28184), 28225 (28227), 28419/28423/28425 (Horde) stay.
-- Replaces: quest_template_addon 28174.PrevQuestID 28666, 28418.PrevQuestID 28667, 28666.NextQuestID 28174, 28667.NextQuestID
-- 28418 (-> 0: they made the boards mandatory); ExclusiveGroup 0 -> negative and PrevQuestID 0 -> set on the rows named below.
-- No source-19 rows existed for these quests.
UPDATE `quest_template_addon` SET `PrevQuestID`=0 WHERE `ID` IN (28174,28418);
UPDATE `quest_template_addon` SET `NextQuestID`=0 WHERE `ID` IN (28666,28667);
UPDATE `quest_template_addon` SET `PrevQuestID`=28418 WHERE `ID` IN (28419,28420,28421);
UPDATE `quest_template_addon` SET `PrevQuestID`=28180 WHERE `ID` IN (28181,28182);
UPDATE `quest_template_addon` SET `PrevQuestID`=28422 WHERE `ID` IN (28423,28424);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28177 WHERE `ID` IN (28177,28178,28179);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28419 WHERE `ID` IN (28419,28420,28421);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28181 WHERE `ID` IN (28181,28182);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28423 WHERE `ID` IN (28423,28424);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28225 WHERE `ID` IN (28225,28226);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry` IN
  (28666,28667,28174,28416,28177,28178,28179,28184,28426,28225,28226);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,28666,0,0,14,0,28174,0,0,0,0,'','Hero''s Call: Burning Steppes! - only while Burning Vengeance 28174 is neither held nor rewarded'),
(19,0,28666,0,0,14,0,28416,0,0,0,0,'','Hero''s Call: Burning Steppes! - and Burning Vengeance 28416 neither'),
(19,0,28667,0,0,14,0,28418,0,0,0,0,'','Warchief''s Command: Burning Steppes! - only while Burning Vengeance is neither held nor rewarded'),
(19,0,28666,0,0,14,0,28172,0,0,0,0,'','Hero''s Call: Burning Steppes! - and Done Nothing Wrong 28172 neither held nor rewarded'),
(19,0,28667,0,0,14,0,28417,0,0,0,0,'','Warchief''s Command: Burning Steppes! - and Done Nothing Wrong 28417 neither held nor rewarded'),
(19,0,28416,0,0,8,0,26726,0,0,0,0,'','Burning Vengeance (Redridge) - Triumphant Return rewarded'),
(19,0,28416,0,0,14,0,28174,0,0,0,0,'','Burning Vengeance (Redridge) - not while the other copy is held or rewarded'),
(19,0,28174,0,0,8,0,26726,0,0,1,0,'','Burning Vengeance - Triumphant Return not rewarded'),
(19,0,28174,0,0,14,0,28416,0,0,0,0,'','Burning Vengeance - not while the Redridge copy is held or rewarded'),
(19,0,28177,0,0,8,0,28174,0,0,0,0,'','Stocking Up - Burning Vengeance rewarded'),
(19,0,28177,0,1,8,0,28416,0,0,0,0,'','Stocking Up - or Burning Vengeance (Redridge) rewarded'),
(19,0,28178,0,0,8,0,28174,0,0,0,0,'','A Future Project - Burning Vengeance rewarded'),
(19,0,28178,0,1,8,0,28416,0,0,0,0,'','A Future Project - or Burning Vengeance (Redridge) rewarded'),
(19,0,28179,0,0,8,0,28174,0,0,0,0,'','Mud Hunter - Burning Vengeance rewarded'),
(19,0,28179,0,1,8,0,28416,0,0,0,0,'','Mud Hunter - or Burning Vengeance (Redridge) rewarded'),
(19,0,28184,0,0,8,0,28172,0,0,0,0,'','Chiselgrip, the Heart of the Steppes (A) - Done Nothing Wrong rewarded'),
(19,0,28426,0,0,8,0,28417,0,0,0,0,'','Chiselgrip, the Heart of the Steppes (H) - Done Nothing Wrong rewarded'),
(19,0,28225,0,0,8,0,28184,0,0,0,0,'','Prove Yer Allegiance - Chiselgrip (A) rewarded'),
(19,0,28225,0,1,8,0,28426,0,0,0,0,'','Prove Yer Allegiance - or Chiselgrip (H) rewarded'),
(19,0,28226,0,0,8,0,28184,0,0,0,0,'','Scrapped Golems - Chiselgrip (A) rewarded'),
(19,0,28226,0,1,8,0,28426,0,0,0,0,'','Scrapped Golems - or Chiselgrip (H) rewarded');
