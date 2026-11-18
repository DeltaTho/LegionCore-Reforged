-- The Hinterlands, Shadra'Alor: Shadra the Venom Queen (26419 Horde, 26532 Alliance). Accepting the quest at the Deathstalker or the
-- Wildhammer Lookout (or its "I'm ready to face Shadra!" option while the quest is in the log) brings one Shadra out of the lake on
-- her walk to the shore; Darkcleric Marnal and four Deathstalker Bodychoppers, or Gryphon Master Talonaxe and four Wildhammer
-- Spirithunters, charge her there (zone_hinterlands_shadra.cpp: npc_hinterlands_shadra, npc_hinterlands_shadra_lookout).
-- Legion before:
--  * a permanent Shadra on the lake bed (creature 11751354, 120 s respawn, a lone hand-added spawn: no TDB spawns her) that anyone
--    could kill without the quest;
--  * UWOW's SmartAI on the lookouts (43299 ids 0-3, 43298 ids 0-3): on accept, a second Shadra at the shore (no walk out of the
--    lake), three Darkcleric Marnals (Horde) or three Spirithunters and no Talonaxe (Alliance), summons with no despawn (MANUAL_DESPAWN
--    duration 0 becomes DEAD_DESPAWN): every accept, re-accept or second player added another set, and a Shadra nobody killed stayed.
--  * no PvP flag or sheath on the helpers, IMMUNE_TO_PC missing on the Bodychoppers, Spirithunters and Talonaxe; 43016/43018 without
--    level scaling (level 35 next to a scaled Shadra); Shadra on the generic AI; no target condition on Taunt Pulse.
-- Sourced: TDB 4.4.2/12.1.0 (no spawn of 43007/43016/43018/43213/43215; unit_flags 256 on 43016/43213/43215, 0 on 43018; template
-- addon SheathState 1 / PvPFlags 1 on all four; the lookouts' unit_flags 768; Shadra's Poison/Slowing Poison/Web rows; the
-- Spirithunter's Rend/Battle Shout rows); Legion's own creature_template_scaling of 43213/43215 (VerifiedBuild 25996).
-- Ours: the 30-60 scaling of 43016/43018 (as the Alliance pair), IMMUNE_TO_NPC on the lookouts (so one side's helpers can't start a
-- fight with the other side's lookout, as a 2010 comment describes; TDB has it), and the script.
-- Removes: creature 11751354 (the static Shadra); smart_scripts 43298 and 43299 source 0 ids 0-3 (replaced by the C++ lookout).
-- Overwrites: creature_template ScriptName of 43298/43299 ('' -> npc_hinterlands_shadra_lookout; AIName SmartAI kept, now with no
-- rows) and unit_flags |0x200; AIName/ScriptName of 43007 ('' -> SmartAI / npc_hinterlands_shadra); unit_flags of 43016, 43213,
-- 43215 (0 -> 256). Kept: Legion's helper factions (43213/43215 1802), 43018's and 43213's evade-despawn SmartAI row 0, 43016's
-- creature_template_spell list (summoned with no AIName it runs the generic AI, which casts it), 43018's unit_flags 0 (TDB).
DELETE FROM `creature` WHERE `guid`=11751354 AND `id`=43007;

-- Lookouts: the C++ instead of UWOW's summon rows
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (43298,43299) AND `source_type`=0 AND `id` IN (0,1,2,3);
UPDATE `creature_template` SET `ScriptName`='npc_hinterlands_shadra_lookout', `unit_flags`=`unit_flags`|0x200 WHERE `entry` IN (43298,43299);

-- Shadra: C++ derived from SmartAI; her abilities as the TDBs
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='npc_hinterlands_shadra' WHERE `entry`=43007;
DELETE FROM `smart_scripts` WHERE `entryorguid`=43007 AND `source_type`=0 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43007,0,0,0,'',0,0,100,0,2000,4500,15000,20000,0,11,13298,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shadra - In Combat - Cast Poison'),
(43007,0,1,0,'',0,0,100,0,6000,9000,22000,26000,0,11,7992,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shadra - In Combat - Cast Slowing Poison'),
(43007,0,2,0,'',9,0,100,0,0,10,9000,10000,0,11,28991,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shadra - Within 0-10 Range - Cast Web');

-- Helpers (summoned by the script): weapons out and PvP-flagged; the Bodychoppers, Spirithunters and Talonaxe not attackable by
-- players; the Horde pair scales like the Alliance pair
UPDATE `creature_template` SET `unit_flags`=256 WHERE `entry` IN (43016,43213,43215);
DELETE FROM `creature_template_addon` WHERE `entry` IN (43016,43018,43213,43215);
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(43016,0,0,0,257,0,''),
(43018,0,0,0,257,0,''),
(43213,0,0,0,257,0,''),
(43215,0,0,0,257,0,'');
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (43016,43018);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(43016,30,60,0,0,0,0),
(43018,30,60,0,0,0,0);
DELETE FROM `smart_scripts` WHERE `entryorguid`=43213 AND `source_type`=0 AND `id` IN (1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43213,0,1,0,'',0,0,100,0,2000,4500,12000,12500,0,11,11977,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Wildhammer Spirithunter - In Combat - Cast Rend'),
(43213,0,2,0,'',0,0,100,0,8000,9000,120000,125000,0,11,32064,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Wildhammer Spirithunter - In Combat - Cast Battle Shout');

-- Shadra Taunt Aura 82121 (given by the script to the helpers' leader) pulses Taunt Pulse 82122 (effect 0 THREAT, UNIT_NEARBY_ENTRY)
-- at Shadra only
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=82122;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,82122,0,0,31,0,3,43007,0,0,0,'','Taunt Pulse - target Shadra');
