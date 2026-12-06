-- Durotar, Skull Rock: the three Kor'kron Deathbringers 42946 and the Burning Blade Fanatics 3197 beside them fight without end
-- at the cave mouth; neither side drops below 85 % from the other. A player who attacks a Fanatic fights and kills it as before.
-- The user (play-test 2026-12-06): "The Kor'kron Deathbringers should be in eternal battle with the burning blade fanatics at
-- the cave enterance." No sniff shows the fight (both TDBs: the same three pairs ~3 yd apart, 310681/310684/310688 with
-- 310683/310687/310691 = Legion 79254/79252/79248 with 79253/79249/79245; no sparring row, no aura for either entry). MoP kept
-- a sparring fight here at 85 % (MoP 2a113fff).
--  - 2026_12_03_58 gave the Deathbringers UNIT_FLAG_IMMUNE_TO_NPC (0x200) as a staged stand-off, so they never engage; it is
--    removed (TDB 12.1 unit_flags 0). The factions are hostile both ways (7.3.5 FactionTemplate 2664 lists Burning Blade 429
--    as enemy; 554's EnemyGroup 7 includes Horde 4), so the two can fight (Unit::_IsValidAttackTarget).
--  - Ours: out of combat every 3 s a Deathbringer attacks the closest live Fanatic within 8 yd (its paired one, 3-4 yd away;
--    the next Fanatic is 14+ yd). The Fanatic fights back. The Fanatics' own rows are untouched.
--  - Ours: the cap is the Legion project's AI hook (wpl_sparring.h, ScriptName npc_wpl_andorhal_sparring: a SmartAI, the
--    entries' rows keep running) that never lets a creature nobody plays take one below 85 %. Damage from players, their pets
--    and summons is not capped, so a player's Fanatic dies, loots and credits as before; once it is below 85 % the
--    Deathbringer's blows do 0. A dead Fanatic respawns and the Deathbringer takes it on again. Legion's creature table has no
--    per-spawn ScriptName, so the cap sits on entry 3197 (all 18 spawns); it only changes damage dealt to a
--    Fanatic by an NPC, and only the three at the cave mouth fight one.
-- Overwrites: creature_template 42946 unit_flags 33280 -> 32768, ScriptName '' -> npc_wpl_andorhal_sparring; 3197 ScriptName
-- '' -> npc_wpl_andorhal_sparring (AIName stays SmartAI on both). New: smart_scripts 42946/0/2.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` & ~512 WHERE `entry` = 42946;
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_wpl_andorhal_sparring' WHERE `entry` IN (42946, 3197) AND `ScriptName` IN ('', 'npc_wpl_andorhal_sparring');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 42946 AND `source_type` = 0 AND `id` = 2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(42946, 0, 2, 0, '', 1, 0, 100, 0, 1000, 1000, 3000, 3000, 0, 49, 0, 0, 0, 0, 0, 0, 19, 3197, 8, 0, 0, 0, 0, 0, 0, 'Kor''kron Deathbringer - Out of Combat - Attack closest Burning Blade Fanatic (eternal battle at the cave mouth)');
