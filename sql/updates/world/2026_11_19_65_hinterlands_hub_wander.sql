-- The Hinterlands, quest hub areas: the mobs wander around their spots instead of standing frozen. Same rule and source as 2026_11_19_61 (TDB 4.4.2 = 12.1.0
-- wander per spawn, for Legion spawns within 1 yd of a TDB spawn of the entry). A (Revantusk 3317, Skulk Rock 351): 60 spawns;
-- B (Jintha'Alor 354, Hiri'watha 1885, Shadra'Alor 353): 128; C (Aerie Peak 348, Stormfeather 5323, Quel'Danil 350): 3.
-- Hub patrols are not here: Revantusk Watchers in 2026_11_19_62, Gammerita in 2026_11_19_02; the Jintha'Alor patrols, Wildhammer
-- Sentries, Howin Kindfeather and the Hiri'watha Deathguard stay as Legion has them (not drafted). Overwrites creature.spawndist/MovementType of the guids listed
-- (0/0 today, except Green Sludge 103554 at 7/1).
-- ===== A: Revantusk Village 3317, Skulk Rock 351 (60 spawns)
-- Saltwater Snapjaw 2505: 2 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2505 AND `guid` IN (104102,104161);
-- Green Sludge 2655: 20 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2655 AND `guid` IN (103487,103488,103495,103507,103513,103516,103517,103543,103553,103554,103558,103560,103562,103564,103568,103578,103582,103583,103585,103588);
-- Jade Ooze 2656: 27 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2656 AND `guid` IN (103490,103491,103492,103498,103501,103502,103508,103509,103510,103512,103544,103545,103546,103547,103549,103552,103559,103569,103570,103571,103577,103579,103580,103581,103584,103586,103587);
-- Savage Owlbeast 2929: 10 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2929 AND `guid` IN (103485,103515,103541,103589,103590,103592,103747,103748,103750,103751);
-- The Direglob 42592: 1 spawns, TDB wander 5 yd
UPDATE `creature` SET `spawndist`=5,`MovementType`=1 WHERE `id`=42592 AND `guid` IN (103497);
-- ===== B: Jintha'Alor 354, Hiri'watha 1885, Shadra'Alor 353 (128 spawns)
-- Vilebranch Witch Doctor 2640: 2 spawns, TDB wander 2 yd
UPDATE `creature` SET `spawndist`=2,`MovementType`=1 WHERE `id`=2640 AND `guid` IN (103848,103855);
-- Vilebranch Headhunter 2641: 5 spawns, TDB wander 2 yd
UPDATE `creature` SET `spawndist`=2,`MovementType`=1 WHERE `id`=2641 AND `guid` IN (103792,103850,103853,103858,103890);
-- Vilebranch Shadowcaster 2642: 9 spawns, TDB wander 2 yd
UPDATE `creature` SET `spawndist`=2,`MovementType`=1 WHERE `id`=2642 AND `guid` IN (103770,103773,103777,103788,103793,103796,103841,103846,103910);
-- Vilebranch Berserker 2643: 17 spawns, TDB wander 2 yd
UPDATE `creature` SET `spawndist`=2,`MovementType`=1 WHERE `id`=2643 AND `guid` IN (103771,103772,103774,103778,103781,103784,103785,103787,103790,103791,103799,103844,103849,103892,103894,103911,103913);
-- Vilebranch Hideskinner 2644: 11 spawns, TDB wander 2 yd
UPDATE `creature` SET `spawndist`=2,`MovementType`=1 WHERE `id`=2644 AND `guid` IN (103719,103723,103728,103794,103802,103808,103830,103832,103840,103905,103908);
-- Vilebranch Shadow Hunter 2645: 15 spawns, TDB wander 2 yd
UPDATE `creature` SET `spawndist`=2,`MovementType`=1 WHERE `id`=2645 AND `guid` IN (103716,103718,103720,103721,103724,103726,103732,103733,103798,103831,103834,103836,103843,103907,103909);
-- Vilebranch Blood Drinker 2646: 28 spawns, TDB wander 2 yd
UPDATE `creature` SET `spawndist`=2,`MovementType`=1 WHERE `id`=2646 AND `guid` IN (103601,103602,103606,103610,103615,103618,103620,103623,103689,103694,103711,103712,103734,103804,103805,103810,103811,103812,103818,103819,103821,103826,103827,103896,103897,103900,103902,103906);
-- Vilebranch Soul Eater 2647: 15 spawns, TDB wander 2 yd
UPDATE `creature` SET `spawndist`=2,`MovementType`=1 WHERE `id`=2647 AND `guid` IN (103607,103611,103613,103616,103619,103624,103706,103730,103735,103806,103807,103820,103825,103898,103901);
-- Vilebranch Aman'zasi Guard 2648: 2 spawns, TDB wander 2 yd
UPDATE `creature` SET `spawndist`=2,`MovementType`=1 WHERE `id`=2648 AND `guid` IN (103604,103605);
-- Vilebranch Wolf Pup 2680: 1 spawns, TDB wander 2 yd
UPDATE `creature` SET `spawndist`=2,`MovementType`=1 WHERE `id`=2680 AND `guid` IN (103847);
-- Vilebranch Raiding Wolf 2681: 2 spawns, TDB wander 5 yd
UPDATE `creature` SET `spawndist`=5,`MovementType`=1 WHERE `id`=2681 AND `guid` IN (103531,103532);
-- Silvermane Wolf 2924: 2 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2924 AND `guid` IN (103174,103187);
-- Silvermane Howler 2925: 1 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2925 AND `guid` IN (103283);
-- Vicious Owlbeast 2927: 6 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2927 AND `guid` IN (103175,103176,103190,103220,103221,103227);
-- Spawn of Shadra 42879: 2 spawns, TDB wander 6 yd
UPDATE `creature` SET `spawndist`=6,`MovementType`=1 WHERE `id`=42879 AND `guid` IN (103634,103687);
-- Vilebranch Zealot 43891: 10 spawns, TDB wander 5 yd
UPDATE `creature` SET `spawndist`=5,`MovementType`=1 WHERE `id`=43891 AND `guid` IN (103194,103195,103196,103197,103222,103223,103225,103239,103240,103241);
-- ===== C: Aerie Peak 348, Stormfeather Outpost 5323, Quel'Danil Lodge 350 (3 spawns)
-- Silvermane Wolf 2924: 1 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2924 AND `guid` IN (103246);
-- Vicious Owlbeast 2927: 2 spawns, TDB wander 8 yd
UPDATE `creature` SET `spawndist`=8,`MovementType`=1 WHERE `id`=2927 AND `guid` IN (103231,103252);
