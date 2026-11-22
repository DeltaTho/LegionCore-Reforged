-- Swamp of Sorrows: accepting Blessing of the Green Dragonflight (27914) pulls the player up to Lord Itharius.
--
-- Sourced: quest text; Wowhead 27773 comment 2010-11-30 [+11]. 7.3.5 spell 87712 Teleport to Itharius (effect 252
-- TELEPORT_L, caster / DEST_DB) has no spell_target_position row in Legion and quest_template_addon 27914 SourceSpellID is 0.
-- Destination: both TDBs' spell_target_position for 87712 (VerifiedBuild 25961). Ours: the facing 6.12 (towards Itharius;
-- the TDBs leave it NULL). Legion casts SourceSpellID on the accepting player, triggered, on every accept: from the log popup
-- after Step Three, from Itharius (a 3 yd hop), and on a shared accept (QuestHandler.cpp HandleQuestConfirmAccept), as
-- TrinityCore master does.
--
-- Overwrites (Legion value): quest_template_addon 27914 SourceSpellID 0. Adds: spell_target_position 87712 (none in
-- Legion). Idempotent: DELETE + INSERT, absolute UPDATE.

DELETE FROM `spell_target_position` WHERE `id` = 87712;
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(87712, 0, -10450, -3823.38, 17.8718, 6.12); -- Teleport to Itharius: the top of the temple steps, beside Lord Itharius

UPDATE `quest_template_addon` SET `SourceSpellID` = 87712 WHERE `ID` = 27914;
