-- Kezan: the Hot Rod (34840) runs over whoever it drives into in front of it, so Robbing Hoods (14121) by car hands over the loot.
-- Player report: "When I hit them with the car, I am kicked out of the vehicle instead."
-- Cause: 66301 "Rolling with my Homies: Hot Rod - Knockback" (cast by the driver every 500 ms while the car moves forward,
-- npc_hot_rod) has a cone of 8 degrees (7.3.5 SpellTargetRestrictions ConeDegrees 8, radius 12 yd): it hit a Hired Looter only
-- when he stood dead ahead of the driver's seat. Otherwise the looter (faction 14) turned on the car, and his first hit ended the
-- ride: 66392, the Hot Rod's ride aura, has AuraInterruptFlags TAKE_DAMAGE | DIRECT_DAMAGE | HITBYSPELL (7.3.5 DB2).
-- Now: npc_hot_rod checks every 100 ms for a Hired Looter 35234 / Kezan Citizen 35063 / 35075 (the entries of conditions
-- 13/1/66301) in the car's path (from its centre to one check's travel past its front, within the two bodies' reach plus
-- 0.5 yd to either side, in the driver's phase and visible to him; the same body at most once a second) and casts 66301 at once;
-- spell_kezan_hot_rod_knockback (kezan.cpp) adds those bodies to the cone's targets. Ours: no source gives retail's run-over
-- check; the quest text and Wowhead 14121 ("push into them") say driving into them works.
-- New row; no Legion row removed (66301 had no spell script).
DELETE FROM `spell_script_names` WHERE `spell_id` = 66301 AND `ScriptName` = 'spell_kezan_hot_rod_knockback';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(66301, 'spell_kezan_hot_rod_knockback');
