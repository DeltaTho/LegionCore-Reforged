-- Azshara: Xylem's Asylum 14299 - offered after the three trials; Xylem's Retreat leads to the Bear's Head portal hub,
-- with a portal back to the Arcane Pinnacle.
-- Legion had no spawn of Xylem's Retreat 201606 at all (Xylem says "I have opened the portal to my retreat" and nothing
-- is there), no destination for its spell 69953 Tower Portal, no Bear's Head hub 201604 and no way back; the quest was
-- offered with no previous quest.
-- Positions: MoP's rows (201606 guids 183686 / 183688, hub 170679; neither TDB has them). Waning Sanity on the hub and the
-- arrival point are MoP's own choice (2026_12_15_40), kept.
-- The retreat is phased (cosmetic phase 2270, Phase.db2 flags 0x14, used by no other spawn, definition or spell_phase
-- row) instead of MoP's invisibility type 5 + 69952: a cosmetic id does not make the holder's summons phased
-- (Object.cpp IsPhaseUnphased / OnlyCosmeticPhases), so the definition can be zone-wide. A portal stone's detection
-- (68694-68696, section S-B2a) hides it again: the phase is recalculated on those auras by spell_azshara_stone_detection_rephase.
-- 1. 69953 Tower Portal (effect 252 TELEPORT_L, TARGET_DEST_DB): without a row Spell.cpp:1242-1256 teleports in place.
DELETE FROM `spell_target_position` WHERE `id` = 69953;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(69953,1,3781.4,-4612.3,227.3,5.94);

