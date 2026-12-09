-- Azshara: Lorekeeper Amberwind (Blackmaw Hold, 14428 Amberwind's Journal) fights as a mage with her arcane construct.
--
-- What the player sees: she brings an Arcane Construct out 3-5 s after she spawns, opens with Fireball 9053, keeps
-- casting it from range, slows the player with Slow 38663 and closes in when out of range or out of mana.
-- Legion: her 12 smart_scripts rows never ran (AIName ''); the generic AI cast Fireball, Slow and Summon Arcane
-- Construct from creature_template_spell on its own timers, in combat. The rows are the same spells (as MoP's
-- SmartAI); the summon moves to out of combat, once per spawn: row 11 (UPDATE_OOC, NOT_REPEATABLE) also gets
-- DONT_RESET 0x100, since SmartScript::OnReset clears runOnce after every evade (event_flags 1 -> 257).
-- Kept apart from 2026_12_30_69 so it can land after B6's 2026_12_29_96 and the walk of her 68990 summon (B6 U-3).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `AIName` = '' AND `ScriptName` = '' AND `entry` = 36594;
UPDATE `smart_scripts` SET `event_flags` = 257 WHERE `entryorguid` = 36594 AND `source_type` = 0 AND `id` = 11 AND `event_type` = 1 AND `event_flags` IN (1, 257);
