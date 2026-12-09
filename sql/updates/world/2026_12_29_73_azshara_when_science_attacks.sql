-- Azshara, Secret Lab: When Science Attacks (14308). Legion adaptation of MoP (ledger row 129), dossier B4 row 4.
-- UWOW's rows credited and despawned (a fire was back after spawntimesecs 120 + corpse time, nine fires for eight);
-- the interns' one text group mixed thanks with an on-fire line, and their rows 5-6 (data 3 1, SET_FACTION on text
-- over) were dead. Now as on MoP: nothing despawns, a fire goes out and burns again 30 s later, a rescued intern
-- thanks, is hidden after 4 s and burns again 26 s later; the spray counts only on what burns.
-- The fires' unit_flags 0x2000300 (TDB) come from F2's draft 2026_12_30_66; this file does not depend on them.
-- The timed lists run with timer type 2 (always): a fire or intern that is attacked meanwhile still relights on time.

-- Fires 36025: TDB 12.1 has the aura 68277 Burnination (periodic 68278 Fire Bad) in the template addon (F2 hand-off H-12).
-- Faction stays 2160 (TDB 168): a hostile faction buys nothing on an immune trigger and 2160 has cost nothing so far.
UPDATE `creature_template_addon` SET `auras` = '52855 65734 68277' WHERE `entry` = 36025;
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 36025 AND `source_type` = 0) OR (`entryorguid` = 3602500 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36025,0,0,0,8,0,100,0,68283,0,0,0,80,3602500,2,0,0,0,0,1,0,0,0,0,0,0,0,'Secret Lab Fires - On Spellhit Extinguish while burning - Run Script'),
(3602500,9,1,0,0,0,100,0,0,0,0,0,33,36025,0,0,0,0,0,7,0,0,0,0,0,0,0,'Secret Lab Fires - Script - Kill credit to the Fireliminator''s user'),
(3602500,9,2,0,0,0,100,0,0,0,0,0,28,68277,0,0,0,0,0,1,0,0,0,0,0,0,0,'Secret Lab Fires - Script - Remove Burnination (out: no second credit)'),
(3602500,9,3,0,0,0,100,0,0,0,0,0,28,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,'Secret Lab Fires - Script - Remove fire visual'),
(3602500,9,4,0,0,0,100,0,0,0,0,0,28,65734,0,0,0,0,0,1,0,0,0,0,0,0,0,'Secret Lab Fires - Script - Remove smoke visual'),
(3602500,9,5,0,0,0,100,0,30000,30000,0,0,75,52855,0,0,0,0,0,1,0,0,0,0,0,0,0,'Secret Lab Fires - Script - After 30 s the fire visual again'),
(3602500,9,6,0,0,0,100,0,0,0,0,0,75,65734,0,0,0,0,0,1,0,0,0,0,0,0,0,'Secret Lab Fires - Script - Smoke visual again'),
(3602500,9,7,0,0,0,100,0,0,0,0,0,75,68277,0,0,0,0,0,1,0,0,0,0,0,0,0,'Secret Lab Fires - Script - Burnination again (can be put out again)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 1 AND `SourceEntry` = 68278;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 36025 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,68278,0,0,32,0,16,0,0,0,0,'','Fire Bad (Secret Lab Fires) burns players only'),
(22,1,36025,0,0,1,1,68277,0,0,0,0,'','Secret Lab Fires - the spray counts only while the fire burns (Burnination)');

-- Research Interns 36061. The template addon keeps 68294 Immolation (TDB 12.1 has it there too), so all eleven burn,
-- the three at the Southern Rocketway Terminus included (MoP took those three out by guid: question M2, not ported).
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 36061 AND `source_type` = 0) OR (`entryorguid` = 3606100 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36061,0,0,0,11,0,100,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Research Intern - On Respawn - Set Run'),
(36061,0,1,0,8,0,100,0,68283,0,0,0,80,3606100,2,0,0,0,0,1,0,0,0,0,0,0,0,'Research Intern - On Spellhit Extinguish while burning - Run Script'),
(36061,0,2,0,1,0,40,0,5000,20000,20000,40000,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Research Intern - Out of Combat while burning - On-fire shout'),
(36061,0,3,0,11,0,100,0,0,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Research Intern - On Respawn - Visible (killed while hidden after a rescue)'),
(36061,0,4,0,38,0,100,0,1,1,10000,10000,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Research Intern - On Data 1 1 (core delivered, from Automated Lab Transport) - Say'),
(3606100,9,1,0,0,0,100,0,0,0,0,0,33,36061,0,0,0,0,0,7,0,0,0,0,0,0,0,'Research Intern - Script - Kill credit to the Fireliminator''s user'),
(3606100,9,2,0,0,0,100,0,0,0,0,0,28,68294,0,0,0,0,0,1,0,0,0,0,0,0,0,'Research Intern - Script - Remove Immolation (rescued: no second credit)'),
(3606100,9,3,0,0,0,100,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Research Intern - Script - Rescue line'),
(3606100,9,4,0,0,0,100,0,4000,4000,0,0,47,0,0,0,0,0,0,1,0,0,0,0,0,0,0,'Research Intern - Script - Hidden after 4 s'),
(3606100,9,5,0,0,0,100,0,26000,26000,0,0,75,68294,0,0,0,0,0,1,0,0,0,0,0,0,0,'Research Intern - Script - 26 s later on fire again'),
(3606100,9,6,0,0,0,100,0,0,0,0,0,47,1,0,0,0,0,0,1,0,0,0,0,0,0,0,'Research Intern - Script - Visible again');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceEntry` = 36061 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,36061,0,0,1,1,68294,0,0,0,0,'','Research Intern - the spray counts only while it burns (Immolation)'),
(22,3,36061,0,0,1,1,68294,0,0,0,0,'','Research Intern - the on-fire shout only while it burns (Immolation)');
DELETE FROM `creature_text` WHERE `CreatureID` = 36061;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`comment`) VALUES
(36061,0,0,'The goggles! They do nothing!',12,0,100,0,0,0,36117,'Research Intern - on fire'),
(36061,0,1,'Fire ... FIRE!',12,0,100,0,0,0,36118,'Research Intern - on fire'),
(36061,0,2,'Again with the flames and the hurt.',12,0,100,0,0,0,36119,'Research Intern - on fire'),
(36061,0,3,'This whole place is gonna blow!',12,0,100,0,0,0,36120,'Research Intern - on fire'),
(36061,0,4,'This is one of our less productive colossal disasters.',12,0,100,0,0,0,36121,'Research Intern - on fire'),
(36061,0,5,'I''m on fire. Note that in the logs!',12,0,100,0,0,0,36122,'Research Intern - on fire'),
(36061,0,6,'My flesh!',12,0,100,0,0,0,36123,'Research Intern - on fire'),
(36061,1,0,'Thank you, thank you!',12,0,100,0,0,0,36128,'Research Intern - rescued'),
(36061,1,1,'Whew, thanks! I''m going to check and see if these results are repeatable.',12,0,100,0,0,0,36130,'Research Intern - rescued'),
(36061,1,2,'I should really try to burst into flames less often.',12,0,100,0,0,0,36131,'Research Intern - rescued'),
(36061,1,3,'Make a note: Fire bad.',12,0,100,0,0,0,36132,'Research Intern - rescued'),
(36061,1,4,'Hurry - save the others!',12,0,100,0,0,0,36133,'Research Intern - rescued'),
(36061,1,5,'I''m gonna go find some ointment.',12,0,100,0,0,0,36136,'Research Intern - rescued'),
(36061,1,6,'That wasn''t as bad as it looked.',12,0,100,0,0,0,36137,'Research Intern - rescued'),
(36061,2,0,'Wow - is that refined Azsharite?',12,0,100,0,0,0,36162,'Research Intern - core delivered'),
(36061,2,1,'I never thought I''d see such a pure sample.',12,0,100,0,0,0,36163,'Research Intern - core delivered');
