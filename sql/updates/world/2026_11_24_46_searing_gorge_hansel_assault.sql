-- Searing Gorge: Twisted Twilight Ties 28060 - Hansel's assault on Maltorius and Arkkus.
--
-- Needs 2026_11_24_40 (the Slag Pit Hansel 146967402). Legion before this file: Hansel Heavyhands 14627 offered "Let's do this!
-- Let's take out Maltorius and Arkkus!" (menu 5963 option 0, already in Legion) at Thorium Point to every player at any time,
-- and picking it did nothing (no AI); his lines 47649 / 47650 were not in Legion; Heavy Hands 88537 was cast by nothing.
--
-- What the player sees now: with 28060 in progress and Maltorius and Arkkus both alive, the Slag Pit Hansel offers the option
-- (the Thorium Point Hansel never does); otherwise he says "Hang tight, <name>. We gotta wait for Maltorius and Arkkus to come
-- back before we can fight 'em." Picking it: Hansel whispers "Now ye're talkin'! I'll take the Twilight guy. You focus on the
-- little dwarf.", runs to Arkkus and punches him off the ledge (Heavy Hands); players within 30 yd of Arkkus get his credit
-- and he dies 2 s later; Hansel then helps on Maltorius. When Maltorius dies, players within 40 yd get his credit, Hansel yells
-- "Now that's what ye call heavy hands!" and walks back.
-- (Credit: Legion's CALL_KILLEDMONSTER rewards each player in range and his group in range; when the creature is already tapped,
-- only the tapper's group, and the range list is skipped.)
-- Sourced: the option 47648, the lines 47649 / 47650 / 47653 (BroadcastText in hotfixes_legion), 88537 and Arkkus going over
-- the side, credit only when close (Wowhead 28060 2010-11-29 [+14]), Hansel helping and returning (wiki; 2010-11-25 [+4]).
-- Ours (MoP eac80a64, user question 8 default): Arkkus' death 2 s after the punch, the 30 / 40 yd radii (the 40 yd row also
-- keeps Hansel's damage from costing players Maltorius' credit), the gating, the 8 yd reach check and the 15 s give-up, faction
-- 734 during the assault (7.3.5 FactionTemplate: 14 -> 734 hostile, 734 friendly to both teams and to the Slag Pit's 54; 1475
-- and 14 are neutral both ways, so Hansel could not fight them).
-- Translation from MoP eac80a64: Legion's creature_text has no TextRange: the line said to the player (47649) is a whisper
-- (type 15) instead of a personal say; the yell 47653 is Legion's own group 0 (kept). Legion's OBJECT_ENTRY condition has no
-- guid value: the Slag Pit Hansel is told apart by area (not Thorium Point 1446). Hansel's template unit_flags are 0 in Legion
-- (MoP 768), so the MoP rows that removed / restored IMMUNE_TO_PC|NPC are dropped.
-- Legion rows overwritten: creature_template AIName '' -> SmartAI on 14627 (Thorium Point Hansel: no entry rows, nothing changes
-- for him) and 47460 (Arkkus: the generic AI cast his creature_template_spell 18968 / 80561; SmartAI ignores that list, so his
-- two spells become rows 0-1, the MoP ability rows). New: conditions 15/5963/0 (the option had none) and 22/1/-146967402, npc_text 1462701,
-- gossip_menu 5963/1462701, creature_text 14627 group 1, conditions 14/5963/1462701 and 13/88537.
-- Idempotent: DELETE + INSERT of own keys, absolute UPDATEs.

UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = '' WHERE `entry` IN (14627,47460);

