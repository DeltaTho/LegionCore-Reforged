-- The Lost Isles: the victory fireworks on Gallywix's platform burn only in the victory phase (185).
-- Firework Launcher 202664 x16 and the firework emitters 203266-203277 x110 ("G_Firework01Red - Quest Phase 10") had mask
-- 65535 = phases 170-184, every phase but their own. TDB 12.1: PhaseId 185 only. Bit 65536 = Quest Phase 10 (74025).
UPDATE `gameobject` SET `phaseMask` = 65536 WHERE `map` = 648 AND `zoneId` = 4720 AND `phaseMask` = 65535
  AND `id` IN (202664, 203266, 203267, 203268, 203269, 203270, 203271, 203272, 203273, 203274, 203275, 203276, 203277);
