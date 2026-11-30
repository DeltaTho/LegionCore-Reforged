-- The Hinterlands, Quel'Danil Lodge (phase 294, after Quel'Danil Lodge 27725): the Highvale Swiftblades 43539 and Vindicators
-- 43540 and the Deathstalker Invaders 43541 stood still beside each other and did not fight. All 77 spawns are static
-- (MovementType 0, as MoP), and a creature checks the units around it for combat (MoveInLineOfSight) only when one of them
-- moves, apart from one look at grid load and at respawn (port-traps section 5, the Hillsbrad Sludge Guards).
-- Sourced: warcraft.wiki.gg (Quel'Danil Lodge): "Completing the quest phases in melee fights between Highvale Vindicators and
-- Swiftblades and Deathstalker Invaders". No sniff spawns the three entries; TDB 12.1's SmartAI for them is combat casts only
-- (as Legion and MoP); MoP has no creature_sparring_template row and no wander for them.
-- Ours, as the other perpetual NPC battles of this project (Andorhal 2026_11_20_03, Bloodmire 2026_11_29_41, Durotar
-- 2026_12_03_55): out of combat every 3 s each Swiftblade and Vindicator attacks the closest Invader within 10 yd, and each
-- Invader the closest Swiftblade within 10 yd (one target entry per row, so a row never switches a target another row set;
-- target by entry, not CLOSEST_ENEMY, because the grid searcher filters on the phase mask only and would find the unphased
-- Highvale Sentries 46478 next to the lodge). 25 of the 38 Highvale have an Invader within 10 yd, the closest 2.1 yd.
-- The three entries take ScriptName npc_wpl_andorhal_sparring (wpl_sparring.h, a SmartAI: the entries' rows keep running), which
-- keeps NPC blows from taking any of them below 85 %, so the battle never wipes the Invaders that In Defense of Quel'Danil
-- (27625, 16 Invaders) asks for; a player's blows kill as usual and give the credit. A creature that has a victim starts no new attack on
-- passers-by (SmartAI::MoveInLineOfSight: only threat 0 on creatures near it), so the battle also stays where it is.
-- Overwrites creature_template 43539/43540/43541 ScriptName '' -> 'npc_wpl_andorhal_sparring', 43541 AIName '' -> 'SmartAI'.
-- New: smart_scripts 43539 id 1, 43540 id 1, 43541 id 0 (43541 had none; 43539/43540 keep their id 0 casts from 2026_11_19_46).
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_wpl_andorhal_sparring' WHERE `entry` IN (43539, 43540, 43541) AND `ScriptName` IN ('', 'npc_wpl_andorhal_sparring');

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (43539, 43540) AND `source_type` = 0 AND `id` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 43541 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(43539, 0, 1, 0, '', 1, 0, 100, 0, 1000, 1000, 3000, 3000, 0, 49, 0, 0, 0, 0, 0, 0, 19, 43541, 10, 0, 0, 0, 0, 0, 0, 'Highvale Swiftblade - Out of Combat - Attack closest Deathstalker Invader (Quel''Danil battle)'),
(43540, 0, 1, 0, '', 1, 0, 100, 0, 1000, 1000, 3000, 3000, 0, 49, 0, 0, 0, 0, 0, 0, 19, 43541, 10, 0, 0, 0, 0, 0, 0, 'Highvale Vindicator - Out of Combat - Attack closest Deathstalker Invader (Quel''Danil battle)'),
(43541, 0, 0, 0, '', 1, 0, 100, 0, 1000, 1000, 3000, 3000, 0, 49, 0, 0, 0, 0, 0, 0, 19, 43539, 10, 0, 0, 0, 0, 0, 0, 'Deathstalker Invader - Out of Combat - Attack closest Highvale Swiftblade (Quel''Danil battle)');
