-- The Lost Isles, crash site: Geargrinder Gizmo sits on the shore (dossier L1, Legion-only 14239 #3).
-- Doc's first line is "Gizmo, what are you doing just sitting there?"; TDB 12.1 and 4.4.2 give the crash-site Gizmo
-- (253763 / 389369, same spot as Legion 243173) creature_addon auras '68327 91298' and sheath 1; the template addon too.
-- Legion's 243173 has no addon and its template addon no aura. Both spells exist in 7.3.5 (dummy auras, effect 6 aura 4).
-- Only this spawn: Legion's other Gizmos (mask 2048.. 65536, L2 and later scopes) are left alone (TDB gives 391455 '68327' only).
-- Idempotent: DELETE + INSERT on the guid.
DELETE FROM `creature_addon` WHERE `guid` = 243173;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(243173,0,0,0,1,0,'68327 91298');
