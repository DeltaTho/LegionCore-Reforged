-- Silverpine Forest, the Dalaran Crater: the portals between the Sepulcher and the crater (Relios the Relic Keeper, Ley Energies, Practical Vengeance)
-- Legion has neither portal: the Portal to Dalaran Crater by Dalar Dawnweaver at the Sepulcher (45731) and the Portal to
-- the Sepulcher in the crater (45732) were never spawned, have no spellclick and no destination, so the crater quests
-- meant the long walk to Alterac. Spawn them where mop_world has them (LoA's layout, VerifiedBuild 0;
-- no TDB has a spawn of either), let a click cast their spells
-- (85317/85318, teleport to a database destination: npc_spellclick_spells as mop_world and TDB-era LoA), and send each
-- one to the other one's spot (no sniff has the destinations: ours, as on MoP b179e298 986_32).
-- They carry Apply Quest Invis Zone 13 (85319, mop_world template addon) and Detect: Quest Invis Zone 13 (85320) is given
-- at the Sepulcher (228) and in the crater (279), the two areas of its area group, once Dalar Dawnweaver is completed or
-- handed in, or while Practical Vengeance is in the log (bounds ours, as on MoP 986_64). A row on zone 130 (MoP's) would
-- only be tried when entering Silverpine, where the spell's area group refuses it.

DELETE FROM `creature` WHERE `guid` IN (146943001,146943002);
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,`position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`MovementType`,`unit_flags`) VALUES
(146943001,45731,0,130,228,1,1,'',34645,0,452.427,1465.43,125.141,1.06465,300,0,0,0),
(146943002,45732,0,267,279,1,1,'',34252,0,294.061,377.439,-63.9923,0,300,0,0,0);

DELETE FROM `creature_template_addon` WHERE `entry` IN (45731,45732);
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(45731,0,0,65536,1,0,'85319'),
(45732,0,0,65536,1,0,'85319');

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (45731,45732);
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`,`add_npc_flag`) VALUES
(45731,85317,1,0,1),
(45732,85318,1,0,1);

DELETE FROM `spell_target_position` WHERE `id` IN (85317,85318);
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(85317,0,294.061,377.439,-63.9923,0),       -- Portal to Dalaran Crater: at the Portal to the Sepulcher
(85318,0,452.427,1465.43,125.141,1.06465);  -- Portal to the Sepulcher: at the Portal to Dalaran Crater, by Dalar Dawnweaver

DELETE FROM `spell_area` WHERE `spell`=85320 AND `area` IN (228,279);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(85320,228,27476,0,0,0,0,0,2,1,66,0),
(85320,279,27476,0,0,0,0,0,2,1,66,0),
(85320,228,27483,0,0,0,0,0,2,1,10,0),
(85320,279,27483,0,0,0,0,0,2,1,10,0);
