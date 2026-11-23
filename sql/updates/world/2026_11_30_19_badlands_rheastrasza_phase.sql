-- Rhea's Camp: Rheastrasza 46655 is seen from Rhea Revealed's credit until The Venerable Doctor Blam is handed in.
--
-- Before this Rheastrasza stood in phase mask 2 with nothing in zone 3 giving a player that mask (no phase definition, no
-- spell_area): nobody ever saw her. Rhea Revealed 27769's credit was hers (SmartAI 46655 id 0: UPDATE -> CALL_KILLEDMONSTER
-- 46654 to players within 20 yd), but her player search only finds players sharing a mask bit with her
-- (WorldObjectListSearcher -> InSamePhase(mask), GridNotifiersImpl.h:293-300), so the quest could never be completed, and The
-- Venerable Doctor Blam 27772, which only she starts, could never be taken: the zone's chain stopped here.
-- Now a zone-3 definition (Legion's model, as Burning Steppes R8 / Swamp of Sorrows R2: mask bit|0x1, flags 0, no phase id)
-- adds mask 0x2 inside Rhea's Camp 5519 while 27769 is complete or rewarded and 27772 not yet rewarded. Rhea herself hides at
-- the credit through her quest invisibility (2026_11_30_18), so the player sees Rheastrasza where Rhea stood; the credit itself
-- now comes from Rhea's script (npc_badlands_rhea, 2026_11_30_20).
-- Sourced: the reveal ("Rhea turns into Rheastrasza, a full grown red dragon", wiki 27769 notes); Rheastrasza ends 27769 and
--   starts 27772 (both TDBs); MoP shows her the same way (spell_area 59073 in 5519, 27769 complete/rewarded .. 27772 not rewarded).
-- Ours: the Legion mechanism (a definition instead of MoP's phase aura 59073, whose phase id 170 would also go to the client and
--   whose mask 2 alone hides the rest of the camp), entry 10, bit 0x2 (Rheastrasza's own; the other zone-3 mask-2 spawns, Spawn
--   of Chaos 200450 / Spirit of Rooster 200460 in area 5322, are outside the area condition).
-- Legion's Rheastrasza row (id 0: UPDATE -> CALL_KILLEDMONSTER 46654 on players within 20 yd) stays, with a 2 s repeat instead of
-- every AI update (its repeat was 0). It finds only players already shown her (credited), but the action rewards the group
-- (RewardPlayerAndGroupAtEvent): a group member in reward range who holds 27769 in progress is credited by it, without Rhea's
-- 7 s. Kept as Legion's group credit.

DELETE FROM `phase_definitions` WHERE `zoneId` = 3 AND `entry` = 10;
INSERT INTO `phase_definitions` (`zoneId`, `entry`, `phasemask`, `phaseId`, `PreloadMapID`, `VisibleMapID`, `UiWorldMapAreaID`, `flags`, `comment`) VALUES
(3, 10, 3, '', 0, 0, 0, 0, 'Badlands - Rhea''s Camp: Rheastrasza 46655 (mask 0x2) from Rhea Revealed 27769 complete until The Venerable Doctor Blam 27772 is rewarded');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 3 AND `SourceEntry` = 10;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(23, 3, 10, 0, 0, 28, 0, 27769, 0, 0, 0, 0, '', 'Badlands Rheastrasza phase - Rhea Revealed complete'),
(23, 3, 10, 0, 0, 23, 0, 5519, 0, 0, 0, 0, '', 'Badlands Rheastrasza phase - in Rhea''s Camp'),
(23, 3, 10, 0, 0, 8, 0, 27772, 0, 0, 1, 0, '', 'Badlands Rheastrasza phase - The Venerable Doctor Blam not rewarded'),
(23, 3, 10, 0, 1, 8, 0, 27769, 0, 0, 0, 0, '', 'Badlands Rheastrasza phase - Rhea Revealed rewarded'),
(23, 3, 10, 0, 1, 23, 0, 5519, 0, 0, 0, 0, '', 'Badlands Rheastrasza phase - in Rhea''s Camp'),
(23, 3, 10, 0, 1, 8, 0, 27772, 0, 0, 1, 0, '', 'Badlands Rheastrasza phase - The Venerable Doctor Blam not rewarded');

UPDATE `smart_scripts` SET `event_param3` = 2000, `event_param4` = 2000 WHERE `entryorguid` = 46655 AND `source_type` = 0 AND `id` = 0 AND `event_type` = 60;