-- 2. Spawns (new guids 25960600-25960603).
DELETE FROM `gameobject` WHERE `guid` BETWEEN 25960600 AND 25960603;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25960600,201606,1,16,4801,1,1,'2270',4937.39,-6471.46,161.63,1.885,0,0,0.809016,0.587786,300,255,1),   -- Xylem's Retreat, summit of the Arcane Pinnacle
(25960601,201606,1,16,1224,1,1,'2270',3878.93,-4867.44,152.04,4.7473,0,0,-0.694658,0.71934,300,255,1),   -- Xylem's Retreat, foot of Bear's Head (on 207425, Legion guid 35032)
(25960602,201604,1,16,1224,1,1,'',3778.55,-4611.37,227.25,-0.794123,0,0,-0.38671,0.922201,300,255,1),     -- Bear's Head Portal (hub, decor)
(25960603,195681,1,16,1224,1,1,'2270',3778.55,-4611.37,227.7,-0.794123,0,0,-0.38671,0.922201,300,255,1);  -- Waning Sanity on the hub: back to the Pinnacle (66827; its destination row is B2's)

-- 3. Who sees them: Xylem's Asylum in the log, complete or rewarded (the portals serve 14389-14391 too).
--    flags 0: no server-side flag is needed, and the client keeps the phase-shift flags of the zone's definition 4
--    (24): PhaseMgr.cpp:384-385 sends the flags of the last active definition with non-zero flags.
DELETE FROM `phase_definitions` WHERE `zoneId` = 16 AND `entry` = 30;
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(16,30,0,'2270',0,0,0,0,'Azshara - Xylem''s Retreat portals (Xylem''s Asylum taken, complete or rewarded)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 16 AND `SourceEntry` = 30;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,16,30,0,0,9,0,14299,0,0,0,0,'','Azshara phase 2270 - Xylem''s Asylum taken'),
(23,16,30,0,0,1,0,68694,0,0,1,0,'','Azshara phase 2270 - no See Shadow Portal (a stone hides the retreat, B2)'),
(23,16,30,0,0,1,0,68695,0,0,1,0,'','Azshara phase 2270 - no See Fire Portal (a stone hides the retreat, B2)'),
(23,16,30,0,0,1,0,68696,0,0,1,0,'','Azshara phase 2270 - no See Frost Portal (a stone hides the retreat, B2)'),
(23,16,30,0,1,28,0,14299,0,0,0,0,'','Azshara phase 2270 - Xylem''s Asylum complete'),
(23,16,30,0,1,1,0,68694,0,0,1,0,'','Azshara phase 2270 - no See Shadow Portal (a stone hides the retreat, B2)'),
(23,16,30,0,1,1,0,68695,0,0,1,0,'','Azshara phase 2270 - no See Fire Portal (a stone hides the retreat, B2)'),
(23,16,30,0,1,1,0,68696,0,0,1,0,'','Azshara phase 2270 - no See Frost Portal (a stone hides the retreat, B2)'),
(23,16,30,0,2,8,0,14299,0,0,0,0,'','Azshara phase 2270 - Xylem''s Asylum rewarded'),
(23,16,30,0,2,1,0,68694,0,0,1,0,'','Azshara phase 2270 - no See Shadow Portal (a stone hides the retreat, B2)'),
(23,16,30,0,2,1,0,68695,0,0,1,0,'','Azshara phase 2270 - no See Fire Portal (a stone hides the retreat, B2)'),
(23,16,30,0,2,1,0,68696,0,0,1,0,'','Azshara phase 2270 - no See Frost Portal (a stone hides the retreat, B2)');

-- 4. Gate: all three trials rewarded (user ruling U10 = MoP question Q4; quest-checks C5).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` = 14299;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14299,0,0,8,0,14300,0,0,0,0,'','Xylem''s Asylum requires The Trial of Fire'),
(19,0,14299,0,0,8,0,24478,0,0,0,0,'','Xylem''s Asylum requires The Trial of Frost'),
(19,0,14299,0,0,8,0,24479,0,0,0,0,'','Xylem''s Asylum requires The Trial of Shadow');

-- 5. Xylem's Image 36361 gives the retreat portal back (MoP 2026_12_15_45 step 3, ids kept; B2's draft 51 leaves Legion's
--    id 2, the accept line): on accepting 14299 and on a greeting with 14299 taken, complete or rewarded he takes the
--    three stone detections off the player. MoP's cast of 69952 is not ported (the portal is phased here). The phase is
--    re-evaluated by spell_azshara_stone_detection_rephase (aura changes do not notify PhaseMgr).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36361 AND `source_type` = 0 AND `id` BETWEEN 10 AND 15;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36361,0,10,11,19,0,100,0,14299,0,0,0,28,68694,0,0,0,0,0,7,0,0,0,0,0,0,0,'Image of Archmage Xylem - On Quest Accepted Xylem''s Asylum - Remove See Shadow Portal From Invoker'),
(36361,0,11,12,61,0,100,0,0,0,0,0,28,68695,0,0,0,0,0,7,0,0,0,0,0,0,0,'Image of Archmage Xylem - Linked - Remove See Fire Portal From Invoker'),
(36361,0,12,0,61,0,100,0,0,0,0,0,28,68696,0,0,0,0,0,7,0,0,0,0,0,0,0,'Image of Archmage Xylem - Linked - Remove See Frost Portal From Invoker'),
(36361,0,15,11,64,0,100,0,0,0,0,0,28,68694,0,0,0,0,0,7,0,0,0,0,0,0,0,'Image of Archmage Xylem - On Gossip Hello - Remove See Shadow Portal From Invoker (Xylem''s Asylum taken or done)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 16 AND `SourceEntry` = 36361 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,16,36361,0,0,9,0,14299,0,0,0,0,'','Image of Archmage Xylem - greeting shows the retreat portal again: Xylem''s Asylum taken'),
(22,16,36361,0,1,28,0,14299,0,0,0,0,'','Image of Archmage Xylem - greeting shows the retreat portal again: Xylem''s Asylum complete'),
(22,16,36361,0,2,8,0,14299,0,0,0,0,'','Image of Archmage Xylem - greeting shows the retreat portal again: Xylem''s Asylum rewarded');

-- 6. The stone detections recalculate the player's phases when they come and go (PhaseMgr is told of quest, area and
--    zone changes only). A second script beside S-B2a's spell_azshara_see_trial_portal on the same spells.
DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_azshara_stone_detection_rephase';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(68694,'spell_azshara_stone_detection_rephase'),
(68695,'spell_azshara_stone_detection_rephase'),
(68696,'spell_azshara_stone_detection_rephase');
