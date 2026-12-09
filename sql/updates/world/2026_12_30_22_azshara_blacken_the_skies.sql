-- Azshara (Legion port, scope C3), Blacken the Skies 24430: data. Works without the wind rider script (dossier brief E1).
-- Not here (deferred): the wind rider's area-limit script (brief E1) and its warning text 44533; the quest is completable without them.
-- MoP (2026_12_16_62), (_64, data part), adapted to Legion's rows. (_63) is already Legion's state.
--
-- 1. The explosion bunnies 36654 (16 Legion spawns: 7 at the command center, 4 on the northern tower, 5 on the southern).
--    Legion's five rows (read 2026-12-08): the bunny hit by Bomb Explosion 69370 told its neighbours, cast 69118, gave the
--    kill credit 36906 to the bomber and despawned for 6 s + its 10 s respawn; event_flags 1 (once per spawn life).
--    Kept from Legion: 69118 'Idle .25 sec - Explode' as the blast (MoP cast the generic 62987), the Data 1 1 signal and
--    the credit by invoker (a vehicle caster credits its riders, SmartScript.cpp:1157).
--    Changed: the credit only from the seven command-center spawns (the objective is 'Command Center Bombed'; any tower
--    bunny gave it), the building burns for 60 s (Wowhead 2010-11-28, 2012-05-16; 52855 as MoP) instead of the bunny
--    vanishing, 3 s cooldowns instead of the despawn as the reset. A per-guid script replaces the entry script for that
--    spawn, so the seven carry the common rows too.
--    Removes: smart_scripts 36654/0/0-4 (Legion's own, replaced by the rows below).
--    The bunnies' unit_flags 0x2000300 are in F2's 2026_12_30_66.
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `entryorguid` IN (36654,-97958,-97952,-97959,-97956,-97950,-97985,-97951);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36654,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,1,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 1 1 (other bunnies within 30 yd)'),
(36654,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 1 1 (self)'),
(36654,0,2,3,38,0,100,0,1,1,3000,3000,0,11,69118,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 1 1 - Cast ''Idle .25 sec - Explode'''),
(36654,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(36654,0,4,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event 1 (fire out after 60 s)'),
(36654,0,5,0,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event 1 - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-97958,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,1,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 1 1 (other bunnies within 30 yd)'),
(-97958,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 1 1 (self)'),
(-97958,0,2,3,38,0,100,0,1,1,3000,3000,0,11,69118,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 1 1 - Cast ''Idle .25 sec - Explode'''),
(-97958,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-97958,0,4,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event 1 (fire out after 60 s)'),
(-97958,0,5,0,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event 1 - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-97958,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber'),
(-97952,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,1,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 1 1 (other bunnies within 30 yd)'),
(-97952,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 1 1 (self)'),
(-97952,0,2,3,38,0,100,0,1,1,3000,3000,0,11,69118,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 1 1 - Cast ''Idle .25 sec - Explode'''),
(-97952,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-97952,0,4,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event 1 (fire out after 60 s)'),
(-97952,0,5,0,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event 1 - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-97952,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber'),
(-97959,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,1,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 1 1 (other bunnies within 30 yd)'),
(-97959,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 1 1 (self)'),
(-97959,0,2,3,38,0,100,0,1,1,3000,3000,0,11,69118,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 1 1 - Cast ''Idle .25 sec - Explode'''),
(-97959,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-97959,0,4,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event 1 (fire out after 60 s)'),
(-97959,0,5,0,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event 1 - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-97959,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber'),
(-97956,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,1,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 1 1 (other bunnies within 30 yd)'),
(-97956,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 1 1 (self)'),
(-97956,0,2,3,38,0,100,0,1,1,3000,3000,0,11,69118,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 1 1 - Cast ''Idle .25 sec - Explode'''),
(-97956,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-97956,0,4,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event 1 (fire out after 60 s)'),
(-97956,0,5,0,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event 1 - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-97956,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber'),
(-97950,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,1,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 1 1 (other bunnies within 30 yd)'),
(-97950,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 1 1 (self)'),
(-97950,0,2,3,38,0,100,0,1,1,3000,3000,0,11,69118,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 1 1 - Cast ''Idle .25 sec - Explode'''),
(-97950,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-97950,0,4,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event 1 (fire out after 60 s)'),
(-97950,0,5,0,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event 1 - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-97950,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber'),
(-97985,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,1,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 1 1 (other bunnies within 30 yd)'),
(-97985,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 1 1 (self)'),
(-97985,0,2,3,38,0,100,0,1,1,3000,3000,0,11,69118,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 1 1 - Cast ''Idle .25 sec - Explode'''),
(-97985,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-97985,0,4,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event 1 (fire out after 60 s)'),
(-97985,0,5,0,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event 1 - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-97985,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber'),
(-97951,0,0,1,8,0,100,0,69370,0,3000,3000,0,45,1,1,0,0,0,0,11,36654,30,0,0,0,0,0,0,'Light and Magic Bunny - On Spellhit ''Bomb Explosion'' - Set Data 1 1 (other bunnies within 30 yd)'),
(-97951,0,1,0,61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Set Data 1 1 (self)'),
(-97951,0,2,3,38,0,100,0,1,1,3000,3000,0,11,69118,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Data Set 1 1 - Cast ''Idle .25 sec - Explode'''),
(-97951,0,3,4,61,0,100,0,0,0,0,0,0,11,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Cast ''Cosmetic - Low Poly Fire (with Sound)'''),
(-97951,0,4,0,61,0,100,0,0,0,0,0,0,67,1,60000,60000,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - Linked - Create Timed Event 1 (fire out after 60 s)'),
(-97951,0,5,0,59,0,100,0,1,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Light and Magic Bunny - On Timed Event 1 - Remove Aura ''Cosmetic - Low Poly Fire'''),
(-97951,0,6,0,8,0,100,0,69370,0,0,0,0,33,36906,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Light and Magic Bunny (command center) - On Spellhit ''Bomb Explosion'' - Kill Credit ''Talrendis Command Center'' to the bomber');

-- 2. Bomb Explosion 69370: effect 0 (dummy, 30 yd) and effect 1 (damage 6749 in 7.3.5, 10 yd) are both
--    TARGET_UNIT_DEST_AREA_ENTRY with no condition rows: the damage fell on everything under the bomb. As MoP: the dummy
--    reaches the bunnies, the damage the Glaive Throwers.
--    Mounting 69328 effect 1 (dummy on entries within 10 yd of the clicker): the Grounded Wind Rider only.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (69370, 69328);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,69370,0,0,31,0,3,36654,0,0,0,'','Bomb Explosion (effect 0, dummy) - only the explosion bunnies'),
(13,2,69370,0,0,31,0,3,36890,0,0,0,'','Bomb Explosion (effect 1, damage) - only Talrendis Glaive Throwers'),
(13,2,69328,0,0,31,0,3,36900,0,0,0,'','Mounting (effect 1, dummy) - only the Grounded Wind Rider');

-- 3. The Grounded Wind Rider's click: with the quest in the log, complete or not (Legion: QUESTTAKEN 9 is "incomplete" only,
--    ConditionMgr.cpp:165-183; MoP used QUESTSTATE 47, which is TERRAIN_SWAP in Legion). A pilot shot down with both
--    objectives done can fly back. Removes: conditions 18/36900/69328 ElseGroup 1 type 9 (Legion's row, kept as ElseGroup 0).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36900 AND `SourceEntry` = 69328;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,36900,69328,0,0,9,0,24430,0,0,0,0,'','Grounded Wind Rider - spellclick with Blacken the Skies in progress'),
(18,36900,69328,0,1,28,0,24430,0,0,0,0,'','Grounded Wind Rider - spellclick with Blacken the Skies complete, not handed in');

-- TDB 12.1 = 4.4.2 = MoP: IMMUNE_TO_PC and speed_run 1.38571 on the Grounded Wind Rider (Legion 0 / 1.14286, a UWOW base
-- value). npcflag: SPELLCLICK only (TDB 0 with the flag from the click row at load; Legion's QUESTGIVER bit 2 has no quest
-- behind it). F1 H-7.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 256, `speed_run` = 1.38571, `npcflag` = 16777216 WHERE `entry` = 36900;

-- 4. Nobody but the summoner rides: the click row let any player into seat 1 of somebody else's wind rider (neither TDB has
--    the row; Mounting seats the summoner by itself, SpellEffects.cpp:4023-4045). Removes: npc_spellclick_spells
--    36793/46598 and the SPELLCLICK | QUESTGIVER npcflag 0x1000002 that went with it (TDB 12.1 and MoP: 0).
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 36793 AND `spell_id` = 46598;
UPDATE `creature_template` SET `npcflag` = 0 WHERE `entry` = 36793 AND `npcflag` = 16777218;

-- Talrendis Glaive Thrower: walk speed as both TDBs (Legion 1.2). Its dormant SmartAI is switched on by F2's 2026_12_30_69.
UPDATE `creature_template` SET `speed_walk` = 1 WHERE `entry` = 36890;
