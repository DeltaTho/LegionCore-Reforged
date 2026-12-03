-- Lost Isles L6a (triage draft, lands only with the C++ of event brief E-3; L6b hand-off H-4): the Ultimate Footbomb Uniform
-- is lost when its driver strays from the fight (25251). Port/adapt of MoP 24060194 (ledger 263).
-- Sourced: 25251 comment 2013-12-25 [+6] ("a message that you need to return to the Slave Pits if you stray too far, and you get
-- about 15-20 seconds before you lose the suit"); BroadcastText 39579 "Return to the Slave Pits or the Gallywix Docks, or forfeit
-- your footbomb uniform!" (7.3.5 hotfixes_legion; MoP wrote its own wording); DB2 69513 "Final Confrontation: Out of Bounds Exit
-- Controller" (identical in 7.3.5, never cast).
-- Legion: 39598 (VehicleId 696) has no AIName and no ScriptName, so it gets the default VehicleAI and nothing limits it.
-- The hand-in exit (MoP's second half) is L6b's draft 61 (Sassy id 10); it is not duplicated here.
UPDATE `creature_template` SET `ScriptName` = 'npc_lost_isles_ultimate_footbomb_uniform' WHERE `entry` = 39598 AND `ScriptName` = '' AND `AIName` = '';
DELETE FROM `creature_text` WHERE `CreatureID` = 39598 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(39598,0,0,'Return to the Slave Pits or the Gallywix Docks, or forfeit your footbomb uniform!',42,0,100,0,0,0,39579,0,0,0,'Ultimate Footbomb Uniform - driver out of bounds (boss whisper)');
