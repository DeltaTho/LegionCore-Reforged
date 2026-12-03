-- The Lost Isles: the Slave Pits phase (184) ends when Victory! is taken, so Gallywix's platform shows one cast.
-- Legion phases the zone with the "Quest Phase 01-10" auras (spell_area, area 4720) plus three phase_definitions rows.
-- Definition 3 (mask 32768 = phase 184, "TheSlavePits") came on at 25213 The Slave Pits complete and never ended. Quest
-- Phase 09 (73756, the same mask) ends when 25265 Victory! is taken and Quest Phase 10 (74025, 65536 = 185) starts, but the
-- definition kept 32768, so from 25265 on the player saw both casts at once (mask 98304): Gallywix 243044 and the hostile
-- Gallywix 146736042, the 184 Brute Bodyguards and Orc Battlesworn among the victory crowd, panthers and Venom Spitters on
-- their 185 copies. Now the definition also needs 25265 not taken (QUEST_NONE: rewarded counts as taken), in both of its
-- else groups: the same switch point as the auras (Sassy 242898, phase 184, offers 25265; Thrall 243122, phase 185, takes it).
-- Adds rows only; each is deleted by its full key first.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 4720 AND `SourceEntry` = 3 AND `SourceId` = 0
  AND `ElseGroup` IN (0, 1) AND `ConditionTypeOrReference` = 14 AND `ConditionTarget` = 0 AND `ConditionValue1` = 25265
  AND `ConditionValue2` = 0 AND `ConditionValue3` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
  `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 4720, 3, 0, 0, 14, 0, 25265, 0, 0, 0, 0, '', 'Lost Isles: phase 184 (Slave Pits) only until Victory! is taken'),
(23, 4720, 3, 0, 1, 14, 0, 25265, 0, 0, 0, 0, '', 'Lost Isles: phase 184 (Slave Pits) only until Victory! is taken');
