-- Northern Barrens: only a player on Sludge Investigation (29087) can examine the Muddy Tracks at the Sludge Fen, so nobody
-- else clicks them away from the players who need them.
-- Legion: 27 Muddy Tracks 52171 (120 s respawn) with spellclick 96479 and SmartAI 52171 rows 0-1 (on spellclick: credit
-- 52166 to the clicker, despawn after 5 s), unconditional: any player can despawn a track. Unit::HandleSpellClick skips a
-- click spell whose source-18 conditions fail and then calls no AI OnSpellClick, so the credit/despawn rows stay as they are
-- and simply no longer run for others. QUESTTAKEN (9) holds while the quest is incomplete.
-- Sourced: Wowhead 2011-04-28 [+9] (tracks not interactable outside the quest; a bug report, not a description); the
-- condition is MoP's own choice in 68f3820c (OURS there too). No Legion row replaced (no source-18 rows for 52171).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 52171 AND `SourceEntry` = 96479;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 52171, 96479, 0, 0, 9, 0, 29087, 0, 0, 0, 0, '', 'Muddy Tracks - spellclick only with Sludge Investigation incomplete in the log');
