-- Searing Gorge: Rise, Obsidion 28056 - Lathoric is called from the altar and wakes Obsidion, who stands up to fight and lies
-- down again, unattackable, after a wipe.
--
-- Legion before this file (UWOW's version): a static Lathoric the Black 8391 (179216, faction 120) stood beside the altar and
-- could be killed for his credit without the altar; the altar's option (already shown only with 28056 in progress: condition
-- 15/1282/0 QUESTTAKEN 28056, kept) sent data to that static Lathoric, who yelled, turned hostile, attacked the closest player
-- and woke Obsidion 8400 by data; Obsidion then said a text that does not exist (no creature_text for 8400: an error, no
-- line), dropped IMMUNE_TO_PC for good (nothing set it again: after the first fight he lay attackable for the rest of the
-- server's life) and attacked the closest player while still lying on the floor (stand state 7 counts as standing in Legion,
-- Unit.cpp ~14901). Neither fought with abilities (both SmartAI with no casting rows: SmartAI ignores creature_template_spell).
--
-- What the player sees now: Obsidion lies on the floor, cannot be attacked and does nothing. With the quest in progress the
-- altar shows "Touch the Suntara stone ..."; Lathoric appears beside the altar, says "You are here to stop the Archduke?",
-- turns hostile and attacks the player, says "Fools.  Obsidion!  Rise, and destroy the interlopers!"; Obsidion stands up and
-- attacks the same player. Both kills count. After a wipe Lathoric vanishes and Obsidion lies down again, unattackable; the
-- altar works again once no Lathoric is within 100 yd.
-- Sourced: TDB 839100 / 842100 (summon point, 300 s out of combat, faction 14) and conditions 22/1/148498 (one Lathoric at a
-- time), Obsidion IMMUNE_TO_PC lying (TDB unit_flags, Legion's own template has 256 and stand state 7), the two yells (Legion's
-- creature_text 8391 groups 0 / 1, BroadcastText 47647 / 47805), Wowhead 28056 2011-01-20 [+8], 2012-07-04 [+3]. Abilities:
-- Shadow Bolt 9613 (Legion's creature_template_spell of 8391) and Corruption 32063; Ground Smash 12734, Knock Away 10101,
-- Flame Blast 84165 (wiki 28056 abilities; MoP 1a3bdfa4). Ours: the delays, Obsidion passive while lying. Without the TDB's
-- pre-Cataclysm Dorius prelude (MoP ruling R-8).
-- Translation from MoP 1a3bdfa4: MoP's QUESTSTATE (47) altar condition is not needed (Legion's QUESTTAKEN row does the same);
-- the rest is the same SmartAI (enum_map: no number in these rows means something else in Legion).
-- Legion rows removed or overwritten (each named): creature 179216 (static Lathoric: both TDBs summon him only);
-- smart_scripts 148498 source 1 ids 0-1 (data to the static Lathoric, close gossip), 8391 ids 0-4 (data-set yell / faction /
-- attack closest player / wake / yell: replaced by the same steps on his summon, with the stored player as target), 8400 ids
-- 0-2 (say a missing text / drop IMMUNE_TO_PC / attack closest player: replaced by stand up, attackable, aggressive, attack the
-- stored player, and the lying reset).
-- Idempotent: DELETE + INSERT of own keys, absolute UPDATEs.

-- the static Lathoric (summoned only)
DELETE FROM `creature_addon` WHERE `guid` = 179216;
DELETE FROM `creature` WHERE `guid` = 179216 AND `id` = 8391;

UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI', `ScriptName` = '' WHERE `entry` = 148498;
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = '' WHERE `entry` IN (8391,8400);
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 256 WHERE `entry` = 8400;

