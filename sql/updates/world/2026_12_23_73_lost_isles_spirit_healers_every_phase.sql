-- The Lost Isles: a ghost finds a spirit healer at the 14 graveyards in every quest phase, the victory phase (185) included.
-- Spirit Healer 6491 x14 had mask 65535 (170-184). Retail: default phase 169, seen in every state. As MoP's 6491 line.
UPDATE `creature` SET `phaseMask` = 4294967295 WHERE `id` = 6491 AND `map` = 648 AND `zoneId` = 4720 AND `phaseMask` = 65535;
