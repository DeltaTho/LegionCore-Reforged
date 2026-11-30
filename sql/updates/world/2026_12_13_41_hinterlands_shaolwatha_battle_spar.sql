-- The Hinterlands, Shaol'watha: the Wildhammer dwarves (Warrior 42518, Shaman 42554, Thornar Thunderclash 42610) and the
-- Revantusk trolls (Stalker 42536, Hexxer 42555) stand in pairs 0.9-3.7 yd apart, facing each other, and did not fight: every
-- spawn but one pathed Warrior is static, and a creature checks the units around it for combat (MoveInLineOfSight) only when one
-- of them moves, apart from one look at grid load and at respawn (port-traps section 5, the Hillsbrad Sludge Guards). Factions
-- 2294 / 1055 and 2293 / 876 are hostile to each other (7.3.5 FactionTemplate).
-- Sources: TDB 12.1 and 4.4.2 store the pairs static (12.1: no creature_addon row, SmartAI combat casts only); MoP lets all 41 wander
-- 3 yd (or one path each for a Warrior and a Stalker), so there they fight with full damage and kill each other's quest mobs
-- (The Savage Dwarves 26238: 10 Wildhammer Warriors, Horde; The Wicked Revantusk 26462: 10 Revantusk Stalkers, Alliance).
-- Ours, as the other perpetual NPC battles of this project (Andorhal 2026_11_20_03, Bloodmire 2026_11_29_41, Durotar
-- 2026_12_03_55): out of combat every 3 s each of the five entries attacks the closest enemy within 5 yd (17 of the 22 dwarves
-- and 12 of the 19 trolls have an enemy within 3.7 yd, the rest stand 12 yd or more from one; no other creature hostile to either
-- side stands within 8 yd of any of them; a player within 5 yd would be attacked by its aggro range anyway), and ScriptName npc_wpl_andorhal_sparring (wpl_sparring.h, a SmartAI: the entries' rows,
-- Stomp To My Beat's drum credit included, keep running) keeps NPC blows from taking any of them below 85 %. So the camp fights
-- without wandering off its spots and without killing the quest mobs: the kill pace of 26238 / 26462 stays as before (120 s
-- respawns), and a player's blows kill as usual and give the credit.
-- Overwrites creature_template 42518/42536/42554/42555/42610 ScriptName '' -> 'npc_wpl_andorhal_sparring' (AIName stays SmartAI).
-- New: smart_scripts 42518 id 2, 42536 id 6, 42554 id 2, 42555 id 7, 42610 id 3 (the next free ids).
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_wpl_andorhal_sparring' WHERE `entry` IN (42518, 42536, 42554, 42555, 42610) AND `ScriptName` IN ('', 'npc_wpl_andorhal_sparring');

DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 42518 AND `id` = 2) OR (`entryorguid` = 42536 AND `id` = 6)
  OR (`entryorguid` = 42554 AND `id` = 2) OR (`entryorguid` = 42555 AND `id` = 7) OR (`entryorguid` = 42610 AND `id` = 3));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42518, 0, 2, 0, '', 1, 0, 100, 0, 1000, 1000, 3000, 3000, 0, 49, 0, 0, 0, 0, 0, 0, 25, 5, 0, 0, 0, 0, 0, 0, 0, 'Wildhammer Warrior - Out of Combat - Attack closest enemy within 5 yd (Shaol''watha battle)'),
(42536, 0, 6, 0, '', 1, 0, 100, 0, 1000, 1000, 3000, 3000, 0, 49, 0, 0, 0, 0, 0, 0, 25, 5, 0, 0, 0, 0, 0, 0, 0, 'Revantusk Stalker - Out of Combat - Attack closest enemy within 5 yd (Shaol''watha battle)'),
(42554, 0, 2, 0, '', 1, 0, 100, 0, 1000, 1000, 3000, 3000, 0, 49, 0, 0, 0, 0, 0, 0, 25, 5, 0, 0, 0, 0, 0, 0, 0, 'Wildhammer Shaman - Out of Combat - Attack closest enemy within 5 yd (Shaol''watha battle)'),
(42555, 0, 7, 0, '', 1, 0, 100, 0, 1000, 1000, 3000, 3000, 0, 49, 0, 0, 0, 0, 0, 0, 25, 5, 0, 0, 0, 0, 0, 0, 0, 'Revantusk Hexxer - Out of Combat - Attack closest enemy within 5 yd (Shaol''watha battle)'),
(42610, 0, 3, 0, '', 1, 0, 100, 0, 1000, 1000, 3000, 3000, 0, 49, 0, 0, 0, 0, 0, 0, 25, 5, 0, 0, 0, 0, 0, 0, 0, 'Thornar Thunderclash - Out of Combat - Attack closest enemy within 5 yd (Shaol''watha battle)');
