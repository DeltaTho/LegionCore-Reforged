-- The Lost Isles, 14021 Miner Troubles: the Frightened Miner fights back (dossier L1 port table rows 246/251, brief
-- B-DAMPWICK (v)). SHIPS WITH the npc_frightened_miner C++ of B-DAMPWICK and 2026_12_23_03.
--
-- Legion today (verified): 35813 faction 35, which the Smart Mining Monkeys (faction 14) never attack; npc_escortAI with
-- isActiveAttacker. Sourced: quest text "Keep the monkeys off him", comment 2011-02-11 [+5] ("he will help you when the
-- monkeys attack"), TDB 12.1 creature_template 35813 faction 775 (hostile to 14 one way: common.ft_hostile(14, 775) True,
-- (775, 14) False). A fighting quest NPC needs the zone's scaling (traps translation 4): the row of Legion's other cave
-- quest NPCs (35769 Dampwick: 5-20, delta 0/0, build 27481).
-- Idempotent: absolute UPDATE; DELETE + INSERT.

UPDATE `creature_template` SET `faction` = 775 WHERE `entry` = 35813;
DELETE FROM `creature_template_scaling` WHERE `Entry` = 35813;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(35813,5,20,0,0,0,27481);
