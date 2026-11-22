-- Burning Steppes, Assault on Dreadmaul Rock (28320 A / 28454 H) and Glory Amidst Chaos (28321 A / 28455 H): who sees the
-- Blackrock army. Zone 46's unified design (gate, dossier E): staging by server phasemask bits, each definition's mask = bit | 0x1
-- (a player's own summons inherit 0x1 and stay visible to everyone and see the unphased world; masks are never sent to the
-- client); phase ids only where a spell gives one: 341 "Assault on Dreadmaul Rock - Cinematic" (the cutscene ranks 48414),
-- granted by the start spell 89947's own PHASE aura, no row here.
-- 0x4000000 ("Assault on Dreadmaul Rock 1", 342 on MoP): the Blackrock Invaders 48432 that fight, while the Assault
-- is held. 0x8000000 ("Assault on Dreadmaul Rock 2", 346 on MoP): the cowering and the posed dead invaders and Hellmondath's
-- corpse 48655, while the Assault or Glory Amidst Chaos is held and not during the cutscene.
-- Before: zone 46 had definitions 1 (base) and 2 (Done Nothing Wrong) only; Legion's 98 invaders stood at mask 65535 for everyone.
-- Sourced: 89947's PHASE 341 (7.3.5 DB2); no TDB spawns an invader (the army exists for the Assault). The stage names are
-- ours (older Phase.dbc dumps; the 7.3.5 Phase DB2 holds only ID and Flags).
-- Ours (MoP plan K13 and the user's rulings of 2026-11-20): the windows and the bits.
-- Flags 0: a definition without a phase id sends its flags as the client's phase-shift flags (the last active non-zero wins,
-- PhaseMgr.cpp:384-385); 16 would replace the base definition's 24 while the quest is held. 0 leaves 46/1's 24.
-- PhaseMgr re-runs these definitions when 89947 lands and goes (RegisterPhasingAuraEffect: a PHASE aura with a phase id).
DELETE FROM `phase_definitions` WHERE `zoneId`=46 AND `entry` IN (30,31);
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(46,30,67108865,'',0,0,0,0,'Burning Steppes - Assault on Dreadmaul Rock 1 (mask 0x4000000): the Blackrock Invaders that fight, while the Assault is held'),
(46,31,134217729,'',0,0,0,0,'Burning Steppes - Assault on Dreadmaul Rock 2 (mask 0x8000000): cowering and posed dead invaders, Hellmondath''s corpse; Assault or Glory held, not in the cutscene');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=46 AND `SourceEntry` IN (30,31);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,46,30,0,0,9,0,28320,0,0,0,0,'','Assault 1 (mask 0x4000000): Assault on Dreadmaul Rock (A) in the log (incomplete)'),
(23,46,30,0,1,28,0,28320,0,0,0,0,'','Assault 1 (mask 0x4000000): Assault on Dreadmaul Rock (A) in the log (complete)'),
(23,46,30,0,2,9,0,28454,0,0,0,0,'','Assault 1 (mask 0x4000000): Assault on Dreadmaul Rock (H) in the log (incomplete)'),
(23,46,30,0,3,28,0,28454,0,0,0,0,'','Assault 1 (mask 0x4000000): Assault on Dreadmaul Rock (H) in the log (complete)'),
(23,46,31,0,0,9,0,28320,0,0,0,0,'','Assault 2 (mask 0x8000000): Assault on Dreadmaul Rock (A) in the log (incomplete)'),
(23,46,31,0,0,1,0,89947,1,0,1,0,'','Assault 2 (mask 0x8000000): and not in the cutscene (89947 effect 1, PHASE 341)'),
(23,46,31,0,1,28,0,28320,0,0,0,0,'','Assault 2 (mask 0x8000000): Assault on Dreadmaul Rock (A) in the log (complete)'),
(23,46,31,0,1,1,0,89947,1,0,1,0,'','Assault 2 (mask 0x8000000): and not in the cutscene (89947 effect 1, PHASE 341)'),
(23,46,31,0,2,9,0,28454,0,0,0,0,'','Assault 2 (mask 0x8000000): Assault on Dreadmaul Rock (H) in the log (incomplete)'),
(23,46,31,0,2,1,0,89947,1,0,1,0,'','Assault 2 (mask 0x8000000): and not in the cutscene (89947 effect 1, PHASE 341)'),
(23,46,31,0,3,28,0,28454,0,0,0,0,'','Assault 2 (mask 0x8000000): Assault on Dreadmaul Rock (H) in the log (complete)'),
(23,46,31,0,3,1,0,89947,1,0,1,0,'','Assault 2 (mask 0x8000000): and not in the cutscene (89947 effect 1, PHASE 341)'),
(23,46,31,0,4,9,0,28321,0,0,0,0,'','Assault 2 (mask 0x8000000): Glory Amidst Chaos (A) in the log (incomplete)'),
(23,46,31,0,4,1,0,89947,1,0,1,0,'','Assault 2 (mask 0x8000000): and not in the cutscene (89947 effect 1, PHASE 341)'),
(23,46,31,0,5,28,0,28321,0,0,0,0,'','Assault 2 (mask 0x8000000): Glory Amidst Chaos (A) in the log (complete)'),
(23,46,31,0,5,1,0,89947,1,0,1,0,'','Assault 2 (mask 0x8000000): and not in the cutscene (89947 effect 1, PHASE 341)'),
(23,46,31,0,6,9,0,28455,0,0,0,0,'','Assault 2 (mask 0x8000000): Glory Amidst Chaos (H) in the log (incomplete)'),
(23,46,31,0,6,1,0,89947,1,0,1,0,'','Assault 2 (mask 0x8000000): and not in the cutscene (89947 effect 1, PHASE 341)'),
(23,46,31,0,7,28,0,28455,0,0,0,0,'','Assault 2 (mask 0x8000000): Glory Amidst Chaos (H) in the log (complete)'),
(23,46,31,0,7,1,0,89947,1,0,1,0,'','Assault 2 (mask 0x8000000): and not in the cutscene (89947 effect 1, PHASE 341)');
