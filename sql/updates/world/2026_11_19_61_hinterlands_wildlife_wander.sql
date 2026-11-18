-- The Hinterlands: the wilderness mobs wander around their spots instead of standing frozen in place: snapjaws on the Overlook
-- Cliffs beach, the Silvermane wolves, the owlbeasts, razorbeaks, Shadraspawn Venomspitters and the Altar of Zul trolls.
-- Legion: zone 47 has 1018 standing spawns and 155 wanderers and no patrol path. Every spawn below (The Reak: 1.1 yd) stands within 1 yd of a TDB 4.4.2
-- spawn of the same entry (TDB 12.1.0 is identical here), i.e. it is the same spawn with its movement dropped: the TDBs have 695
-- wanderers and 52 patrols in the zone box. Sourced: TDB wander_distance with MovementType 1, per spawn.
-- Only the areas outside the three quest hubs (Revantusk/Skulk Rock, Jintha'Alor/Shadra'Alor/Hiri'watha, Aerie Peak/Stormfeather/
-- Quel'Danil): their spawns are in 2026_11_19_65. Critters (Deer, Hare, Brown Marmot, Maggot, Spider, Cockroach) keep Legion's values.
-- Overwrites Legion rows: creature.spawndist/MovementType (0/0 today) of the 308 guids listed (307 + The Reak); nothing else.
-- Saltwater Snapjaw 2505: 79 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2505 AND `guid` IN (104027,104028,104030,104032,104033,104034,104035,104036,104037,104038,104039,104040,104041,104042,104043,104044,104045,104046,104047,104048,104051,104052,104053,104054,104055,104056,104057,104058,104059,104060,104061,104062,104063,104064,104065,104066,104067,104068,104069,104070,104071,104072,104073,104074,104075,104076,104077,104078,104079,104080,104081,104082,104083,104084,104085,104086,104087,104088,104089,104091,104092,104093,104097,104107,104108,104109,104110,104111,104112,104138,104140,104141,104142,104143,104144,104145,104149,104150,104152);
-- Vilebranch Axe Thrower 2639: 9 spawns, TDB wander 5 yd
UPDATE `creature` SET `spawndist`=5,`MovementType`=1 WHERE `id`=2639 AND `guid` IN (103319,103320,103323,103326,103332,103354,103369,103401,103412);
-- Vilebranch Witch Doctor 2640: 1 spawns, TDB wander 2 yd
UPDATE `creature` SET `spawndist`=2,`MovementType`=1 WHERE `id`=2640 AND `guid` IN (103361);
-- Trained Razorbeak 2657: 6 spawns, TDB wander 15 yd
UPDATE `creature` SET `spawndist`=15,`MovementType`=1 WHERE `id`=2657 AND `guid` IN (103120,103123,103127,103133,103150,103151);
-- Razorbeak Gryphon 2658: 3 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2658 AND `guid` IN (103288,103292,103339);
-- Mangy Silvermane 2923: 19 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2923 AND `guid` IN (103073,103090,103091,103092,103094,103095,103097,103098,103099,103100,103108,103110,103111,103112,103115,103118,103119,103121,103944);
-- Silvermane Wolf 2924: 3 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2924 AND `guid` IN (103141,103244,103251);
-- Silvermane Howler 2925: 24 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2925 AND `guid` IN (103262,103277,103285,103289,103295,103296,103307,103310,103311,103318,103336,103341,103353,103370,103371,103373,103374,103399,103422,103426,103439,103447,103466,103472);
-- Silvermane Stalker 2926: 38 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2926 AND `guid` IN (103866,103869,103888,103930,103931,103932,103933,103935,103936,103937,103938,103939,103957,103959,103960,103961,103968,103969,103971,103972,104002,104009,104010,104011,104012,104013,104014,104015,104016,104017,104018,104019,104020,104021,104022,104023,104024,104029);
-- Vicious Owlbeast 2927: 18 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2927 AND `guid` IN (103128,103130,103134,103140,103169,103170,103171,103172,103191,103243,103249,103253,103255,103257,103258,103260,103261,103267);
-- Primitive Owlbeast 2928: 33 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2928 AND `guid` IN (103265,103269,103271,103272,103273,103275,103276,103278,103279,103280,103282,103290,103291,103294,103299,103300,103301,103303,103304,103306,103309,103312,103316,103337,103340,103342,103351,103355,103386,103413,103414,103423,103469);
-- Savage Owlbeast 2929: 40 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2929 AND `guid` IN (103437,103445,103446,103448,103450,103451,103453,103454,103455,103458,103460,103461,103462,103463,103467,103470,103471,103478,103479,103480,103482,103484,103519,103522,103534,103535,103536,103537,103539,103540,103597,103736,103738,103739,103740,103741,103743,103746,103757,103758);
-- Vilebranch Scalper 4466: 8 spawns, TDB wander 5 yd
UPDATE `creature` SET `spawndist`=5,`MovementType`=1 WHERE `id`=4466 AND `guid` IN (103322,103327,103333,103334,103358,103408,103409,103433);
-- Vilebranch Soothsayer 4467: 11 spawns, TDB wander 5 yd
UPDATE `creature` SET `spawndist`=5,`MovementType`=1 WHERE `id`=4467 AND `guid` IN (103321,103329,103330,103356,103360,103362,103363,103366,103402,103405,103411);
-- Shadraspawn Venomspitter 42913: 15 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=42913 AND `guid` IN (103375,103376,103388,103390,103391,103394,103396,103398,103416,103417,103428,103429,103434,103435,103438);
-- The Reak 8212 (rare, Skulk Rock): Legion 103551 stands 1.1 yd from TDB 250028, which wanders 5 yd.
UPDATE `creature` SET `spawndist`=5,`MovementType`=1 WHERE `id`=8212 AND `guid`=103551;
