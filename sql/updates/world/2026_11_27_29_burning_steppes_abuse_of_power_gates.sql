-- Burning Steppes: General Thorg'izog 28265 / 28437 only after Golem Training 28227 (Stebben's three quests come before the General,
-- for both factions); Abuse of Power 28279 / 28440 from Colonel Troteman / Eitrigg only once I Am the Law 28278 / I Am the Lash 28439
-- is in the log or done (anyone at Chiselgrip could take it and skip the whole hovel and General arc).
--
-- Ported from MoP 5.4.8 aee8c03a (final state). Its flag half is already Legion's: 28279 / 28440 carry Flags 0x2D0000
-- (QUEST_FLAGS_AUTOCOMPLETE 0x10000 = hand-in from the log, PLAYER_CAST_ON_COMPLETE 0x200000), so the flag UPDATEs are not ported.
-- Translated: MoP QUESTSTATE mask 74 (incomplete | complete | rewarded) as three ElseGroups QUESTTAKEN / QUEST_COMPLETE / QUESTREWARDED.
-- Legion had no source-19 conditions on these four quests: nothing removed.
-- SOURCED: comments 2010-11-26 [+16], 2010-12-02 [+4], 2010-12-16 [+7], the 2010-12-27 guide, 28437 2010-11-26 [+3] reply (Golem
-- Training gate). OURS: the Abuse of Power gate (the TDBs have the same hole; MoP's ruling).

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (28265, 28437, 28279, 28440);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(19, 0, 28265, 0, 0, 8, 0, 28227, 0, 0, 0, 0, '', 'General Thorg''izog (A) - Golem Training rewarded'),
(19, 0, 28437, 0, 0, 8, 0, 28227, 0, 0, 0, 0, '', 'General Thorg''izog (H) - Golem Training rewarded'),
(19, 0, 28279, 0, 0, 9, 0, 28278, 0, 0, 0, 0, '', 'Abuse of Power (A) - I Am the Law in the log'),
(19, 0, 28279, 0, 1, 28, 0, 28278, 0, 0, 0, 0, '', 'Abuse of Power (A) - I Am the Law complete'),
(19, 0, 28279, 0, 2, 8, 0, 28278, 0, 0, 0, 0, '', 'Abuse of Power (A) - I Am the Law rewarded'),
(19, 0, 28440, 0, 0, 9, 0, 28439, 0, 0, 0, 0, '', 'Abuse of Power (H) - I Am the Lash in the log'),
(19, 0, 28440, 0, 1, 28, 0, 28439, 0, 0, 0, 0, '', 'Abuse of Power (H) - I Am the Lash complete'),
(19, 0, 28440, 0, 2, 8, 0, 28439, 0, 0, 0, 0, '', 'Abuse of Power (H) - I Am the Lash rewarded');
