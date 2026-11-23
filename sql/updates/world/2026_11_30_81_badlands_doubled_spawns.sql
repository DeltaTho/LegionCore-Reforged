-- Badlands: one Shadowforge dwarf or Stonevault trogg per spot on the Uldaman approach, and one Spirit Healer per graveyard,
-- instead of two of the same mob standing inside each other (0.3-2.5 yd) or two healers a few yards apart.
-- Legion (read 2026-11-22): the zone's spawns are TDB 12.1.0's layout (every entry's count equals the TDB box but these), except
--   the Uldaman approach (areas 1517 / 1897), which carries a second copy on many sniffed spots: Shadowforge Surveyor 4844 48
--   spawns (TDB 31), Ruffian 4845 26 (17), Digger 4846 49 (46), Stonevault Rockchewer 4851 18 (13); plus the 600 s extra layer
--   152569 / 153093 (4844) and 153094 (Ridge Huntress 2732) stacked on a sniffed 4844 / 2732 at Uldaman's gate.
--   Method (as MoP's 2026_11_20_33, rebuilt on Legion's own guids, never MoP's): each Legion spawn of the group 4844/4845/4846
--   (and 4851, 2732) is matched 1:1 to the nearest TDB 12.1.0 spawn of the group within 5 yd; an unmatched spawn standing within
--   2.5 yd of another spawn of the group goes; of two unmatched copies on one spot the lower guid stays (95869 kept, 123746
--   goes). 26 dwarves, troggs and the one huntress go; 4844 -> 35, 4845 -> 18, 4846 -> 47, 4851 -> 16, 2732 -> 29; Stonevault Cave Hunter 4856 (20
--   against 17) has no stacked copy and is left. Unmatched spawns that stand alone (123745, 123758, 123769, 123798, 123797,
--   123749) are left: they double nothing.
-- Spirit Healers 6491: south graveyard 145908 (60 s, 1.5 yd from TDB 340868) and 145972 (600 s, 3.3 yd off, 4.8 yd from 145908);
--   the eastern graveyard's 145971 (600 s) stands on TDB 259369 (0.0 yd) and 145916 (60 s) 9.2 yd from it. The copies off the TDB
--   spot go (as SoS 2026_11_29_84, BS 2026_11_27_81 and SG 2026_11_24_64 did). 145938 (New Kargath) and 145973 stay.
-- Sourced: the TDB 12.1.0 layout (which spawn stands on a sniffed spot). Ours: which of two stacked copies goes.
-- Legion rows removed: creature 95867, 95870, 95873, 95875, 123735, 123743, 123746, 123747, 123750, 123751, 123752, 123765,
--   123767, 123768, 123780, 123787, 123789, 123790, 123791, 123792, 123794, 123795, 123856, 152569, 153093, 153094, 145916, 145972
--   (each with its entry). None has a creature_addon, pool, game event, formation or guid smart_scripts row (queried).
DELETE FROM `creature` WHERE `guid` IN (95867,95870,95873,95875,123743,123747,123752,123765,123780,123790,123791,152569,153093) AND `id`=4844;
DELETE FROM `creature` WHERE `guid` IN (123735,123746,123751,123767,123789,123792,123794,123795) AND `id`=4845;
DELETE FROM `creature` WHERE `guid` IN (123750,123768) AND `id`=4846;
DELETE FROM `creature` WHERE `guid` IN (123787,123856) AND `id`=4851;
DELETE FROM `creature` WHERE `guid`=153094 AND `id`=2732;
DELETE FROM `creature` WHERE `guid` IN (145916,145972) AND `id`=6491;
