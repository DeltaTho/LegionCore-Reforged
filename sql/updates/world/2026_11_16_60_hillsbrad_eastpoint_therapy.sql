-- Hillsbrad Foothills, Eastpoint Tower: Nils Beerot holds his therapy session with Drull and Tog'thar every few minutes; the two
-- sit on his couches, and Nils greets players with his own text.
-- Sourced: the lines (broadcast texts 49325-49342, frFR in hotfixes broadcast_text_locale), the session's order and "replies not
-- linked, every so often" (Wowhead 28620 comment, 2010), the sitting ("Now they sit upon my couch", 28620's reward text), Nils's
-- greeting (gossip_menu 12481 -> npc_text 17558, already in Legion). Ours (as on MoP): the 30 s - 2 min first delay, the 2-5 min
-- repeat, the 6 s spacing, the speakers of 49326/49327/49332 (Drull) and 49338 (Tog'thar), the sit state.
-- Legion before this file: no creature_text and no AI on any of the three; Nils's template pointed at gossip menu 0.
-- Drull and Tog'thar keep their generic AI: their lines are group 0, which it never speaks (it uses groups 1-4).
UPDATE `creature_template` SET `AIName`='SmartAI', `gossip_menu_id`=12481 WHERE `entry`=49201;
DELETE FROM `creature_text` WHERE `CreatureID` IN (49201,2239,2238);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(49201,0,0,'It has now been six weeks since your release. Are you ready to have the shackles removed?',12,0,100,0,0,0,49325,0,0,0,'Nils Beerot - therapy opening'),
(49201,1,0,'My official diagnosis is that you are both idiots! IDIOTS I SAY!',12,0,100,1,0,0,49342,0,0,0,'Nils Beerot - therapy closing'),
(2239,0,0,'I need time to think. It... it''s too soon.',12,0,100,0,0,0,49326,0,0,0,'Drull - therapy (speaker inferred)'),
(2239,0,1,'Six weeks? I spent six years in Durnholde! You cannot possibly expect me to just throw aside something that has been a part of my life for so long!',12,0,100,0,0,0,49327,0,0,0,'Drull - therapy (speaker inferred)'),
(2239,0,2,'What I want to know is this: WHY DO YOU CARE IF I HAVE A BALL AND CHAIN SHACKLED TO MY ANKLE!?',12,0,100,0,0,0,49328,0,0,0,'Drull - therapy'),
(2239,0,3,'Can''t you just see me for me, doc? Why does it always have to be about Teddy?',12,0,100,0,0,0,49329,0,0,0,'Drull - therapy'),
(2239,0,4,'NO, DAMN IT! For the hundredth time, NO!',12,0,100,0,0,0,49330,0,0,0,'Drull - therapy'),
(2239,0,5,'You''ll be free to take it off when I die.',12,0,100,0,0,0,49331,0,0,0,'Drull - therapy'),
(2239,0,6,'You know, when I was first captured I hated Teddy. He dug into my skin and prevented me from moving around freely. But let me tell you something, doc; after six years with the guy I can honestly say that I have feelings for him.',12,0,100,0,0,0,49332,0,0,0,'Drull - therapy (speaker inferred)'),
(2238,0,0,'I''m with Drull, doc. Laverne and I are happy together. Why try and separate us?',12,0,100,0,0,0,49333,0,0,0,'Tog''thar - therapy'),
(2238,0,1,'And we don''t appreciate you refering to our friends as a ''ball and chain,'' doc.',12,0,100,0,0,0,49336,0,0,0,'Tog''thar - therapy'),
(2238,0,2,'I''d go back if I could. I had a life in Durnholde. Towards the end there I was beaten maybe once a week at MOST.',12,0,100,0,0,0,49338,0,0,0,'Tog''thar - therapy (speaker inferred)'),
(2238,0,3,'Frankly, I''m getting a little tired of these therapy sessions. We''re fine! Just let us go.',12,0,100,0,0,0,49341,0,0,0,'Tog''thar - therapy');
-- Event 1 UPDATE_OOC (first min/max, repeat min/max); action 80 CALL_TIMED_ACTIONLIST (list, timer type 0 = out of combat);
-- action 1 TALK (group); action 84 SIMPLE_TALK (group, spoken by the target); targets 1 SELF, 19 CLOSEST_CREATURE (entry, range).
DELETE FROM `smart_scripts` WHERE (`entryorguid`=49201 AND `source_type`=0) OR (`entryorguid`=4920100 AND `source_type`=9);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49201,0,0,0,'',1,0,100,0,30000,120000,120000,300000,0,80,4920100,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Nils Beerot - Out of Combat - Start therapy session'),
(4920100,9,0,0,'',0,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Nils Beerot - Script - Say opening'),
(4920100,9,1,0,'',0,0,100,0,6000,6000,0,0,0,84,0,0,0,0,0,0,19,2239,20,0,0,0,0,0,0,'Nils Beerot - Script - Drull answers'),
(4920100,9,2,0,'',0,0,100,0,6000,6000,0,0,0,84,0,0,0,0,0,0,19,2238,20,0,0,0,0,0,0,'Nils Beerot - Script - Tog''thar answers'),
(4920100,9,3,0,'',0,0,100,0,6000,6000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Nils Beerot - Script - Say diagnosis');
-- Drull and Tog'thar sit: MoP's StandState 1 is byte 0 of Legion's bytes1 (Legion's rows: bytes1 0, bytes2 1, kept). One spawn
-- each in Legion, both on the couches.
UPDATE `creature_template_addon` SET `bytes1`=1 WHERE `entry` IN (2238,2239);
