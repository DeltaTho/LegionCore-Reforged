-- The Lost Isles, 27139 Hobart Needs You: Foreman Dampwick says "Hobart's right behind you, <sir/ma'am>." on accept.
-- What the player sees: on taking 27139 from Foreman Dampwick in the Town-in-a-Box, Dampwick says his line (the next quest
-- giver, Hobart, stands a few yards behind).
-- Legion today: 36471 runs SmartAI with one row (id 0, 24945 accept -> line 1); nothing on 27139. The text exists
-- (creature_text 36471 group 0, BroadcastTextID 49888, from the sniff).
-- Sourced: wiki Hobart Needs You "On accept"; TDB creature_text 36471. Port of MoP 2026_12_12_39 (L3 F03), as a row of its own
-- (MoP's ids 10/11 do not exist here; Legion's id 0 is L4's 24945 line and stays).
-- Idempotent: deletes only the row it inserts.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36471 AND `source_type` = 0 AND `id` = 1 AND `link` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36471,0,1,0,'',19,0,100,0,27139,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Foreman Dampwick - On Quest Hobart Needs You Accepted - Say Line 0');
