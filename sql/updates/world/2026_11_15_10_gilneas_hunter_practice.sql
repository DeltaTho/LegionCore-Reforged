-- Gilneas City: Huntsman Blake's practice quest Steady Shot (14276) is practised on the training dummies again
-- Legion's quest_start_scripts command 7 (QUEST_EXPLORED) completed the quest the moment it was taken. Its one objective
-- (Practice: 44175 x2, as TDB 12.1.0) is credited by npc_training_dummy for Cobra Shot 193455, which a 7.3.5 hunter knows
-- at level 1 (SpellLevels 1, Beast Mastery = the hunter's starting spec); the two dummies (31144, mask 3) stand in the
-- Military District in the attack stage, where the quest is given. The other three practice quests keep their start
-- scripts: 14272 asks for Run Through (level 10, Outlaw only in 7.3.5), 14266/14283 for level-3 spells the player may only
-- reach after the bite, when the dummies are out of phase.
DELETE FROM `quest_start_scripts` WHERE `id`=14276 AND `command`=7 AND `datalong`=14276;
UPDATE `quest_template` SET `StartScript`=0 WHERE `ID`=14276 AND `StartScript`=14276;
-- SpecialFlags 6 included 2 (EXPLORATION_OR_EVENT): Player::CanCompleteQuest then never completes from the dummy credit.
-- TDB has 0; bit 4 is kept (Legion's own), bit 2 cleared.
UPDATE `quest_template_addon` SET `SpecialFlags`=`SpecialFlags`&~2 WHERE `ID`=14276;
