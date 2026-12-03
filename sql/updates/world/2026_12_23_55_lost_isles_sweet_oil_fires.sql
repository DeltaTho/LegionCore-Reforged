-- The Lost Isles (25207 Good-bye, Sweet Oil): the oil platform's fires burn only once the Big Red Button is pressed.
-- Port/adapt of MoP (ledger 148). Sourced: 25207 completion text ("a lot of things caught on fire"); TDB 12.1 has all
-- 63 Good-bye Sweet Oil Fire 202614 in phase 184 only. MoP hid them with GO invisibility type 4 plus spell_area 73893 from 25207;
-- Legion's GameObject has no data-driven invisibility (only trap stealth, GameObject.cpp:354-361), so a phase bit of their own is
-- used instead.
-- Legion today: 19 fires in mask 32768 and 44 in mask 65535. All 63 are visible as soon as the lumber yard phase (73756, 32768)
-- starts at 25184, before the platform is reached or the button is pressed.
-- Mechanism: the player's mask = phase_definitions mask | phase aura masks (PhaseMgr.cpp:291-295). Definition 4 of zone 4720 adds
-- 131072, a bit that no spawn on map 648 uses (creatures OR to 131071, gameobjects to 65535), from 25207 complete or rewarded until
-- Victory! 25265 is taken. That is the same end as LP's draft 70 gives definition 3 (phase 184) and the aura switch to 185.
-- PhaseMgr recalculates 100 ms after a status change of a quest that a source-23 condition names (PhaseMgr.cpp:132-152).
-- Type 14 = CONDITION_QUEST_NONE (Victory! not taken), as in LP's draft 70.
DELETE FROM `phase_definitions` WHERE `zoneId` = 4720 AND `entry` = 4;
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(4720,4,131072,'',0,0,0,0,'Good-bye, Sweet Oil: the oil platform burns from 25207 complete until Victory! is taken');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 4720 AND `SourceEntry` = 4;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,4720,4,0,0,28,0,25207,0,0,0,0,'','Lost Isles: platform fires - Good-bye, Sweet Oil complete'),
(23,4720,4,0,0,14,0,25265,0,0,0,0,'','Lost Isles: platform fires - until Victory! is taken'),
(23,4720,4,0,1,8,0,25207,0,0,0,0,'','Lost Isles: platform fires - Good-bye, Sweet Oil rewarded'),
(23,4720,4,0,1,14,0,25265,0,0,0,0,'','Lost Isles: platform fires - until Victory! is taken');
UPDATE `gameobject` SET `phaseMask` = 131072 WHERE `id` = 202614 AND `map` = 648 AND `phaseMask` IN (32768, 65535);
