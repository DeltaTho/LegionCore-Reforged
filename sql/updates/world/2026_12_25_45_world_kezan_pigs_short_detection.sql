-- Kezan, Waltz Right In (14123): the Keensnout Potbelly pigs (35613) in Gallywix's villa notice a player only within
-- 6 yd (edge to edge), like stealth detection, instead of the normal aggro radius.
--
-- A DELIBERATE GAMEPLAY DEVIATION, decided by the user (2026-12-05): "the quest is impossible at their current spotting
-- range. It must be lowered to something akin to stealth detection." Not blizzlike evidence; a playability call.
-- Cause: a pig noticed (and stripped Hobart's cap 67435 from) any player within Creature::GetAttackDistance, 15 yd minus
-- the level gap (about 13 yd for a level 5 player), while both pigs (146992600/146992601) wander 10 yd.
-- Why C++ and not SmartAI: in this core a REACT_PASSIVE/DEFENSIVE creature gets no MoveInLineOfSight at all
-- (shouldCallMoveInLineOfSight, GridNotifiers.cpp:31, needs REACT_AGGRESSIVE unless CanSeeEvenInPassiveMode, which no
-- SmartAI action sets), so a passive pig with an OOC_LOS row would never fire it; an aggressive one pulls at the full
-- radius in SmartAI::MoveInLineOfSight. The new npc_kezan_keensnout_potbelly (kezan.cpp, namespace KezanPotbelly) keeps
-- the pig aggressive and replaces only its notice check: players only, within POTBELLY_SPOT_RANGE = 6.0f (the one value
-- to tune), plus canStartAttack (hostility, LOS, the normal radius as an upper bound). It carries the two former rows:
-- Boar Charge 3385 on self on aggro, and removing 67435 from the unit it engaged.
-- Needs the worldserver built from the same commit: with an old binary the ScriptName is unknown and the pig gets a
-- default AI (normal radius, no strip).
-- Legion rows removed: smart_scripts 35613 id 0 (Legion's own "Cast Boar Charge on Aggro", event_flags 1) and id 1 (ours,
-- 2026_12_22_31) - both moved into the script; creature_template 35613 AIName 'SmartAI' (ours, 2026_12_22_31) -> ''.
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_kezan_keensnout_potbelly' WHERE `entry` = 35613;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35613 AND `source_type` = 0 AND `id` IN (0, 1);
