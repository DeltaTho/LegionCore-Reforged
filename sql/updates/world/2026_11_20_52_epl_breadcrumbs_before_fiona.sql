-- Eastern Plaguelands: the four breadcrumbs to Fiona (Into the Woods 27683 from Argent Officer Pureheart at Chillwind Camp and
-- Adrine Towhide at the Menders' Stead, Visitors 27684 from Lord Maxwell Tyrosus, the capital boards Warchief's Command 28577 /
-- Hero's Call 28578) are offered only before her chain has begun; Into the Woods and Visitors exclude each other, and neither is
-- offered while a board quest is in the log.
-- Before (Legion): no prerequisite or condition on any of the four (as MoP before 8c8a2875): a character who had finished Fiona's
-- chain was still offered them, and one player could take and hand in all four.
-- Sourced (MoP research, Wowhead comments as cited in 8c8a2875): "unavailable once you progress through her quest chain" / "as
-- soon as you start any chain in the zone"; Into the Woods and Visitors are alternatives; not offered while the board quest is
-- in the log, the other way round allowed (wiki and two comments).
-- Ours: "the chain has begun" = Gidwin Goldbraids 27367 or Tarenar Sunstrike 27370 (Fiona Ravensun 45417's first two quests)
-- taken or done (CONDITION_QUEST_NONE 14). Legion form: "board quest in the log" is QUESTTAKEN 9 (incomplete only in Legion,
-- ConditionMgr.cpp) or QUEST_COMPLETE 28 (the boards have no objectives, so they sit COMPLETE in the log), both negated.
-- Legion rows: none removed (no source-19 condition existed for these quests).
-- Ported-From: MoP 5.4.8 8c8a2875 "DB/Quest: Offer the Eastern Plaguelands breadcrumbs only before Fiona's chain"
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry` IN (27683,27684,28577,28578);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,27683,0,0,14,0,27367,0,0,0,0,'','Into the Woods: Fiona''s chain not begun'),
(19,0,27683,0,0,14,0,27370,0,0,0,0,'','Into the Woods: Fiona''s chain not begun'),
(19,0,27683,0,0,14,0,27684,0,0,0,0,'','Into the Woods: not with Visitors'),
(19,0,27683,0,0,9,0,28577,0,0,1,0,'','Into the Woods: not while Warchief''s Command is in progress'),
(19,0,27683,0,0,28,0,28577,0,0,1,0,'','Into the Woods: not while Warchief''s Command is in the log, complete'),
(19,0,27683,0,0,9,0,28578,0,0,1,0,'','Into the Woods: not while Hero''s Call is in progress'),
(19,0,27683,0,0,28,0,28578,0,0,1,0,'','Into the Woods: not while Hero''s Call is in the log, complete'),
(19,0,27684,0,0,14,0,27367,0,0,0,0,'','Visitors: Fiona''s chain not begun'),
(19,0,27684,0,0,14,0,27370,0,0,0,0,'','Visitors: Fiona''s chain not begun'),
(19,0,27684,0,0,14,0,27683,0,0,0,0,'','Visitors: not with Into the Woods'),
(19,0,27684,0,0,9,0,28577,0,0,1,0,'','Visitors: not while Warchief''s Command is in progress'),
(19,0,27684,0,0,28,0,28577,0,0,1,0,'','Visitors: not while Warchief''s Command is in the log, complete'),
(19,0,27684,0,0,9,0,28578,0,0,1,0,'','Visitors: not while Hero''s Call is in progress'),
(19,0,27684,0,0,28,0,28578,0,0,1,0,'','Visitors: not while Hero''s Call is in the log, complete'),
(19,0,28577,0,0,14,0,27367,0,0,0,0,'','Warchief''s Command: Eastern Plaguelands: Fiona''s chain not begun'),
(19,0,28577,0,0,14,0,27370,0,0,0,0,'','Warchief''s Command: Eastern Plaguelands: Fiona''s chain not begun'),
(19,0,28578,0,0,14,0,27367,0,0,0,0,'','Hero''s Call: Eastern Plaguelands: Fiona''s chain not begun'),
(19,0,28578,0,0,14,0,27370,0,0,0,0,'','Hero''s Call: Eastern Plaguelands: Fiona''s chain not begun');
