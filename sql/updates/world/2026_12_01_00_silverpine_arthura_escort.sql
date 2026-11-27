-- Ruins of Gilneas (zone 4706), A Man Named Godfrey (27406) / Resistance is Futile (27423): Arthura goes with the player too
-- Playtest: only Belmont escorted the player from Emberstone Village; Arthura should help as well. The 7.3.5 data has a twin of
-- Summon Belmont (84944 -> escort Belmont 45474): Summon Arthura (84941) summons the escort Arthura 45473 with the same
-- SummonProperties 3045 (guardian, no slot) and the same dummy aura (SpellEffect 85938 vs 85943; identical in the MoP DBC).
-- Nothing in either TDB, mop_world or LoA casts it, and Wowhead lists no caster; casting it beside 84944 is ours, from the pair.
-- The quest text says "Together we will battle southeast towards Tempest's Reach", and Fall Back! names Belmont and Arthura.
-- Belmont 45312's SmartAI casts Summon Arthura with Summon Belmont: on accepting A Man Named Godfrey, and again from his gossip
-- for a player who lost the escort (relog, death; same four conditions as id 1). The spell gets Summon Belmont's script
-- (one escort per player; the C++ picks the entry by spell id, so this file needs the worldserver built with it). Like the
-- escort Belmont, Arthura has no AIName and runs the core's AnyPetAI (follows, fights the player's attackers). The Great
-- Escape (89225, C++) dismisses her when the flight's Arthura 45555 comes for the player.
-- The stationary Arthura at Emberstone (146942464, phase 275) stays, as the stationary Belmont 260433 does (MoP shows both
-- there until A Man Named Godfrey is completed).
DELETE FROM `spell_script_names` WHERE `spell_id` = 84941 AND `ScriptName` = 'spell_silverpine_summon_belmont_escort';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(84941, 'spell_silverpine_summon_belmont_escort');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 45312 AND `source_type` = 0 AND `id` IN (3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45312, 0, 3, 0, '', 19, 0, 100, 0, 27406, 0, 0, 0, 0, 85, 84941, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Deathstalker Commander Belmont - On Quest ''A Man Named Godfrey'' Accepted - Invoker Cast Summon Arthura'),
(45312, 0, 4, 0, '', 64, 0, 100, 0, 0, 0, 0, 0, 0, 85, 84941, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Deathstalker Commander Belmont - On Gossip Hello - Invoker Cast Summon Arthura (escort lost)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 5 AND `SourceEntry` = 45312 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 5, 45312, 0, 0, 9, 0, 27406, 0, 0, 0, 0, '', 'Belmont - Arthura escort again while A Man Named Godfrey is in progress'),
(22, 5, 45312, 0, 1, 28, 0, 27406, 0, 0, 0, 0, '', 'Belmont - Arthura escort again while A Man Named Godfrey is complete'),
(22, 5, 45312, 0, 2, 9, 0, 27423, 0, 0, 0, 0, '', 'Belmont - Arthura escort again while Resistance is Futile is in progress'),
(22, 5, 45312, 0, 3, 28, 0, 27423, 0, 0, 0, 0, '', 'Belmont - Arthura escort again while Resistance is Futile is complete');
-- Review follow-up: cast Summon Belmont on accept triggered too (as rows 1, 3 and 4), so accepting in combat cannot give
-- an Arthura without Belmont.
UPDATE `smart_scripts` SET `action_param2` = 2 WHERE `entryorguid` = 45312 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 85 AND `action_param1` = 84944;
