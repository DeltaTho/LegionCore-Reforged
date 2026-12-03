-- The Lost Isles: one Faceless of Ssssssss in 24868 Surrender or Else!. The static Faceless 38448 (guid 241144, mask 2048,
-- hanging at z 9 over the south islet) stood in phase 180 beside the one the quest's event summons (it rises, talks and is
-- killed; the objective counts entry 38448, so the summoned copy gives the credit). Deleted (no addon, formation, pool,
-- event, linked respawn, SmartAI or script names guid 241144). The void zone 38450 (241145, TDB 12.1 phase 180) stays.
-- Lands only with C-L3a's E1 (the event's summoned Faceless): today this static copy is 24868's only kill target.
DELETE FROM `creature` WHERE `guid` = 241144 AND `id` = 38448 AND `map` = 648;