-- texts
DELETE FROM `creature_text` WHERE `CreatureID` = 14627 AND `GroupID` = 1;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(14627,1,0,'Now ye''re talkin''!  I''ll take the Twilight guy.  You focus on the little dwarf.',15,0,100,0,0,0,47649,0,0,0,'Hansel Heavyhands - assault (whispered to the player who started it)');
DELETE FROM `npc_text` WHERE `ID` = 1462701;
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`) VALUES (1462701,1,47650);
DELETE FROM `gossip_menu` WHERE `MenuID` = 5963 AND `TextID` = 1462701;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (5963,1462701);

-- option only on the Slag Pit Hansel, with the quest in progress and both targets alive; "Hang tight" when one is dead
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 5963 AND `SourceEntry` = 0)
  OR (`SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 5963 AND `SourceEntry` = 1462701)
  OR (`SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 88537)
  OR (`SourceTypeOrReferenceId` = 22 AND `SourceEntry` = -146967402);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,5963,0,0,0, 9,0,28060,0,0,0,0,'','Hansel option - Twisted Twilight Ties in progress'),
(15,5963,0,0,0,23,1,1446,0,0,1,0,'','Hansel option - not the Thorium Point Hansel'),
(15,5963,0,0,0,29,1,14621,60,0,0,0,'','Hansel option - Maltorius alive nearby'),
(15,5963,0,0,0,29,1,47460,60,0,0,0,'','Hansel option - Arkkus alive nearby'),
(14,5963,1462701,0,0,23,1,1446,0,0,1,0,'','Hansel text Hang tight - Slag Pit Hansel ...'),
(14,5963,1462701,0,0,29,1,14621,60,0,1,0,'','... and Maltorius is dead'),
(14,5963,1462701,0,1,23,1,1446,0,0,1,0,'','Hansel text Hang tight - Slag Pit Hansel ...'),
(14,5963,1462701,0,1,29,1,47460,60,0,1,0,'','... or Arkkus is dead'),
(13,3,88537,0,0,31,0,3,47460,0,0,0,'','Heavy Hands - Twilight-Lord Arkkus only'),
-- the same gate on the option's SmartAI row (Legion runs sGossipSelect before it checks the menu)
(22,1,-146967402,0,0, 9,0,28060,0,0,0,0,'','Hansel (Slag Pit) option row - Twisted Twilight Ties in progress'),
(22,1,-146967402,0,0,29,1,14621,60,0,0,0,'','Hansel (Slag Pit) option row - Maltorius alive nearby'),
(22,1,-146967402,0,0,29,1,47460,60,0,0,0,'','Hansel (Slag Pit) option row - Arkkus alive nearby');

-- Hansel (Slag Pit copy only), Arkkus, Maltorius
DELETE FROM `smart_scripts` WHERE `entryorguid` = -146967402 AND `source_type` = 0 AND `id` BETWEEN 0 AND 9;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (1462700,4746000) AND `source_type` = 9;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 47460 AND `source_type` = 0 AND `id` IN (0,1,10,11);
DELETE FROM `smart_scripts` WHERE `entryorguid` = 14621 AND `source_type` = 0 AND `id` IN (10,11);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-146967402,0,0,1,'',62,0,100,0,5963,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Hansel (Slag Pit) - On Option - Close Gossip'),
(-146967402,0,1,2,'',61,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Hansel (Slag Pit) - On Option - Store the Player'),
(-146967402,0,2,0,'',61,0,100,0,0,0,0,0,0,80,1462700,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hansel (Slag Pit) - On Option - Run Assault'),
(-146967402,0,3,4,'',9,2,100,0,0,8,1000,1000,0,11,88537,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Hansel (Slag Pit) - Arkkus within 8 yd - Heavy Hands'),
(-146967402,0,4,5,'',61,0,100,0,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hansel (Slag Pit) - Punched - Phase 3'),
(-146967402,0,5,0,'',61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,14621,60,0,0,0,0,0,0,'Hansel (Slag Pit) - Punched - Attack Maltorius'),
(-146967402,0,6,7,'',38,6,100,0,1,1,0,0,0,1,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Hansel (Slag Pit) - Maltorius Down (assault) - Yell Heavy Hands'),
(-146967402,0,7,0,'',61,0,100,0,0,0,0,0,0,24,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hansel (Slag Pit) - Maltorius Down (assault) - Evade Home'),
(-146967402,0,8,9,'',25,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hansel (Slag Pit) - On Reset - Own Faction back'),
(-146967402,0,9,0,'',61,0,100,0,0,0,0,0,0,81,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hansel (Slag Pit) - On Reset - Gossip and Quest Flags back'),
(1462700,9,0,0,'',0,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hansel - Assault - Busy (no gossip)'),
(1462700,9,1,0,'',0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Hansel - Assault - Whisper Now ye''re talkin'' to the Player'),
(1462700,9,2,0,'',0,0,100,0,0,0,0,0,0,2,734,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hansel - Assault - Faction 734 (fights faction 14, friendly to players and Dark Irons)'),
(1462700,9,3,0,'',0,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hansel - Assault - Phase 2'),
(1462700,9,4,0,'',0,2,100,0,0,0,0,0,0,49,0,0,0,0,0,0,19,47460,60,0,0,0,0,0,0,'Hansel - Assault - Attack Arkkus'),
(1462700,9,5,0,'',0,2,100,0,15000,15000,0,0,0,49,0,0,0,0,0,0,19,14621,60,0,0,0,0,0,0,'Hansel - Assault - Arkkus not reached in 15 s - Attack Maltorius'),
(1462700,9,6,0,'',0,2,100,0,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hansel - Assault - Arkkus not reached in 15 s - Phase 3'),
(47460,0,0,0,'',0,0,100,0,2000,3000,12000,13000,0,11,80561,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Twilight-Lord Arkkus - In Combat - Cast Flame Edge'),
(47460,0,1,0,'',4,0,100,1,0,0,0,0,0,11,18968,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Twilight-Lord Arkkus - On Aggro - Cast Fire Shield (No Repeat)'),
(47460,0,10,11,'',8,0,100,0,88537,0,0,0,0,33,47460,0,0,0,0,0,17,0,30,0,0,0,0,0,0,'Twilight-Lord Arkkus - Punched Off - Credit to Players within 30 yd'),
(47460,0,11,0,'',61,0,100,0,0,0,0,0,0,80,4746000,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Twilight-Lord Arkkus - Punched Off - Fall'),
(4746000,9,0,0,'',0,0,100,0,2000,2000,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Twilight-Lord Arkkus - Fall - Die'),
(14621,0,10,11,'',6,0,100,0,0,0,0,0,0,33,14621,0,0,0,0,0,17,0,40,0,0,0,0,0,0,'Overseer Maltorius - On Death - Credit to Players within 40 yd'),
(14621,0,11,0,'',61,0,100,0,0,0,0,0,0,45,1,1,0,0,0,0,10,146967402,14627,0,0,0,0,0,0,'Overseer Maltorius - On Death - Tell Hansel');
