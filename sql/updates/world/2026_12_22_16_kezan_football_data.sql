-- Kezan (KA2, MoP ledger 105 /, 108 /, 116): the data half of the football rebuild (event
-- brief E2, kezan.cpp namespace KezanFootball). Apply only together with that kezan.cpp change: without it the clicks below
-- summon shredders nobody scripts.
--
-- Legion: clicking the parked shredder 48526 (spellclick 63151 Ride Vehicle, VehicleId 244, one shared seat) ran
-- npc_bilgewater_buccaneer_click::OnSpellClick, which completed Necessary Roughness 24502 outright ("HACK!!!!!!!!") or gave
-- Fourth and Goal's 37203 credit; no shark was ever hit and no ball kicked. The sharks were 12 static spawns
-- (146735090-101) hidden by aura 65050 (Quest Invisibility 1), and the Coach's SmartAI removed / re-added 65050 on every
-- 37114 within 200 yd when anyone accepted / handed in 24502: one player's quest showed or hid them for everyone. 37203 (the
-- goal target) had npcflag 3 and Legion's aura 130856 Explosives Marker at (-8403.4, 1481.3), a duplicate SmartAI id 0, and
-- nothing hid it. The Necessary Roughness shredder 37179 had Fireball Barrage 83721 (5303-7176 fire) as a second bar button.
-- Sourced: TDB 4.4.2 / 12.1.0 creature_template 48526 VehicleId 0, 37203 npcflag 0, addon auras 70086 89476
-- (invisibility + marker) with detection 81019 by spell_area in area 4822 on 24503 / 28414 (MoP rows); spawn 37203 at
-- (-8385.2, 1482.47, 126.73) in both TDBs and MoP; no static 37114 spawns in either TDB (the sharks are summoned per
-- player, now by npc_bilgewater_buccaneer); TDB 4.4.2 creature_template_spell 37179 = 69992 only.
-- MoP's (LoA data, ours there; neither TDB has them: no npc_spellclick_spells row for 48526 / 37179 / 37213, and 37213
-- VehicleId 0 in both): npc_spellclick_spells 48526 = 70015 (24502: Necessary Roughness shredder 37179) and 70075
-- (24503 / 28414: Fourth and Goal shredder 37213), cast_flags 1; 37213 VehicleId 579. The 7.3.5 data backs them: 70015 is
-- TARGET_DEST_NEARBY_ENTRY with range 100 (it wants a parked shredder close by) and summons 37179, 70075 summons 37213;
-- DB2 Vehicle 579 has PitchMin/Max 0.524/0.785 (seat 6806: the pitch range the aimed kick needs), Legion's 582 has 0/0
-- (seat 6846). Spells checked: all identical in 7.3.5. MoP conditions (ours there, kept): 18/48526 70015 on 24502 only, 70075 on 24503 or
-- 28414; 13/1/69993 -> 37114 (a footbomb counts on sharks only); 13/1/70015 -> 48526 (70015's TARGET_DEST_NEARBY_ENTRY: without
-- a condition Legion's Spell::SelectImplicitNearbyTargets takes the nearest object of any kind within 100 yd, so the shark
-- shredder appeared wherever that was; now at the parked shredder).
-- Removes / overwrites, with the reason:
-- - npc_spellclick_spells 48526/63151 (shared Ride Vehicle; replaced by MoP's summon spells);
-- - conditions 18/48526/70015 ElseGroup 0 (24503 taken: would put a Fourth and Goal player in the shark shredder; 70075 is
--   his); Legion's 24502 row (ElseGroup 1) stays;
-- - the 12 creature rows 146735090-101 (no TDB static sharks; no addon rows) and 37114's template aura 65050;
-- - Coach Crosscheck 37106 SmartAI ids 0 and 1 (the world-wide 65050 toggle) and id 2 (on 24503 taken from him: the
--   "Kick the Footbomb between the smokestacks..." boss emote to everyone around; since 24502 is handed in from the
--   tracker, 24503 mostly comes from the pop-up and the line never came: the kicking shredder now says it to its driver,
--   whichever way 24503 was taken). Id 3 (24503 rewarded line) and S-KB's id 4 stay;
-- - 37203 SmartAI: Legion's two ids 0 (L21 duplicate: one repeatable, one NOT_REPEATABLE linked to id 1) collapse to one
--   repeatable credit row with no link, and id 1 (a public Deathwing 423070 summoned at the first hit of 37203 after each
--   respawn, for everyone) goes: player_kezan_football summons the same Deathwing for the scorer only (only he sees
--   the dragon; his SmartAI yell and boss emote, creature_text 423070 groups 0/1, are still heard by players nearby);
-- - 37114 ScriptName '' -> npc_kezan_steamwheedle_shark (its SmartAI ids 0-1 no longer run: they credited whoever's
--   footbomb hit any shark); 37179 spell2 83721 -> 0;
-- - template values (TDB: 48526 VehicleId 244 -> 0, 37203 npcflag 3 -> 0 and aura 130856 -> 70086 89476; MoP: 37213
--   VehicleId 582 -> 579); 37203 spawn 338297 moved 18 yd to the TDB/MoP spot.
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 48526;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`, `add_npc_flag`) VALUES
(48526, 70015, 1, 0, 1),
(48526, 70075, 1, 0, 1);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 48526 AND `SourceEntry` = 70015 AND `ElseGroup` = 0 AND `ConditionTypeOrReference` = 9 AND `ConditionValue1` = 24503;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 48526 AND `SourceEntry` = 70075;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 48526, 70075, 0, 0, 9, 0, 24503, 0, 0, 0, 0, '', 'Parked Bilgewater Buccaneer - Fourth and Goal shredder while 24503 taken'),
(18, 48526, 70075, 0, 1, 9, 0, 28414, 0, 0, 0, 0, '', 'Parked Bilgewater Buccaneer - Fourth and Goal shredder while 28414 taken');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 70015;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 70015, 0, 0, 31, 0, 3, 48526, 0, 0, 0, '', 'Necessary Roughness: Summon Bilgewater Buccaneer - at the parked shredder');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 69993;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 69993, 0, 0, 31, 0, 3, 37114, 0, 0, 0, '', 'Throw Footbomb - hits Steamwheedle Sharks only');
UPDATE `creature_template` SET `VehicleId` = 0 WHERE `entry` = 48526;
UPDATE `creature_template` SET `VehicleId` = 579 WHERE `entry` = 37213;
UPDATE `creature_template` SET `spell2` = 0 WHERE `entry` = 37179;
UPDATE `creature_template` SET `npcflag` = 0 WHERE `entry` = 37203;
UPDATE `creature_template` SET `ScriptName` = 'npc_kezan_steamwheedle_shark' WHERE `entry` = 37114;
UPDATE `creature_template_addon` SET `auras` = '70086 89476' WHERE `entry` = 37203;
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 37114;
UPDATE `creature` SET `position_x` = -8385.2, `position_y` = 1482.47, `position_z` = 126.73 WHERE `guid` = 338297 AND `id` = 37203;
DELETE FROM `creature` WHERE `id` = 37114 AND `guid` BETWEEN 146735090 AND 146735101;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37106 AND `source_type` = 0 AND `id` IN (0, 1, 2);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37203 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(37203, 0, 0, 0, '', 8, 0, 100, 0, 70052, 0, 0, 0, 0, 33, 37203, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Fourth and Goal Target - On Spellhit Kick Footbomb - Quest Credit (invoker)');
DELETE FROM `spell_script_names` WHERE `spell_id` = 70051 AND `ScriptName` = 'spell_kezan_fourth_and_goal_kick';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(70051, 'spell_kezan_fourth_and_goal_kick');
DELETE FROM `spell_area` WHERE `spell` = 81019 AND `area` = 4822 AND `quest_start` IN (24503, 28414);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(81019, 4822, 24503, 24503, 0, 0, 0, 0, 2, 1, 74, 11),
(81019, 4822, 28414, 28414, 0, 0, 0, 0, 2, 1, 74, 11);
-- The parked shredder is seen only from Report for Tryouts (24488) rewarded until Give Sassy the News (24520) is (KB1 H-7):
-- TDB 4.4.2 / 12.1.0 48526 addon aura 90366 "Necessary Roughness: Spawned Bilgewater Buccaneer Invisibility" (invisibility
-- type 12) and MoP spell_area 80818 "Detect: Quest Invis Zone 4" (detection type 12) in area 4822, 24488 status 64 to
-- 24520 status 11. Legion: 48526 addon auras '' and no spell_area for 80818 anywhere (so no CheckLocation clash).
UPDATE `creature_template_addon` SET `auras` = '90366' WHERE `entry` = 48526;
DELETE FROM `spell_area` WHERE `spell` = 80818 AND `area` = 4822 AND `quest_start` = 24488;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(80818, 4822, 24488, 24520, 0, 0, 0, 0, 2, 1, 64, 11);
