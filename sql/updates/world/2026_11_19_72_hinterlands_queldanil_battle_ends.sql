-- The Hinterlands, Quel'Danil Lodge: the battle around the lodge ends once both of Anchorite Traska's quests, In Defense of
-- Quel'Danil (27625) and The Highvale Documents (27626), are handed in. From then on the player sees the lodge as it was before
-- Quel'Danil Lodge (27725): Traska, Gilda Cloudcaller and the Highvale Sentries, and no Swiftblades, Vindicators or
-- Deathstalker Invaders. Gilda's quests (26528, 26641: both of Traska's quests rewarded) start exactly then, in a quiet hub.
-- A player who has handed in only one of the two still sees the battle.
-- Before (2026_11_19_46): phase 294 was shown while 27725 was rewarded or 27625 was in the log, so it never ended.
-- Ours (user decision 2026-11-18; no source says when the battle ends). Legion's phase-definition conditions (source 23; ElseGroups
-- OR, rows within a group AND; NegativeCondition inverts a row; QUESTREWARDED 8, QUESTTAKEN 9 = incomplete only, QUEST_COMPLETE 28 =
-- objectives done, not rewarded; all accepted by PhaseMgr::IsConditionTypeSupported). Visible while
--   group 0: 27725 rewarded AND 27625 not rewarded
--   group 1: 27725 rewarded AND 27626 not rewarded
--   group 2: 27625 in the log, incomplete (a character that took it before it needed 27725)
--   group 3: 27625 in the log, complete (same character, until it hands 27625 in)
-- A quest reward refreshes the player's phases about 100 ms later (Player::RewardQuest delayed NotifyConditionChanged).
-- Replaces exactly the condition rows of (23,47,30) that 2026_11_19_46 inserted (else-groups 0 and 1); phase_definitions and
-- the spawns are not touched.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 47 AND `SourceEntry` = 30;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,47,30,0,0,8,0,27725,0,0,0,0,'','The Hinterlands - Quel''Danil Battle: Quel''Danil Lodge rewarded'),
(23,47,30,0,0,8,0,27625,0,0,1,0,'','The Hinterlands - Quel''Danil Battle: and In Defense of Quel''Danil not rewarded'),
(23,47,30,0,1,8,0,27725,0,0,0,0,'','The Hinterlands - Quel''Danil Battle: Quel''Danil Lodge rewarded'),
(23,47,30,0,1,8,0,27626,0,0,1,0,'','The Hinterlands - Quel''Danil Battle: and The Highvale Documents not rewarded'),
(23,47,30,0,2,9,0,27625,0,0,0,0,'','The Hinterlands - Quel''Danil Battle: or In Defense of Quel''Danil in the log (incomplete)'),
(23,47,30,0,3,28,0,27625,0,0,0,0,'','The Hinterlands - Quel''Danil Battle: or In Defense of Quel''Danil in the log (complete)');
