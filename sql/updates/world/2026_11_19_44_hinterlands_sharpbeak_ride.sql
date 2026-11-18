-- The Hinterlands, Steelwing camp: "I need to get to the top of Jintha'Alor. Time to ride Sharpbeak!" at Doran Steelwing puts the player
-- on Sharpbeak, who flies them up to the summit terrace of Jintha'Alor; clicking Sharpbeak at the summit flies them back down to the
-- camp. Needs the npc_sharpbeak script (zone_hinterlands_sharpbeak.cpp) and Doran's menu from 2026_11_19_43.
-- Legion before: Doran had no menu (gossip_menu_id 0) and no AI; Sharpbeak 44776 at the summit already had spellclick 94120 (the ride
-- back, as the TDBs), but 94120's vehicle 51125 and the camp vehicle 43161 had VehicleId 0, so the summon seated nobody
-- (SpellEffects.cpp SUMMON_CATEGORY_VEHICLE returns when !IsVehicle()).
-- Sourced: TDB 4.4.2 and 12.1: Doran's option (menu 11716, broadcast 44810) and SmartAI on it, 43161/51125 VehicleId 1434, ScriptName
-- npc_sharpbeak, faction 694, unit_flags 33554440 (TDB 12.1; 4.4.2 has 33554432 without the 0x8 bit, which Legion sets on every
-- player's minion anyway, Unit::SetMinion), run speed 3.23333, template addon AnimTier 3 (flying) and SheathState 1; spells
-- 80657 / 94120 (7.3.5: summon 43161 / 51125 with SummonProperties 161, control 4 vehicle, permanent) and Vehicle 1434 (7.3.5: one
-- seat 9415, flags 0x4010800B: no exit at will, no control); Wowhead: Sharpbeak flies you up "whenever you need (just talk to Doran
-- Steelwing)"; no quest gate (TDBs have none).
-- Legion translation: the TDB SmartAI casts 83486 on the player ("Force Cast"), whose effect 160 Legion handles as TRIGGER_SPELL_4:
-- Doran himself would cast 80657 and ride the gryphon (Spell::EffectTriggerSpell casts from m_caster). So Doran's row makes the
-- player cast 80657 directly: action 85 INVOKER_CAST, cast flag 2 (triggered). speed_fly gets the TDB's 3.23333 too, because a
-- fly spline (MoveSmoothFlyPath, SetFly) moves at the flight speed. Ours: closing the gossip window first.
-- Legion numbers: event 62 GOSSIP_SELECT (menu 11716, option 0), 61 LINK; action 72 CLOSE_GOSSIP, 85 INVOKER_CAST; target 7 ACTION_INVOKER.
-- bytes1 50331648 = AnimTier 3 in byte 3; bytes2 1 = sheathed melee, no PvP bit (the vehicle takes its rider's faction at summon).
-- Alliance only (ours): Legion's spellclick row on 44776 (user_type 0 = anyone, as both TDBs, which have no condition either) now
-- really flies the clicker to the Alliance camp, so a condition source 18 TEAM 469 limits it to Alliance players
-- (Unit::HandleSpellClick checks it before the cast; 44776 has no AI, so nothing else answers the click). Doran's option needs no
-- gate: a Horde player can't talk to him (faction 694 is hostile to the Horde).
-- Overwrites creature_template of 43161/51125 (VehicleId 0, ScriptName '', faction 35, unit_flags 0, speeds 1.14286) and 43157 AIName
-- '' -> SmartAI; inserts template addons for 43161/51125, smart_scripts 43157 ids 0-1 and the source-18 condition on 44776/94120 (none existed). creature_template_movement
-- Flight 1 (gravity off) on 43161/51125 is Legion's own and stays.
UPDATE `creature_template` SET `VehicleId` = 1434, `ScriptName` = 'npc_sharpbeak', `faction` = 694, `unit_flags` = 33554440,
  `speed_run` = 3.23333, `speed_fly` = 3.23333 WHERE `entry` IN (43161,51125);
DELETE FROM `creature_template_addon` WHERE `entry` IN (43161,51125);
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(43161,0,0,50331648,1,0,''),
(51125,0,0,50331648,1,0,'');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 43157;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 43157 AND `source_type` = 0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(43157,0,0,1,'',62,0,100,0,11716,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Doran Steelwing - On Gossip Option 0 Selected - Close Gossip'),
(43157,0,1,0,'',61,0,100,0,0,0,0,0,0,85,80657,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Doran Steelwing - Linked - Invoker Cast ''Sharpbeak Taxi - Camp to Jintha''Alor''');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 44776 AND `SourceEntry` = 94120;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,44776,94120,0,0,6,0,469,0,0,0,0,'','Sharpbeak - the ride down to the Steelwing camp only for Alliance players');
