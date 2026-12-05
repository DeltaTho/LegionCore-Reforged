-- Northern Barrens: Mor'shan Caravan Pick-Up (29109), the arrival at Dreadmist Camp and the Burning Blade ambush get their lines.
-- Legion before: at the last waypoint (16) the Chief Caravan Kodo 52209 credited the rider, ejected everybody and summoned the
-- netted Balgor 52227 and the three ambushers 52274-52276 on the same tick. Balgor never hailed his sister, Nagala Whipshank 52207
-- never answered and never cried out when he was carried off, Balgor never noticed the attack, and the ambusher's "The fat one!"
-- (52276 group 1) had no broadcast text (the base text even read "fine" where the client text says "nice").
-- Now (the lines and their order are sourced: MoP aca3010f1 / bef3865ac from the wiki's 29109 transcript, BT 50968 50969 50954
-- 50971 50975 in the 7.3.5 broadcast_text, frFR rows present):
--   * on arrival the credit comes at once, as before (kept: a logout during the scene keeps it), and Balgor (accessory 344310,
--     still in his seat) calls "Ho, Nagala! How about some lunch for your starving brother?";
--   * 5 s later Nagala, 23 yd away at her camp, answers "You've grown a few inches around the waist, little brother! ...";
--   * 6 s later Balgor says "We're here. Just wait a moment while we load up---HEY! What's happening!?" and Legion's own chain
--     goes on unchanged from there: the eject, the netted Balgor, the three ambushers and their lines;
--   * the ambusher's "The fat one! He'll make for a nice sacrifice." carries BT 50975;
--   * when the netted Balgor's "Help! Let me go!" ends and the ambushers carry him off, Nagala cries "Balgor! No!".
-- Ours: the 5 s / 6 s pauses (MoP's script uses the same), Legion's speakers kept (MoP gives "The fat one" to 52274; Legion's
-- sniff-era rows give it to 52276 and the text falls back to Text1 for a male speaker, DB2Manager::GetBroadcastTextValue),
-- Nagala's lines as says (she stands 23 yd from the kodo's stop, inside ListenRange.Say 40; MoP made them yells for 46 yd).
-- Overwrites Legion's smart_scripts 52209 id 13 (link 14 -> 27: the eject and the ambush now follow Balgor's "HEY!" instead of
-- the credit; the credit itself is unchanged) and creature_text 52276 group 1 (BroadcastTextID 0 -> 50975, Text to the client
-- text). Adds creature_text 344310 groups 7-8 and 52207 groups 0-1, smart_scripts 52209 ids 27-31, 344310 ids 7-8, 52227 id 5.
DELETE FROM `creature_text` WHERE `CreatureID`=344310 AND `GroupID` IN (7,8);
DELETE FROM `creature_text` WHERE `CreatureID`=52207 AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(344310,7,0,'Ho, Nagala! How about some lunch for your starving brother?',12,0,100,0,0,0,50968,0,0,0,'Balgor Whipshank - ride 3 arrival at Dreadmist Camp'),
(344310,8,0,'We''re here. Just wait a moment while we load up---HEY! What''s happening!?',12,0,100,0,0,0,50954,0,0,0,'Balgor Whipshank - ambush starts'),
(52207,0,0,'You''ve grown a few inches around the waist, little brother! Come down here and give your sister a hug!',12,0,100,0,0,0,50969,0,0,0,'Nagala Whipshank - greets Balgor'),
(52207,1,0,'Balgor! No!',12,0,100,0,0,0,50971,0,0,0,'Nagala Whipshank - Balgor carried off');
UPDATE `creature_text` SET `BroadcastTextID`=50975, `Text`='The fat one! He''ll make for a nice sacrifice.' WHERE `CreatureID`=52276 AND `GroupID`=1 AND `ID`=0;

UPDATE `smart_scripts` SET `link`=27 WHERE `entryorguid`=52209 AND `source_type`=0 AND `id`=13;
DELETE FROM `smart_scripts` WHERE `entryorguid`=52209 AND `source_type`=0 AND `id` IN (27,28,29,30,31);
DELETE FROM `smart_scripts` WHERE `entryorguid`=344310 AND `source_type`=0 AND `id` IN (7,8);
DELETE FROM `smart_scripts` WHERE `entryorguid`=52227 AND `source_type`=0 AND `id`=5;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52209,0,27,28,'',61,0,100,0,0,0,0,0,0,45,3,8,0,0,0,0,11,344310,8,0,0,0,0,0,0,'Chief Caravan Kodo - Linked (arrival credit) - Set data 3 8 on Balgor (Ho, Nagala!)'),
(52209,0,28,0,'',61,0,100,0,0,0,0,0,0,67,2,5000,5000,0,0,100,1,0,0,0,0,0,0,0,0,'Chief Caravan Kodo - Linked - Timed event 2 in 5 s'),
(52209,0,29,30,'',59,0,100,0,2,0,0,0,0,1,0,0,0,0,0,0,19,52207,60,0,0,0,0,0,0,'Chief Caravan Kodo - On timed event 2 - Nagala Whipshank says group 0 (hug)'),
(52209,0,30,0,'',61,0,100,0,0,0,0,0,0,67,3,6000,6000,0,0,100,1,0,0,0,0,0,0,0,0,'Chief Caravan Kodo - Linked - Timed event 3 in 6 s'),
(52209,0,31,14,'',59,0,100,0,3,0,0,0,0,45,3,9,0,0,0,0,11,344310,8,0,0,0,0,0,0,'Chief Caravan Kodo - On timed event 3 - Set data 3 9 on Balgor (HEY!), then the eject and the ambush'),
(344310,0,7,0,'',38,0,100,0,3,8,0,0,0,1,7,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Balgor Whipshank - On data 3 8 - Say group 7 (Ho, Nagala!)'),
(344310,0,8,0,'',38,0,100,0,3,9,0,0,0,1,8,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Balgor Whipshank - On data 3 9 - Say group 8 (HEY!)'),
(52227,0,5,0,'',52,0,100,0,0,52227,0,0,0,1,1,0,0,0,0,0,19,52207,60,0,0,0,0,0,0,'Balgor Whipshank (netted) - On Help! over - Nagala Whipshank says group 1 (Balgor! No!)');
