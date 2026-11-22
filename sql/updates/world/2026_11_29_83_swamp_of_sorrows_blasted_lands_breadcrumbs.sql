-- Swamp of Sorrows: the Horde breadcrumbs to Okrilla are one-of (Okrilla and the Blasted Lands 28553 from Dispatch Commander Ruag,
-- Warchief's Command: Blasted Lands! 28671, Blasted Lands: The Other Side of the World 28858), and so are the two Alliance ones to
-- Minor Distractions (Hero's Call: Blasted Lands! 28673, The Other Side of the World 28857): a player who holds or has handed in one
-- is not offered the others of its group.
-- Legion (read 2026-11-22): ExclusiveGroup 0 on all five; nothing else keeps them apart (SatisfyQuestNextChain closes each only
-- once its entry quest Futile Pride 25674 / Minor Distractions 25710 is taken).
-- Sourced: TDB 4.4.2 and TDB 12.1.0 quest_template_addon: ExclusiveGroup 28553 = {28553, 28671, 28858}, 28673 = {28673, 28857}.
-- Legion's mechanism is the same as TrinityCore's: Player::SatisfyQuestExclusiveGroup refuses a positive-group quest while another
-- member (of the player's side) is in the log or rewarded; Player::SatisfyQuestPreviousQuest still opens Futile Pride / Minor
-- Distractions on any rewarded member (positive group = one of all).
-- Not here, waiting for the Blasted Lands port (plan "Deferred"): Onward to the Blasted Lands 27919, Call of the Warmatron 28865 and
-- Nethergarde Needs You! 28867 are in no TDB group, and Legion keeps A Closer Look 25715's only prerequisite 27919 and Futile Pride's
-- breadcrumb prerequisites; MoP's 4d00b763 opened those gates in the same change, so excluding 27919 / 28865 here alone would lock
-- A Closer Look or Futile Pride out for players holding another breadcrumb.
-- Legion rows overwritten: quest_template_addon.ExclusiveGroup 0 -> 28553 on 28553 / 28671 / 28858, 0 -> 28673 on 28673 / 28857.
UPDATE `quest_template_addon` SET `ExclusiveGroup`=28553 WHERE `ID` IN (28553,28671,28858) AND `ExclusiveGroup`=0;
UPDATE `quest_template_addon` SET `ExclusiveGroup`=28673 WHERE `ID` IN (28673,28857) AND `ExclusiveGroup`=0;