DELETE FROM `smart_scripts` WHERE `entryorguid` = 148498 AND `source_type` = 1 AND `id` BETWEEN 0 AND 3;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8391 AND `source_type` = 0 AND `id` BETWEEN 0 AND 4;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 8400 AND `source_type` = 0 AND `id` BETWEEN 0 AND 14;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 839100 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(148498,1,0,0,'',62,0,100,0,1282,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Altar of Suntara - On Gossip Option 0 Selected - Close Gossip (always)'),
(148498,1,1,2,'',62,0,100,0,1282,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Altar of Suntara - On Gossip Option 0 Selected - Store Invoker (no Lathoric near)'),
(148498,1,2,3,'',61,0,100,0,0,0,0,0,0,12,8391,4,300000,0,0,0,8,0,0,0,0,-6474.70,-1245.67,180.246,0,'Altar of Suntara - Summon Lathoric the Black (TDB point, 300 s out of combat)'),
(148498,1,3,0,'',61,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,19,8391,30,0,0,0,0,0,0,'Altar of Suntara - Send Stored Target to Lathoric'),
(8391,0,0,0,'',63,0,100,0,0,0,0,0,0,80,839100,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lathoric the Black - On Just Created - Run Script'),
(8391,0,1,0,'',7,0,100,0,0,0,0,0,0,41,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lathoric the Black - On Evade - Despawn'),
(8391,0,2,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lathoric the Black - In Combat - Cast Shadow Bolt'),
(8391,0,3,0,'',0,0,100,0,6000,9000,15000,17000,0,11,32063,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lathoric the Black - In Combat - Cast Corruption'),
(839100,9,0,0,'',0,0,100,0,1000,1000,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lathoric the Black - Script - Say 0 (47647)'),
(839100,9,1,0,'',0,0,100,0,1500,1500,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lathoric the Black - Script - Set Faction 14'),
(839100,9,2,0,'',0,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Lathoric the Black - Script - Attack Stored Target'),
(839100,9,3,0,'',0,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lathoric the Black - Script - Say 1 (47805)'),
(839100,9,4,0,'',0,0,100,0,0,0,0,0,0,100,1,0,0,0,0,0,19,8400,60,0,0,0,0,0,0,'Lathoric the Black - Script - Send Target to Obsidion'),
(839100,9,5,0,'',0,0,100,0,0,0,0,0,0,45,0,1,0,0,0,0,19,8400,60,0,0,0,0,0,0,'Lathoric the Black - Script - Wake Obsidion (data 0 1)'),
(8400,0,0,1,'',25,0,100,0,0,0,0,0,0,90,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidion - On Reset - Lie Down'),
(8400,0,1,2,'',61,0,100,0,0,0,0,0,0,18,256,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidion - On Reset - Immune to Players'),
(8400,0,2,0,'',61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidion - On Reset - Passive'),
(8400,0,3,4,'',38,0,100,0,0,1,0,0,0,91,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidion - On Data 0 1 - Stand Up'),
(8400,0,4,5,'',61,0,100,0,0,0,0,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidion - On Data 0 1 - Attackable'),
(8400,0,5,6,'',61,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidion - On Data 0 1 - Aggressive'),
(8400,0,6,10,'',61,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Obsidion - On Data 0 1 - Attack Stored Target'),
(8400,0,7,0,'',9,0,100,0,0,10,20000,30000,0,11,12734,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidion - Within 0-10 Range - Cast Ground Smash'),
(8400,0,8,0,'',9,0,100,0,0,5,15000,30000,0,11,10101,2,0,0,0,0,2,0,0,0,0,0,0,0,0,'Obsidion - Within 0-5 Range - Cast Knock Away'),
(8400,0,9,0,'',0,0,100,0,5000,8000,18000,20000,0,11,84165,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Obsidion - In Combat - Cast Flame Blast'),
-- woken with nobody to fight (the stored player died or left): out of combat 2 s after waking he lies down again (phase 1 only;
-- a reset after a fight sets phase 0)
(8400,0,10,0,'',61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidion - On Data 0 1 - Phase 1 (awake)'),
(8400,0,11,12,'',1,1,100,0,2000,2000,2000,2000,0,90,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidion - Awake Out of Combat - Lie Down'),
(8400,0,12,13,'',61,0,100,0,0,0,0,0,0,18,256,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidion - Awake Out of Combat - Immune to Players'),
(8400,0,13,14,'',61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidion - Awake Out of Combat - Passive'),
(8400,0,14,0,'',61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Obsidion - Awake Out of Combat - Phase 0');

-- one Lathoric at a time (TDB 22/1/148498, here on row 1: SourceGroup = id + 1, SourceId 1 = gameobject)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` IN (1,2) AND `SourceEntry` = 148498;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,148498,1,0,29,0,8391,100,0,1,0,'','Altar of Suntara - summon only if Lathoric the Black is not near'),
(22,2,148498,1,0,9,0,28056,0,0,0,0,'','Altar of Suntara - summon only for a player on Rise, Obsidion (Legion runs sGossipSelect before the menu check)');
