-- Silverpine Forest: the kill-quest targets of 26998, 27073 and 26989 walk about instead of standing frozen.
-- Cause: every Silverpine (zone 130) spawn of these entries had MovementType 0 and spawndist 0; no creature_addon path, formation,
-- pool, game_event or per-guid SmartAI touches them (checked 2026-11-30), and none of the entries has a script or entry SmartAI that
-- depends on standing still. Movement comes from the spawn row only (Creature::LoadFromDB -> m_defaultMovementType).
-- Source: TDB 12.1, spawn by spawn: each of ours matched to the nearest spawn of the entry within 6 yd, and only those on a
-- MovementType 1 spawn move, with TDB's wander distance (cap 10): Vile Fin Oracle 96/96 and Tidehunter 72/72 (wander 10),
-- Bloodfang Scavenger 18/20 (wander 10; one sits on a TDB path, one has no sniffed twin: both stay), Worgen Renegade 30 of 50 (33 matched, wander 5, 3 of them twins removed in 2026_12_11_20;
-- the other 17 are unmatched or on
-- static TDB spawns). MoP moves all four entries too (Renegade wander 3).
-- Renegades and the Forsaken Troopers 44791/44792 sit in pairs at 0-3 yd (60 troopers, none moving, none scripted in Legion, MoP or
-- via SmartAI; TDB sets ScriptNames the tree does not have). The troopers stay put; a wandering Renegade walks into one and the
-- default AI starts the fight (hostile both ways, factions 2207 vs 2213).

-- 1908 Vile Fin Oracle, wander 10 (quest 26998 kill targets): 96
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1908 AND `guid` IN
(128754,128759,128760,128762,128767,128769,128770,128771,128772,128776,128782,128786,128787,128788,128789,128790,
128793,128796,128799,128912,128914,128916,128918,128919,128920,128922,128925,128926,128932,128933,128936,128938,
128939,128940,128942,128943,128948,128950,128951,128955,128957,128958,128960,128962,128963,128969,128970,128973,
128975,128976,128977,128979,128980,128981,128982,129129,129138,129141,129142,129143,129144,129145,129146,129147,
129148,129150,129151,129152,129154,129156,129158,129160,129166,129167,129168,129171,129310,129311,129312,129316,
129317,129318,129319,129322,129323,129324,129325,129326,129327,129328,129329,129330,129331,129333,129335,129337);

-- 1768 Vile Fin Tidehunter, wander 10 (quest 26998 kill targets): 72
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=1768 AND `guid` IN
(128755,128756,128757,128758,128761,128768,128773,128774,128775,128777,128778,128779,128780,128781,128783,128784,
128785,128791,128792,128794,128795,128797,128798,128800,128911,128913,128915,128917,128921,128923,128924,128931,
128937,128941,128944,128945,128946,128952,128953,128956,128959,128961,128964,128968,128971,128972,128974,128978,
128983,129130,129131,129132,129133,129134,129136,129137,129149,129153,129155,129157,129159,129161,129164,129165,
129169,129315,129320,129321,129332,129334,129336,131852);

-- 44547 Bloodfang Scavenger, wander 10 (quest 27073 kill targets): 18
UPDATE `creature` SET `MovementType`=1,`spawndist`=10 WHERE `id`=44547 AND `guid` IN
(128835,128838,128844,128845,129010,129012,129020,129027,129033,129037,129052,129058,129066,129072,129082,129230,
129233,129239);

-- 44793 Worgen Renegade, wander 5 (quest 26989 kill targets): 30
UPDATE `creature` SET `MovementType`=1,`spawndist`=5 WHERE `id`=44793 AND `guid` IN
(129288,129366,129367,129372,129374,129444,129445,129447,129451,129454,129499,129502,129504,129508,129514,129516,
129518,129520,129528,129529,129530,129531,129532,129534,129539,129540,129541,344068,344080,344086);
