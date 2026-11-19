-- Eastern Plaguelands, Defenders of Darrowshire (27529): a Darrowshire Spirit rises from a slain Cannibal Ghoul, Gibbering Ghoul or
-- Diseased Flayer (whoever killed it, a pet too) and stays for a minute; talking to it shows its thank-you and frees it (1/8),
-- once per spirit; it fades 10 s after the talk.
--
-- Legion before: the Cannibal Ghoul's death itself gave the credit (8530 row 1) and its spirit left after 10 s unspoken to; the
-- spirits of Gibbering Ghouls and Diseased Flayers (C++ mobs_ghoul_flayer, player killing blows only) gave nothing; the spirit's
-- menu was the default one (gossip_menu_id 0) and it had no Spirit Particles.
-- Sourced: "it's not enough to kill a cannibal ghoul... you need to talk to the resultant spirit to get credit" (Wowhead 2010-11-28
-- [+30]); both TDBs: credit on gossip hello to the clicker, despawn 10 s after it, 60 s life, Spirit Spawn-in 17321 and Spirit
-- Particles 17327, all three ghoul kinds raise one on death, any killer; menu 3141 -> npc_text 3873 (five thank-yous).
-- Ours (as MoP 8f3ea1aa + 2b3581c5): one credit per spirit (the gossip row is not repeatable); 17321 cast on summon, not on reset.
-- Ours (Legion review): only a clicker with the quest in progress uses the spirit's credit up.
-- Replaces Legion's 11064 row 0 (despawn 10 s after summon) and DELETES Legion's 8530 row 1 (credit on the ghoul's death: no
-- source has it). Overwrites 8530 row 0's summon type 8 (manual) -> 3 (timed) 60 s; 11064 gossip_menu_id 0 -> 3141; 8531 / 8532
-- AIName '' -> SmartAI, ScriptName mobs_ghoul_flayer -> '' (the C++ class goes in the same commit).

UPDATE `creature_template` SET `gossip_menu_id`=3141, `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=11064;
DELETE FROM `smart_scripts` WHERE `entryorguid`=11064 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`target_type`,`comment`) VALUES
(11064,0,0,1,54,0,100,0,0,0,0,0,11,17321,2,0,1,'Darrowshire Spirit - On Just Summoned - Cast Spirit Spawn-in'),
(11064,0,1,0,61,0,100,0,0,0,0,0,11,17327,2,0,1,'Darrowshire Spirit - On Just Summoned - Cast Spirit Particles'),
(11064,0,2,3,64,0,100,1,0,0,0,0,33,11064,0,0,7,'Darrowshire Spirit - On Gossip Hello - Kill Credit to the clicker (once)'),
(11064,0,3,0,61,0,100,0,0,0,0,0,41,10000,0,0,1,'Darrowshire Spirit - On Gossip Hello - Despawn after 10 s');
-- The talk frees the spirit only for a player on Defenders of Darrowshire: anyone else's click shows the thank-you, credits
-- nothing and leaves the spirit for the next player (row 2 is used up only when its conditions pass, SmartScript::ProcessEvent)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=3 AND `SourceEntry`=11064 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,3,11064,0,0,9,0,27529,0,0,0,0,'','Darrowshire Spirit - the clicker is on Defenders of Darrowshire');

DELETE FROM `smart_scripts` WHERE `entryorguid`=8530 AND `source_type`=0 AND `id`=1;
UPDATE `smart_scripts` SET `action_param2`=3, `action_param3`=60000, `comment`='Cannibal Ghoul - On Death - Summon Darrowshire Spirit (60 s)'
WHERE `entryorguid`=8530 AND `source_type`=0 AND `id`=0 AND `action_type`=12;

UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry` IN (8531,8532);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (8531,8532) AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`target_type`,`comment`) VALUES
(8531,0,0,0,6,0,100,0,0,0,0,0,12,11064,3,60000,1,'Gibbering Ghoul - On Death - Summon Darrowshire Spirit (60 s)'),
(8532,0,0,0,6,0,100,0,0,0,0,0,12,11064,3,60000,1,'Diseased Flayer - On Death - Summon Darrowshire Spirit (60 s)');
