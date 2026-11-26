-- Planting the Seed of Fear (24999), Tirisfal Glades: Vile Fin Tadpoles (38937) are frightened by a player on the quest.
-- Legion had the tadpoles at faction 14 (hostile, they attacked low-level players) with only an AGGRO -> FLEE_FOR_ASSIST
-- row, so the objective "Vile Fin Tadpoles frightened" could only be done by killing them. The port ledger never saw
-- this: MoP's version comes from its base DB (2021 SmartAI Lab merge), not from a session commit.
-- MoP (mop_world): faction 35, spellclick 73134 on the tadpole -> instant credit + despawn, 73133 x3 -> die.
-- Cataclysm TDB (cata_world, sniff-based) and retail: the quest giver gives the player 73134 "Tadpole Frightening Aura"
-- (7.3.5 DB2: periodic trigger every 2 s of 73133 "Frightened Tadpole" = fear, area enemy 8 yd around the player, stacks
-- to 3); a tadpole that reaches 3 stacks passes out and gives credit. That matches the quest text ("go chase them") and
-- the "frightened on approach" behaviour, so it is used here; the aura is applied through spell_area (quest incomplete,
-- Tirisfal Glades) instead of the quest giver's accept/reward SmartAI, so it also comes back after relog and goes away
-- on completion or abandon. Credit is given in the same link as the death, not on death, so killing a tadpole by hand
-- gives the normal kill credit once, not twice.

-- faction 35 as in MoP and the Cataclysm TDB
UPDATE `creature_template` SET `faction` = 35 WHERE `entry` = 38937;

-- 73133 hits only Vile Fin Tadpoles (its implicit target is "area enemy"; the condition also lets it reach faction 35)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 73133;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 73133, 0, 0, 31, 0, 3, 38937, 0, 0, 0, '', 'Frightened Tadpole - target only Vile Fin Tadpole');

-- player carries Tadpole Frightening Aura while the quest is incomplete (status bit 8) in Tirisfal Glades (85)
DELETE FROM `spell_area` WHERE `spell` = 73134;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(73134, 85, 24999, 0, 0, 0, 0, 0, 2, 1, 8, 0);

-- tadpole: 3 stacks of Frightened Tadpole -> credit the nearby player, pass out; keep Legion's flee when attacked
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38937 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38937, 0, 0, 0, '', 4, 0, 100, 1, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Vile Fin Tadpole - On Aggro - Flee For Assist'),
(38937, 0, 1, 2, '', 23, 0, 100, 0, 73133, 3, 5000, 5000, 0, 33, 38937, 0, 0, 0, 0, 0, 21, 15, 0, 0, 0, 0, 0, 0, 0, 'Vile Fin Tadpole - Has Frightened Tadpole x3 - Quest Credit Closest Player (q24999)'),
(38937, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 37, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Vile Fin Tadpole - Linked - Die');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 38937;
