-- Western Plaguelands, The Reckoning (27144, Horde): on accept the player watches, from the scene's camera, Lady Sylvanas summon
-- Koltira, condemn him for his friendship with Thassarian and have him dragged in chains into a portal beneath the Undercity; the
-- player's own double stands before her. Only that player sees and hears it; the full scene completes the quest.
-- Legion before: the camp Sylvanas (44451) played the scene herself (SmartAI row 1 + timed list 4445100) for every player around her
-- (one accept per 65 s), each line picked at random from two copies, one a garbled back-translation ("Coltira! Your queen is calling
-- you!", "Tassarian", "the Whip"), with BroadcastTextIDs (444510-444517, 451120-451123) that do not exist; the camp Koltira stayed in
-- his camp beside the summoned one; the credit went to every player within 20 yards; no camera, no double, no scene phase.
-- Sourced (5.4.8 and 7.3.5 DB2, unchanged): 84252 Force Phase (phase 269), 84208 / 84209 / 84218 Summon Sylvanas 45111 / Koltira
-- 45112 / Portal 45114 (SummonProperties 492: personal), 84211 Summon Camera 45113 (161: vehicle; Vehicle 1079, seats 8465-8467
-- CameraMode 42/43), 84258 Summon Your Doppelganger 45127 + 84259 Mirror Image Aura, 84239 Chain 01, 84214 / 84219 / 84221 Channel
-- Target Sylvanas / Koltira / Portal, 84257 Cancel Phase and Teleport; broadcast_text 45245-45256 and their frFR (hotfixes_legion);
-- the summon spots (TDB 4.4.2 spell_target_position, sniffed); the dialogue order from the 2010-08-20 Wowhead transcript.
-- Ours (as MoP e9f546ce): who casts what and when (npc_wpl_reckoning_sylvanas), the seats per shot, the orientations, the condition
-- targets, the actors' level (Sylvanas 83 as the camp one), the double's model (the GM-view Rocket Chicken 22903 beside the invisible
-- model 11686 was picked for half the doubles).
-- Replaces Legion's Lady Sylvanas Windrunner SmartAI (44451 row 1 and timed list 4445100 rows 0-17: the scene above; row 0 went in
-- 2026_11_20_21) by npc_wpl_sylvanas_andorhal (before: SmartAI with only these rows), Koltira 45112's walk (row 0) and the portal
-- 45114's Cosmetic Chains 54549 (row 0) by npc_wpl_reckoning_actor, and Legion's creature_text 44451 groups 0-7 and 45112 groups 0-3
-- (two copies each, see above) by 45111 groups 0-7 and 45112 groups 0-3 from the broadcast texts (frFR from their broadcast texts).
-- Overwrites creature_template AIName/ScriptName of 44451, 45111-45114, 45127, VehicleId 0 -> 1079 on 45113, level 1 -> 83 on 45111;
-- creature_template_wdb 45127 Displayid2 22903 -> 0.
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_wpl_sylvanas_andorhal' WHERE `entry`=44451;
DELETE FROM `smart_scripts` WHERE `entryorguid`=44451 AND `source_type`=0 AND `id`=1;
DELETE FROM `smart_scripts` WHERE `entryorguid`=4445100 AND `source_type`=9;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_wpl_reckoning_sylvanas', `minlevel`=83, `maxlevel`=83 WHERE `entry`=45111;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_wpl_reckoning_actor' WHERE `entry` IN (45112,45114,45127);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (45112,45114) AND `source_type`=0 AND `id`=0;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_wpl_reckoning_actor', `VehicleId`=1079 WHERE `entry`=45113;
UPDATE `creature_template_wdb` SET `Displayid2`=0 WHERE `Entry`=45127 AND `Displayid2`=22903;

DELETE FROM `spell_target_position` WHERE `id` IN (84208,84209,84211,84218,84257,84258);
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(84208,0,1540.15,-1692.18,57.4204,1.71042),
(84209,0,1538.52,-1670.59,67.9833,4.79704),
(84211,0,1539.97,-1685.39,57.4887,4.78526),
(84218,0,1536.95,-1693.85,57.4268,1.12398),
(84257,0,1536.13,-1685.16,57.3901,5.43029),
(84258,0,1540.15,-1688.18,57.4204,1.71042);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (84252,84239,84259,84214,84219,84221) AND `ScriptName` LIKE 'spell_wpl_reckoning_%';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(84252,'spell_wpl_reckoning_force_phase'),
(84239,'spell_wpl_reckoning_chain'),
(84259,'spell_wpl_reckoning_mirror_image'),
(84214,'spell_wpl_reckoning_channel_target'),
(84219,'spell_wpl_reckoning_channel_target'),
(84221,'spell_wpl_reckoning_channel_target');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (84239,84259,84214,84219,84221);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,7,84259,0,0,31,0,3,45127,0,0,0,'','Mirror Image Aura (The Reckoning) - target Your Doppelganger'),
(13,1,84239,0,0,31,0,3,45112,0,0,0,'','The Reckoning: Chain 01 - target Koltira Deathweaver'),
(13,1,84214,0,0,31,0,3,45111,0,0,0,'','The Reckoning: Channel Target Sylvanas - target Lady Sylvanas Windrunner'),
(13,1,84219,0,0,31,0,3,45112,0,0,0,'','The Reckoning: Channel Target Koltira - target Koltira Deathweaver'),
(13,1,84221,0,0,31,0,3,45114,0,0,0,'','The Reckoning: Channel Target Portal - target Portal to Undercity');

