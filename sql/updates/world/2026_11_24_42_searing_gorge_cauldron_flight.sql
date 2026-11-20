-- Searing Gorge: Operation: Stir the Cauldron 28052 can be done: the flight masters fly you into the Cauldron on the
-- Brotherhood Flying Machine, and the landing terrace is empty.
--
-- Legion before this file: neither Lanie Reed 2941 (Alliance) nor Grisha 3305 (Horde) had the flight option (menus 5967 / 5968
-- held only the taxi), the Brotherhood Flying Machine 47467 had VehicleId 0, no AI and no action bar, and nothing gave the
-- objective's credit (47467): the quest could not be completed by anyone. 65 static Cauldron Defenders 47470 stood on the
-- landing terrace (sniff copies of 88502's 60 s summon; neither TDB spawns 47470).
--
-- What the player sees now: with 28052 in the log (and afterwards until Welcome to the Brotherhood 28064 is rewarded, so the
-- flight can be taken back into the Cauldron during the Slag Pit quests) the flight master offers "I'm ready to take the
-- flight into the Cauldron!"; the taxi stays as it was. The flight itself is npc_searing_gorge_flying_machine (C++, see the
-- dossier's event brief): the machine flies down into the Cauldron, hovers over the terrace, the player gets the gun (Shoot
-- 88496) and the whisper, shoots the Cauldron Defenders that appear, gets the credit and is set down at the Slag Pit entrance.
--
-- Sourced: TDB gossip 5967 / 5968 option 1 (BroadcastText 47631), 88498 Summon Brotherhood Flying Machine (7.3.5 DB2:
-- SUMMON 47467 with SummonProperties 161, vehicle), VehicleId 1266 (DB2 Vehicle 1266: seats 8969 passenger / 8970 control +
-- cast), 88496 Shoot (4.4.2 creature_template_spell slot 0; Legion's own creature_template_spell row for 47467), the whisper
-- (Legion's sniffed creature_text 47467 group 3, BroadcastText 47787, RAID_BOSS_WHISPER: kept as it is, the script says it).
-- Ours: the condition window's upper bound (28064), the triggered cast (a mounted player is not refused).
-- Legion rows overwritten or removed (each named): creature_template 47467 VehicleId 0 -> 1266, ScriptName '' ->
-- npc_searing_gorge_flying_machine, spell1 0 -> 88496; creature 179151-179215 (the 65 static Cauldron Defenders; no
-- creature_addon rows). New: gossip_menu_option 5967/1, 5968/1, their conditions (15 and 22), smart_scripts 2941 / 3305 ids 3-4 (Legion's
-- ids 0-2, the aggro summons and yell, stay).
-- Idempotent: DELETE + INSERT of own keys, absolute UPDATEs.

DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (5967,5968) AND `OptionID` = 1;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(5967,1,0,'I''m ready to take the flight into the Cauldron!',47631,0,0,0,0,'',0,0),
(5968,1,0,'I''m ready to take the flight into the Cauldron!',47631,0,0,0,0,'',0,0);

-- Shown while 28052 is in the log (in progress or complete), or once it is rewarded until 28064 is rewarded
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (5967,5968) AND `SourceEntry` = 1)
  OR (`SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 4 AND `SourceEntry` IN (2941,3305) AND `SourceId` = 0);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,5967,1,0,0,9,0,28052,0,0,0,0,'','Lanie Reed - Cauldron flight while Operation: Stir the Cauldron is in progress'),
(15,5967,1,0,1,28,0,28052,0,0,0,0,'','Lanie Reed - or complete'),
(15,5967,1,0,2,8,0,28052,0,0,0,0,'','Lanie Reed - or rewarded ...'),
(15,5967,1,0,2,8,0,28064,0,0,1,0,'','Lanie Reed - ... until Welcome to the Brotherhood is rewarded'),
(15,5968,1,0,0,9,0,28052,0,0,0,0,'','Grisha - Cauldron flight while Operation: Stir the Cauldron is in progress'),
(15,5968,1,0,1,28,0,28052,0,0,0,0,'','Grisha - or complete'),
(15,5968,1,0,2,8,0,28052,0,0,0,0,'','Grisha - or rewarded ...'),
(15,5968,1,0,2,8,0,28064,0,0,1,0,'','Grisha - ... until Welcome to the Brotherhood is rewarded'),
-- the same window on the option's SmartAI row (Legion runs sGossipSelect before it checks the menu)
(22,4,2941,0,0,9,0,28052,0,0,0,0,'','Lanie Reed - flight row - Operation: Stir the Cauldron in progress'),
(22,4,2941,0,1,28,0,28052,0,0,0,0,'','Lanie Reed - flight row - or complete'),
(22,4,2941,0,2,8,0,28052,0,0,0,0,'','Lanie Reed - flight row - or rewarded ...'),
(22,4,2941,0,2,8,0,28064,0,0,1,0,'','Lanie Reed - flight row - ... until Welcome to the Brotherhood is rewarded'),
(22,4,3305,0,0,9,0,28052,0,0,0,0,'','Grisha - flight row - Operation: Stir the Cauldron in progress'),
(22,4,3305,0,1,28,0,28052,0,0,0,0,'','Grisha - flight row - or complete'),
(22,4,3305,0,2,8,0,28052,0,0,0,0,'','Grisha - flight row - or rewarded ...'),
(22,4,3305,0,2,8,0,28064,0,0,1,0,'','Grisha - flight row - ... until Welcome to the Brotherhood is rewarded');

-- The option's handler: the player casts 88498 (triggered: a mounted player is not refused), the gossip closes
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (2941,3305) AND `source_type` = 0 AND `id` IN (3,4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(2941,0,3,4,'',62,0,100,0,5967,1,0,0,0,86,88498,2,7,0,0,0,1,0,0,0,0,0,0,0,0,'Lanie Reed - On Gossip Option 1 Selected - Invoker Casts Summon Brotherhood Flying Machine (triggered)'),
(2941,0,4,0,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lanie Reed - On Gossip Option 1 Selected - Close Gossip'),
(3305,0,3,4,'',62,0,100,0,5968,1,0,0,0,86,88498,2,7,0,0,0,1,0,0,0,0,0,0,0,0,'Grisha - On Gossip Option 1 Selected - Invoker Casts Summon Brotherhood Flying Machine (triggered)'),
(3305,0,4,0,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Grisha - On Gossip Option 1 Selected - Close Gossip');

-- The machine: a two-seat vehicle (1266), flown by its script, Shoot on the action bar of the gun seat
UPDATE `creature_template` SET `VehicleId` = 1266, `AIName` = '', `ScriptName` = 'npc_searing_gorge_flying_machine', `spell1` = 88496 WHERE `entry` = 47467;

-- The static Cauldron Defenders on the landing terrace go (the script summons them during the flight)
DELETE FROM `creature_addon` WHERE `guid` BETWEEN 179151 AND 179215;
DELETE FROM `creature` WHERE `id` = 47470 AND `guid` BETWEEN 179151 AND 179215;
