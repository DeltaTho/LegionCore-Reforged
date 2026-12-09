-- Azshara: each of the zone's seven rares comes back 8 hours after a kill, not two minutes.
-- Legion: Varo'then's Ghost 6118 (98630), Antilos 6648 (99295), Lady Sesspira 6649 (100370), General Fangferror 6650
-- (98802), Gatekeeper Rageroar 6651 (99187), The Evalcharr 8660 (99120) and Scalebeard 13896 (100298) are each spawned
-- once, unpooled, on the TDB 12.1.0 spot, with spawntimesecs 120: the generic timer left where nobody set one.
-- (MoP had up to five old points per rare and pooled them: Legion has no such copies, nothing to pool.)
-- Respawn: 8 h (28800 s), the user's ruling for rares (Hinterlands 2026_11_19_63, Western Plaguelands 2026_11_20_85,
-- EPL, Searing Gorge, Burning Steppes, Swamp of Sorrows); mop_world has 28800 on all seven. No measured 7.x value exists.
-- Legion rows overwritten: creature.spawntimesecs 120 -> 28800 on these seven spawns. Kept: spots and everything else.
UPDATE `creature` SET `spawntimesecs` = 28800 WHERE (`guid`,`id`) IN ((98630,6118),(99295,6648),(100370,6649),(98802,6650),(99187,6651),(99120,8660),(100298,13896));
-- Their sniffed pace (port-diff "speeds differ from TDB", STRONG: TDB 12.1.0 and 4.4.2 agree; Legion's are UWOW base
-- values): Gatekeeper Rageroar 6651 walk 1 -> 0.666668; Varo'then's Ghost 6118 walk 1 -> 1.11111; The Evalcharr 8660
-- walk 1.1 -> 1.4 and run 1.14286 -> 1.42857. Legion rows overwritten: these three creature_template speed columns.
UPDATE `creature_template` SET `speed_walk` = 0.666668 WHERE `entry` = 6651;
UPDATE `creature_template` SET `speed_walk` = 1.11111 WHERE `entry` = 6118;
UPDATE `creature_template` SET `speed_walk` = 1.4, `speed_run` = 1.42857 WHERE `entry` = 8660;