-- The dialogue on the scene's actors, from their broadcast texts (sent to the scene's player only: TalkToPlayer)
DELETE FROM `creature_text` WHERE `CreatureID` IN (44451,45111,45112);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(45111,0,0,'Koltira!  Your queen summons you!',14,0,100,0,0,0,45245,0,0,0,'Lady Sylvanas Windrunner - The Reckoning'),
(45111,1,0,'Enough of this insolence.  Do you think that I''m blind to everything that goes on outside of the Undercity?',12,0,100,1,0,0,45247,0,0,0,'Lady Sylvanas Windrunner - The Reckoning'),
(45111,2,0,'No thanks to you.  Andorhal should have been ours days ago, when we defeated the Scourge.',12,0,100,1,0,0,45249,0,0,0,'Lady Sylvanas Windrunner - The Reckoning'),
(45111,3,0,'I know your secret, Koltira.  I''m aware of your friendship with the Alliance death knight, Thassarian.',12,0,100,1,0,0,45250,0,0,0,'Lady Sylvanas Windrunner - The Reckoning'),
(45111,4,0,'Arthas clearly failed when he created his death knights.  You are still weak.',12,0,100,1,0,0,45252,0,0,0,'Lady Sylvanas Windrunner - The Reckoning'),
(45111,5,0,'Fortunately, I have agents that can help you... erase this weakness.  Beneath the Undercity you go.',12,0,100,1,0,0,45253,0,0,0,'Lady Sylvanas Windrunner - The Reckoning'),
(45111,6,0,'Shh... quiet, death knight.  When I''m finished with you, your fear will be gone.',12,0,100,0,0,0,45255,0,0,0,'Lady Sylvanas Windrunner - The Reckoning'),
(45111,7,0,'You can thank me later.',12,0,100,1,0,0,45256,0,0,0,'Lady Sylvanas Windrunner - The Reckoning'),
(45112,0,0,'Your highness.  I deliver to you... Andorhal.',12,0,100,0,0,0,45246,0,0,0,'Koltira Deathweaver - The Reckoning'),
(45112,1,0,'I... your majesty, we were victorious!',12,0,100,1,0,0,45248,0,0,0,'Koltira Deathweaver - The Reckoning'),
(45112,2,0,'Y... your majesty...',12,0,100,0,0,0,45251,0,0,0,'Koltira Deathweaver - The Reckoning'),
(45112,3,0,'No!',14,0,100,0,0,0,45254,0,0,0,'Koltira Deathweaver - The Reckoning');
DELETE FROM `creature_text_locale` WHERE `CreatureID` IN (44451,45111,45112);
INSERT INTO `creature_text_locale` (`CreatureID`,`GroupID`,`ID`,`Locale`,`Text`) VALUES
(45111,0,0,'frFR','Koltira ! Ta reine te demande !'),
(45111,1,0,'frFR','Assez d''insolence. Crois-tu que je sois aveugle pour tout ce qui se passe hors de Fossoyeuse ?'),
(45111,2,0,'frFR','Pas grâce à toi. Andorhal aurait dû tomber depuis plusieurs jours, quand nous avons abattu le Fléau.'),
(45111,3,0,'frFR','Je connais ton secret, Koltira. Je sais l’amitié qui te lie au chevalier de la mort de l’Alliance, Thassarian.'),
(45111,4,0,'frFR','Arthas a clairement échoué en créant ses chevaliers de la mort. Vous êtes toujours faibles.'),
(45111,5,0,'frFR','Heureusement, je dispose d’agents qui peuvent vous aider à... effacer cette faiblesse. Tu vas faire un tour sous Fossoyeuse.'),
(45111,6,0,'frFR','Chut... Tiens-toi tranquille, chevalier. Quand j’en aurai terminé avec toi, ta peur aura disparu.'),
(45111,7,0,'frFR','Tu me remercieras plus tard.'),
(45112,0,0,'frFR','Votre majesté. Je vous apporte... Andorhal.'),
(45112,1,0,'frFR','Mais... majesté, nous sommes victorieux !'),
(45112,2,0,'frFR','V... votre majesté...'),
(45112,3,0,'frFR','Non !');
