-- Eastern Plaguelands, The Battle of Darrowshire (27390): the data of the event built in zone_eastern_plaguelands_darrowshire.cpp.
-- Ships with the script only: before it, placing the Relic Bundle did nothing and nothing gave "Accept Redpath's Forgiveness", so
-- 27390 and Hidden Treasures 27391 behind it could not be done.
--
-- Sourced (MoP 2026_11_14_69, both TDBs):
--  * Factions: the heroes and the defenders (Captain Redpath 10937, Davil Lightfire 10944, Silver Hand Disciple 10949, Redpath Militia
--    10950: 250; Darrowshire Defender 10948: 495) are friendly to players and fight the Scourge (974: Redpath the Corrupted 10938,
--    Horgus 10946, Betrayer 10947, Marauding Corpse 10951, Skeleton 10952, Servant of Horgus 10953, Bloodletter 10954); Marduk 10939
--    14; Davil Crokford 10945 35. Legion had the heroes on 32, the defenders on 1080, the Scourge on 14 and the Bloodletter on 68
--    (Undercity): no side was hostile to the other (7.3.5 FactionTemplate), and the Bloodletter was friendly to the Horde.
--  * Marduk 10939 unit_flags 768 (IMMUNE_TO_PC | IMMUNE_TO_NPC) and his black horse (template addon mount 10718); Joseph 10936
--    already had 768 in Legion.
--  * The actors' combat SmartAI (both TDBs; rows as on MoP). Legion had no AIName on them: a summon without AIName runs the core's
--    AggressorAI over creature_template_spell (CreatureAISelector), without the TDB timers and targets.
--  * No XP for any actor but the Marauding Skeleton 10952 (both TDBs flags_extra 64 entry by entry).
--  * Horgus 10946 drops nothing (both TDBs LootID 0; comment 2010-11-24 reply [+6]). Removes Legion's creature_loot_template 10946
--    rows 6530 and 14047 (a classic table the template no longer points at); his pickpocket loot stays.
--  * Heroes' damage: dmg_multiplier 7.5 on Captain Redpath 10937, Davil Lightfire 10944, Silver Hand Disciples 10949 (both TDBs'
--    DamageModifier). Legion had 2 (UWOW's value, no source). Legion balance (dossier D section 3): Davil kills Horgus alone in
--    about 45 s and keeps about half his health; Horgus, the Corrupted and the Bloodletter keep Legion's 2.
--  * The static Joseph Redpath (creature 388124, respawn 600, in neither TDB; no AI rows, no credit) goes: Joseph's spirit appears at
--    the well after the victory (wiki; comment 2010-11-24 [+70]).
--  * Texts by broadcast id (the wiki quotes them; Legion had none for 10936-10950). Pamela's reunion lines are groups 10-13 because
--    Legion's own group 3 (6417) and the reward line group 14 (2026_11_21_61) are hers.
--  * Menus: Joseph 10936 shows menu 3861 (texts 4713 / 4778), Davil Crokford 10945 menu 3922 (4776 / 4777) with the gossip flag (TDB
--    4.4.2 npcflag 1, mop_world menus); Legion had gossip_menu_id 0 on both and npcflag 0 on Crokford. The Bloodletter 10954 had
--    npcflag 3 (gossip + quest giver) on a hostile elite: 0 as both TDBs.
-- Ours: the speakers of the raid emotes (the script sends them with TEXT_RANGE_AREA); the text groups.
DELETE FROM `creature_addon` WHERE `guid`=388124;
DELETE FROM `creature` WHERE `guid`=388124 AND `id`=10936;

UPDATE `creature_template` SET `faction`=250 WHERE `entry` IN (10937,10944,10949,10950);
UPDATE `creature_template` SET `faction`=495 WHERE `entry`=10948;
UPDATE `creature_template` SET `faction`=974 WHERE `entry` IN (10938,10946,10947,10951,10952,10953,10954);
UPDATE `creature_template` SET `faction`=14, `unit_flags`=`unit_flags`|768 WHERE `entry`=10939;
UPDATE `creature_template` SET `faction`=35 WHERE `entry` IN (10936,10945);
UPDATE `creature_template` SET `dmg_multiplier`=7.5 WHERE `entry` IN (10937,10944,10949);
UPDATE `creature_template` SET `flags_extra`=`flags_extra`|64 WHERE `entry` IN (10936,10937,10938,10939,10944,10945,10946,10947,10948,10949,10950,10951,10953,10954);
UPDATE `creature_template` SET `lootid`=0 WHERE `entry`=10946;
DELETE FROM `creature_loot_template` WHERE `Entry`=10946 AND `Item` IN (6530,14047);

DELETE FROM `creature_template_addon` WHERE `entry`=10939;
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(10939,0,10718,0,1,0,NULL);

UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_darrowshire_joseph_redpath', `gossip_menu_id`=3861 WHERE `entry`=10936;
UPDATE `creature_template` SET `npcflag`=1, `gossip_menu_id`=3922 WHERE `entry`=10945;
UPDATE `creature_template` SET `npcflag`=0 WHERE `entry`=10954;
UPDATE `gameobject_template` SET `ScriptName`='go_darrowshire_relic_bundle' WHERE `entry`=177526;

UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (10937,10938,10944,10946,10947,10948,10949,10950,10951,10952,10953,10954);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (10937,10938,10944,10946,10947,10948,10949,10950,10951,10952,10953,10954) AND `id` IN (0,1,2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(10937,0,0,0,'',0,0,100,0,5000,7000,8000,10000,0,11,15284,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Captain Redpath - In Combat - Cast Cleave'),
(10937,0,1,0,'',0,0,100,0,8000,10000,14000,18000,0,11,6253,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Captain Redpath - In Combat - Cast Backhand'),
(10937,0,2,0,'',0,0,100,0,3000,5000,15000,20000,0,11,9128,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captain Redpath - In Combat - Cast Battle Shout'),
(10938,0,0,0,'',0,0,100,0,3000,5000,5000,7000,0,11,15580,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Redpath the Corrupted - In Combat - Cast Strike'),
(10938,0,1,0,'',0,0,100,0,8000,10000,14000,18000,0,11,6253,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Redpath the Corrupted - In Combat - Cast Backhand'),
(10938,0,2,0,'',0,0,100,0,3000,5000,15000,20000,0,11,16244,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Redpath the Corrupted - In Combat - Cast Demoralizing Shout'),
(10938,0,3,0,'',0,0,100,0,5000,7000,9000,14000,0,11,12542,0,0,0,0,0,6,0,0,0,0,0,0,0,0,'Redpath the Corrupted - In Combat - Cast Fear'),
(10944,0,0,0,'',4,0,100,1,0,0,0,0,0,11,17232,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Davil Lightfire - On Aggro - Cast Devotion Aura'),
(10944,0,1,0,'',0,0,100,0,5000,7000,8000,10000,0,11,17284,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Davil Lightfire - In Combat - Cast Holy Strike'),
(10944,0,2,0,'',0,0,100,0,8000,11000,15000,20000,0,11,13005,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Davil Lightfire - In Combat - Cast Hammer of Justice'),
(10946,0,0,0,'',1,0,100,1,1000,1000,0,0,0,11,17467,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Horgus the Ravager - Out of Combat - Cast Unholy Aura'),
(10946,0,1,0,'',0,0,100,0,3000,5000,6000,8000,0,11,3391,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Horgus the Ravager - In Combat - Cast Thrash'),
(10946,0,2,0,'',0,0,100,0,8000,11000,9000,12000,0,11,15608,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Horgus the Ravager - In Combat - Cast Ravenous Claw'),
(10947,0,0,0,'',0,0,100,0,3000,5000,7000,10000,0,11,5337,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Darrowshire Betrayer - In Combat - Cast Wither Strike'),
(10948,0,0,0,'',0,0,100,0,3000,5000,5000,8000,0,11,11976,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Darrowshire Defender - In Combat - Cast Strike'),
(10948,0,1,0,'',0,0,100,0,5000,7000,7000,10000,0,11,12169,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Darrowshire Defender - In Combat - Cast Shield Block'),
(10949,0,0,0,'',0,0,100,0,4000,6000,6000,9000,0,11,14518,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Silver Hand Disciple - In Combat - Cast Crusader Strike'),
(10949,0,1,0,'',74,0,100,0,0,40,15000,20000,40,11,15493,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Silver Hand Disciple - On Friendly Between 0-40% Health - Cast Holy Light'),
(10950,0,0,0,'',0,0,100,0,3000,5000,5000,8000,0,11,11976,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Redpath Militia - In Combat - Cast Strike'),
(10951,0,0,0,'',0,0,100,0,3000,5000,5000,8000,0,11,13584,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Marauding Corpse - In Combat - Cast Strike'),
(10952,0,0,0,'',0,0,100,0,2000,4000,12000,15000,0,11,9080,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Marauding Skeleton - In Combat - Cast Hamstring'),
(10952,0,1,0,'',0,0,100,0,5000,7000,15000,18000,0,11,11972,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Marauding Skeleton - In Combat - Cast Shield Bash'),
(10953,0,0,0,'',0,0,100,0,8000,11000,9000,12000,0,11,15608,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Servant of Horgus - In Combat - Cast Ravenous Claw'),
(10954,0,0,0,'',0,0,100,0,5000,7000,8000,12000,0,11,15583,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Bloodletter - In Combat - Cast Rupture'),
(10954,0,1,0,'',0,0,100,0,14000,18000,20000,25000,0,11,15667,1,0,0,0,0,2,0,0,0,0,0,0,0,0,'Bloodletter - In Combat - Cast Sinister Strike');

DELETE FROM `creature_text` WHERE (`CreatureID`=10926 AND `GroupID` IN (10,11,12,13)) OR (`CreatureID`=10936 AND `GroupID` IN (0,1,2))
    OR (`CreatureID` IN (10937,10938) AND `GroupID` IN (0,1)) OR (`CreatureID`=10939 AND `GroupID`=0) OR (`CreatureID`=10944 AND `GroupID` IN (0,1,2,3,4,5))
    OR (`CreatureID`=10946 AND `GroupID` IN (0,1,2)) OR (`CreatureID`=10948 AND `GroupID` IN (0,1,2,3,4,5)) OR (`CreatureID`=10950 AND `GroupID`=0);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(10926,10,0,'Daddy!',12,0,100,0,0,0,7399,0,0,0,'Pamela Redpath - reunion'),
(10926,11,0,'Daddy! You''re back!',12,0,100,0,0,0,7400,0,0,0,'Pamela Redpath - reunion'),
(10926,12,0,'Let''s go play! No, tell me a story, Daddy! No... let''s go pick flowers! And play tea time! I found my dollie, did I tell you?',12,0,100,0,0,0,7401,0,0,0,'Pamela Redpath - reunion'),
(10926,13,0,'I missed you so much, Daddy!',12,0,100,0,0,0,7402,0,0,0,'Pamela Redpath - reunion'),
(10936,0,0,'Pamela? Are you there, honey?',12,0,100,0,0,0,7397,0,0,0,'Joseph Redpath - reunion'),
(10936,1,0,'I missed you too, honey. And I''m finally home...',12,0,100,0,0,0,7403,0,0,0,'Joseph Redpath - reunion'),
(10936,2,0,'Hahah!',12,0,100,0,0,0,7398,0,0,0,'Joseph Redpath - reunion'),
(10937,0,0,'Defenders of Darrowshire! Rally! We must prevail!',14,0,100,0,0,0,7355,0,0,0,'Captain Redpath - arrival'),
(10937,1,0,'Captain Redpath has appeared on the battlefield!  Protect him!',41,0,100,0,0,0,45683,0,0,0,'Captain Redpath - raid emote on arrival'),
(10938,0,0,'Darrowshire! You are doomed!',14,0,100,0,0,0,7356,0,0,0,'Redpath the Corrupted - arrival'),
(10938,1,0,'Captain Joseph Redpath has been corrupted!  Kill him quickly!',41,0,100,0,0,0,45684,0,0,0,'Redpath the Corrupted - raid emote on arrival'),
(10939,0,0,'Redpath! Your life ends, here and now!',12,0,100,0,0,0,7471,0,0,0,'Marduk the Black - arrival'),
(10944,0,0,'Do not lose hope, Darrowshire! We will not fall!',14,0,100,0,0,0,7343,0,0,0,'Davil Lightfire - arrival'),
(10944,1,0,'Horgus, your nightmare ends! Now!',14,0,100,0,0,0,7346,0,0,0,'Davil Lightfire - challenge'),
(10944,2,0,'Ah! My wounds are too severe. Defenders, fight on without me!',12,0,100,0,0,0,7227,0,0,0,'Davil Lightfire - after Horgus'),
(10944,3,0,'Davil Lightfire has succumbed to his wounds!',16,0,100,0,0,0,7367,0,0,0,'Davil Lightfire - death'),
(10944,4,0,'Protect Davil Lightfire!',41,0,100,0,0,0,45681,0,0,0,'Davil Lightfire - raid emote on arrival'),
(10944,5,0,'Davil Lightfire is defeated!  Darrowshire is lost!',41,0,100,0,0,0,7366,0,0,0,'Davil Lightfire - raid emote, battle failed'),
(10946,0,0,'The light burns bright in you, Davil. I will enjoy snuffing it out.',14,0,100,0,0,0,7344,0,0,0,'Horgus the Ravager - arrival'),
(10946,1,0,'Horgus the Ravager has appeared!  Kill him quickly!',41,0,100,0,0,0,45682,0,0,0,'Horgus the Ravager - raid emote on arrival'),
(10946,2,0,'Now is the time, Davil.  Now is the time of your death!',14,0,100,0,0,0,7345,0,0,0,'Horgus the Ravager - second line (timing ours)'),
(10948,0,0,'Darrowshire, to arms! The Scourge approach!',14,0,100,0,0,0,7358,0,0,0,'Darrowshire Defender - start'),
(10948,1,0,'Horgus is slain! Take heart, defenders of Darrowshire!',14,0,100,0,0,0,7368,0,0,0,'Darrowshire Defender - Horgus dead'),
(10948,2,0,'Captain Redpath is slain!',14,0,100,0,0,0,7369,0,0,0,'Darrowshire Defender - battle failed'),
(10948,3,0,'The Scourge are defeated! Darrowshire is saved!',14,0,100,0,0,0,7407,0,0,0,'Darrowshire Defender - victory'),
(10948,4,0,'Speak with Joseph Redpath in the center of Darrowshire.',41,0,100,0,0,0,45685,0,0,0,'Darrowshire Defender - raid emote, victory'),
(10948,5,0,'Help Joseph Carlin''s troops defend Darrowshire!',41,0,100,0,0,0,45680,0,0,0,'Darrowshire Defender - raid emote at the start'),
(10950,0,0,'For Darrowshire!',12,0,100,0,0,0,7347,0,0,0,'Redpath Militia - on arrival'),
(10950,0,1,'Our captain will save us!',12,0,100,0,0,0,7348,0,0,0,'Redpath Militia - on arrival'),
(10950,0,2,'Fight!  Fight for your families!',12,0,100,0,0,0,7349,0,0,0,'Redpath Militia - on arrival'),
(10950,0,3,'The Scourge will not prevail!',12,0,100,0,0,0,7350,0,0,0,'Redpath Militia - on arrival'),
(10950,0,4,'Do not give up!  Shed your blood for Darrowshire!',12,0,100,0,0,0,7351,0,0,0,'Redpath Militia - on arrival'),
(10950,0,5,'Fight, and we will win this day!',12,0,100,0,0,0,7352,0,0,0,'Redpath Militia - on arrival'),
(10950,0,6,'Fight to your last breath, brothers and sisters!',12,0,100,0,0,0,7353,0,0,0,'Redpath Militia - on arrival'),
(10950,0,7,'Go back to your Lich King, foul creatures!',12,0,100,0,0,0,7354,0,0,0,'Redpath Militia - on arrival');
