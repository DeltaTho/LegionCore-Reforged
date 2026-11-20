-- Searing Gorge, the Slag Pit workshop: the ninth Dark Iron Digmaster walks his sniffed spot at the west end of the workshop; no
-- third and fourth Dark Blacksmith stand there.
-- Legion: Digmaster 178732 (47533) stands 9 yd off any TDB spot, beside the pair on TDB 359780/359781; Dark Blacksmiths 178752 and
-- 179109 (47535) stand 6.7 yd apart at the west end (-6628,-1314), where TDB 4.4.2 = 12.1.0 has one Digmaster, 359786 (wander 5),
-- and no Blacksmith: the TDB's eight Blacksmith spots are the eight workshop spots, all held after file _66.
-- Sourced: TDB 359786 (47533 at -6627.24 -1317.59 208.743, wander 5 yd, MovementType 1). Respawn kept at Legion's 300 s as the
-- other workshop spawns.
-- Legion rows overwritten: creature 178732 position -> TDB 359786, spawndist 3 -> 5. Removed: creature 178752 and 179109 (47535;
-- no addon, pool, game event, formation, linked respawn, guid SmartAI row or condition; no other section's draft names them).
DELETE FROM `creature` WHERE (`guid`,`id`) IN ((178752,47535),(179109,47535));
UPDATE `creature` SET `position_x`=-6627.24, `position_y`=-1317.59, `position_z`=208.743, `orientation`=4.7611, `spawndist`=5, `MovementType`=1 WHERE `guid`=178732 AND `id`=47533;
