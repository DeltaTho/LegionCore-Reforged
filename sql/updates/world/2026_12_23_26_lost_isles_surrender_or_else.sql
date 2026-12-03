-- The Lost Isles, 24868 Surrender or Else!: Ace leads his hatchlings to the naga leader for this player (data half of event
-- brief E1; the C++ npc_li_surrender_ace (38455), npc_li_megs (38432, SmartAI underneath), player_li_surrender_or_else and
-- the reworked npc_faceless_of_the_deep in lost_isles.cpp come with it).
-- What the player sees: on accepting at Megs, Ace with a goblin banner and twelve naga hatchlings says his two lines and
-- leads him down the hill and through the ruins to the south island, yelling on the way and waiting when he falls behind;
-- the naga are unfriendly, not hostile, meanwhile. At the island Ace calls the leader out; the Faceless of the Deep rises
-- from below the void zone, speaks, Ace runs, the Faceless lands and attacks.
-- Legion today: Megs 38432 row 3 sets data on the static Ace 38441 (spawn 240918) within 20 yd. That Ace then talks groups
-- 0-7, which 38441 does not have (the texts are 38455's), summons 5 hatchlings 38457 at a fixed point, runs path 38441 to
-- the island and despawns there (respawn 120 s): silent, shared by every player (a second accept while he is away gets
-- nothing), 5 hatchlings, no naga calm; and the static Faceless starts its scene for any player on the quest who comes
-- within visibility range, whether Ace is there or not. 38441 row id 1 is used twice (legion_lint L21).
-- This file: Megs no longer starts the static Ace (her C++ npc_li_megs derives from SmartAI, so her rows 0-2 keep running,
-- and brings the player's Ace again on hello); the walk chain of 38441 (rows 0, 1/link 2, 2-10, timed list 3844100) and
-- 38455's two UPDATE talk rows go (nothing else starts them); the hatchling 38457 loses its follow-the-static-Ace row (the
-- C++ Ace makes them follow him). 38441 row id 1 / link 0 (gossip 38441 -> despawn, gated on 25122 by conditions 15) is
-- L5's and stays. Legion's sniffed texts of 38455 (groups 0-5) and 38448 (0-3) stay as they are.
-- Kept for the C++: path 38441 in `waypoints` (20 points, Megs's hill -> 150.7 1939.3) is Ace's route.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38432 AND `source_type` = 0 AND `id` = 3 AND `link` = 0 AND `event_type` = 19 AND `event_param1` = 24868;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38441 AND `source_type` = 0 AND
  ((`id` = 0 AND `link` = 0) OR (`id` = 1 AND `link` = 2) OR (`id` BETWEEN 2 AND 10));
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3844100 AND `source_type` = 9;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38455 AND `source_type` = 0 AND `id` IN (0, 1);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38457 AND `source_type` = 0 AND `id` = 0;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_li_surrender_ace' WHERE `entry` = 38455;
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 38457;
-- Ace 38455 and the hatchlings 38457 walk among the naga: friendly to the player, passive in the C++. Ace 38455 has
-- faction 35 and level 1 in Legion's template (TDB 12.1.0: faction 2159); he scales as the static Ace 38441 does.
UPDATE `creature_template` SET `faction` = 2159 WHERE `entry` = 38455 AND `faction` = 35;
DELETE FROM `creature_template_scaling` WHERE `Entry` = 38455;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(38455, 5, 20, 0, 0, 0, 0);
-- Megs: SmartAI rows kept (npc_li_megs derives from SmartAI); her hello re-summons a lost Ace.
UPDATE `creature_template` SET `ScriptName` = 'npc_li_megs' WHERE `entry` = 38432;
