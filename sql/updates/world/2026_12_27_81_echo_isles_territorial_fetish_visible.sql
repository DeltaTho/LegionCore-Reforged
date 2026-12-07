-- Echo Isles, Territorial Fetish (24813): placing a fetish at a Spitescale Flag shows nothing.
-- Retail (7.3.5 DB2): 72070 Place Territorial Fetish hits the nearby Spitescale Flag Bunny 38560 (effect 0 dummy, target 38) and
-- credits it (effect 1 KILL_CREDIT2 38560). The fetish itself is the client's own aura 72072 "Territorial Fetish" (self aura, no
-- duration, SpellVisual 15232: kit 14088 holds a model while the aura lasts, start event 7 / end event 8; every 3 s it triggers
-- 72249 Shrink, the quest text's "the magic in dese fetishes will be weakenin' any Spitescale dat approach"). Nothing in Legion
-- ever applied 72072: the hotfixed 72070 summons a VO Bunny 73436 and the flag bunny's SmartAI only credited and despawned itself.
-- And the flag bunny could not have shown it: UWOW gave it the addon aura 65050 Quest Invisibility 1 (the sniffed TDB 4.4.2 and
-- 12.1 have no addon row for 38560), and no spell_area gives the player the matching detection, so the player never sees the
-- bunny or anything on it.
-- Now: the flag bunny is a plain trigger (TDB flags_extra 128: players get its invisible display 27823, never the marker 20570)
-- without the invisibility aura; when a VO Bunny appears within 5 yd it credits the players within 10 yd as before, puts 72072
-- on itself and takes it off 120 s later. While the fetish shows the flag takes no other fetish (condition on id 0: no 72072
-- on ConditionTarget 1, always the script's own object: SmartScript::ProcessEvent builds ConditionSourceInfo(unit or base, base)),
-- which replaces the despawn + 120 s respawn and the not-repeatable flag. Ours: that the bunny wears 72072 (no sniff of the
-- placed flag; inferred from the spell's name, visual and the quest text), the 120 s (the old respawn time) and the trigger path.
-- Shrink finds no target here: a faction 35 creature is hostile to nobody (Unit::_IsValidAttackTarget, creature against creature).
UPDATE `creature_template` SET `flags_extra` = `flags_extra` | 128 WHERE `entry` = 38560;
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 38560 AND `auras` = '65050';

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 38560 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 38560, 0, 0, 1, 1, 72072, 0, 0, 1, 0, '', 'Spitescale Flag Bunny id 0 - only while it holds no Territorial Fetish (72072)');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 38560 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38560, 0, 0, 1, '', 75, 0, 100, 0, 0, 73436, 5, 0, 0, 33, 38560, 0, 0, 0, 0, 0, 18, 10, 0, 0, 0, 0, 0, 0, 0, 'Spitescale Flag Bunny - VO Bunny within 5 yd, no fetish yet - Kill credit to players within 10 yd'),
(38560, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 75, 72072, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Spitescale Flag Bunny - Link - Add aura Territorial Fetish to self'),
(38560, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 10, 120000, 120000, 0, 0, 100, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Spitescale Flag Bunny - Link - Timed event 10 in 120 s'),
(38560, 0, 3, 4, '', 59, 0, 100, 0, 10, 0, 0, 0, 0, 28, 72072, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Spitescale Flag Bunny - Timed event 10 - Remove aura Territorial Fetish'),
(38560, 0, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 74, 10, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Spitescale Flag Bunny - Link - Remove timed event 10'),
(38560, 0, 5, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 28, 72072, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Spitescale Flag Bunny - On reset (stored timers are dropped) - Remove aura Territorial Fetish');
