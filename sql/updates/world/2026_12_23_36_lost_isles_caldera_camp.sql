-- The Lost Isles, Lost Caldera camp (phase 182, 24958 Volcanoth! / L5's 25023): the Volcanoth Champions no longer pull
-- a player who walks up to the camp's vendor, trainer or bank. (ledger rows 224 / 234)
--
-- What the player sees: Champions stand among the camp's goblins (Sally 38511, Izzy, Ace, the Survivors) without jumping
-- him; he can still attack one, and it fights back until it resets.
-- Legion: the 19 Champions 38850 of the camp stand 1-11 yd from Sally / Izzy / Ace (8192), faction 2228 hostile to both
-- teams, SmartAI rows 0/1 only toggle auto-attack (SMART_ACTION_AUTO_ATTACK starts no fight). SmartAI::MoveInLineOfSight
-- skips only REACT_PASSIVE (SmartAI.cpp:547; REACT_DEFENSIVE does not stop LOS aggro here), so MoP's "Set Defensive" would
-- change nothing: passive until damaged, then aggressive and attack the attacker; Reset returns it to passive.
-- Sourced: TDB 12.1.0 phase 182 interleaves 42 Champions with the camp's goblins; Wowhead (MoP tmp\orchestrator\U7) has
-- them fighting NPCs outside the cave. Ours: the react rules (as MoP, adapted). Not ported: MoP's endless fight
-- (creature_sparring_template does not exist in Legion) and's Survivor moves (no fight here to move away).
-- Ids 2-5 (Legion uses 0-1).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38850 AND `source_type` = 0 AND `id` IN (2, 3, 4, 5);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(38850, 0, 2, 0, '', 37, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Volcanoth Champion - On AI Init - Set Passive'),
(38850, 0, 3, 0, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Volcanoth Champion - On Reset - Set Passive'),
(38850, 0, 4, 5, '', 32, 0, 100, 0, 1, 2147483647, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Volcanoth Champion - On Damaged - Set Aggressive'),
(38850, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Volcanoth Champion - Linked - Attack Invoker');

-- 2. The doubled Goblin Survivor beside Sally (hand-off from L5): Legion 242214 and 242216 stand 0.75 yd apart in 8192
--    (1438.8 1288.0 / 1438.2 1287.7), no addon, no path, no formation, pool, event or linked respawn; TDB 12.1.0 has one
--    Survivor there (394029, phase 182, 2.6 yd away). Keep 242214, remove 242216.
DELETE FROM `creature` WHERE `guid` = 242216 AND `id` = 38409 AND `map` = 648 AND `phaseMask` = 8192;

-- 3. The two Volcanoth Priests 38851 of the camp (LS H-20, L4 H-3): Legion 242210 (1433.1 1285.4, 5.3 yd from the
--    Survivors at 1438) and 242221 (1470.5 1218.6), both 8192; no other 38851 spawn on any map. AIName '' and no
--    ScriptName, so CreatureAISelector gives AggressorAI (CombatAI.cpp:28, faction 2228 is not neutral to all), whose
--    MoveInLineOfSight pulls any hostile unit inside GetAttackDistance (>= 15 yd, Creature.cpp:2687): every player who
--    walks to Sally's vendor/trainer. ReactorAI (registered, CreatureAIRegistry.cpp:42) has an empty MoveInLineOfSight
--    (ReactorAI.cpp:31) and still fights back when hit and casts creature_template_spell (ReactorAI.cpp:171), so LS's A1
--    Fireball 72991 (2026_12_24_00) keeps working. Same picture as the Champions above and MoP's "Defensive"
--    priests (5.4.8 Defensive = no LOS pull; Legion's Defensive does not stop it, L-6).
UPDATE `creature_template` SET `AIName` = 'ReactorAI' WHERE `entry` = 38851 AND `AIName` = '' AND `ScriptName` = '';
