-- Western Plaguelands, A Different Approach (26954): the Diseased Hawks circle the hill and can't be fought until Zen'Kiki pulls one
-- down; the pulled hawk goes for the player who clicked him, and Zen'Kiki answers each poke.
--  * Sourced: both TDBs give Diseased Hawk 44481 unit_flags 0x100 (IMMUNE_TO_PC); Legion had 0, so the 22 hawks (z 103-152, flying)
--    attacked players on the hilltop and could be attacked and tamed without Zen'Kiki. Wowhead (26954): "you can't tame or attack
--    them unless he pulls them down", right-click Zen'Kiki and he shoots one, "Even if you are in Stealth, when Zen'Kiki casts Wrath
--    on a bird, the bird will attack you", his lines "Hey, that tickles, mon!" / "Quit yer pokin', mon!" / "Alright, here I go!"
--    (BroadcastText 44953 / 44952 / 44954). The pull spell is the spellclick Wrath 83541 (a dummy aura on the nearest entry,
--    TARGET_UNIT_NEARBY_ENTRY: it needs the source-13 condition), not Zen'Kiki's combat Wrath 83457, which a player's guardian
--    can't cast on an IMMUNE_TO_PC hawk.
--  * Why C++ (npc_wpl_diseased_hawk): in Legion IMMUNE_TO_PC doesn't stop a creature attacking players (Creature::canStartAttack
--    checks only IMMUNE_TO_NPC), SmartAI attacks on sight in every react state but passive, combat drops the flag
--    (Unit::SetInCombatState) and AssistDelayEvent starts combat before AttackStart. The hawk ignores players while it has the flag
--    (its Reset() sets it again after an evade and at respawn), is defensive (CanAssistTo needs aggressive) and calls no help; Diseased Spit 81236 on the TDB's timings (5-8 s, then every
--    12-15 s; the abilities pass leaves the hawk to this script).
--  * Kept from Legion: Zen'Kiki 44269's spellclick row (id 3, condition: 26954 in the log), now casting 83541 once (self target: the
--    spell picks the hawk) instead of 83457 on every hawk within 100 yd. Replaced: Legion's 44269 text group 0 (one line, "It burns
--    like the moon!", said every 15 s in combat by row 2): it moves into the moonfire group of 2026_11_20_69, and row 2 goes.
-- Ported-From: MoP 5.4.8 2b704d44 (Scripts/WesternPlaguelands: Let Zen'Kiki pull the Diseased Hawks down on A Different Approach)
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 256, `AIName` = '', `ScriptName` = 'npc_wpl_diseased_hawk' WHERE `entry` = 44481;

UPDATE `smart_scripts` SET `action_param1` = 83541, `target_type` = 1, `target_param1` = 0, `target_param2` = 0,
  `comment` = 'Zen''Kiki - On Spellclick - Cast Wrath 83541 (pulls the nearest Diseased Hawk, spell_wpl_zenkiki_wrath)'
  WHERE `entryorguid` = 44269 AND `source_type` = 0 AND `id` = 3 AND `event_type` = 73;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44269 AND `source_type` = 0 AND `id` = 2 AND `event_type` = 0 AND `action_type` = 1;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 83541;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,83541,0,0,31,0,3,44481,0,0,0,'','Wrath (A Different Approach) - only on Diseased Hawks');

DELETE FROM `spell_script_names` WHERE `spell_id` = 83541 AND `ScriptName` = 'spell_wpl_zenkiki_wrath';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES (83541, 'spell_wpl_zenkiki_wrath');

DELETE FROM `creature_text` WHERE `CreatureID` = 44269 AND `GroupID` IN (0, 13);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(44269, 13, 0, 'Hey, that tickles, mon!', 12, 0, 100, 0, 0, 0, 44953, 0, 0, 0, 'Zen''Kiki - Poked'),
(44269, 13, 1, 'Quit yer pokin'', mon!', 12, 0, 100, 0, 0, 0, 44952, 0, 0, 0, 'Zen''Kiki - Poked'),
(44269, 13, 2, 'Alright, here I go!', 12, 0, 100, 0, 0, 0, 44954, 0, 0, 0, 'Zen''Kiki - Poked');

-- frFR (BroadcastText 44952-44954 frFR in hotfixes_legion)
DELETE FROM `creature_text_locale` WHERE `CreatureID` = 44269 AND `GroupID` IN (13) AND `Locale` = 'frFR';
INSERT INTO `creature_text_locale` (`CreatureID`,`GroupID`,`ID`,`Locale`,`Text`) VALUES
(44269,13,0,'frFR','Hé, ça chatouille, mec !'),
(44269,13,1,'frFR','Fini les guili-guili, mec !'),
(44269,13,2,'frFR','OK, c’est parti !');
