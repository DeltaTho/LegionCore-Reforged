-- Eastern Plaguelands, Fiona's Caravan: Fiona's line on accepting Onward and Gidwin's grumbling between the rides, each said
-- to the player who sees the speaker. DATA HALF of npc_epl_fiona / npc_epl_gidwin_idle (zone_eastern_plaguelands_caravan.cpp).
--
--  * Before (Legion): Fiona's accept line came from her SmartAI (removed with UWOW's ride in 2026_11_21_04), said to everyone
--    in range from a row without a broadcast id (English only); her other six rows and Gidwin 45431's twelve were UWOW's
--    ride-1 banter (now spoken on the ride's own passengers), with two of his Crown Guard lines among them; nothing made the
--    staged Gidwins speak.
--  * Sourced: the lines and their broadcast ids (wiki 27373 "Alright, Gidwin... deep breaths...", 27455, 27466; TDB 4.4.2);
--    frFR comes from the client data (hotfixes_legion broadcast_text_locale has all twelve).
--  * Removed Legion rows: creature_text 45417 (7: the accept line without broadcast id and UWOW's ride banter, whose lines
--    return on 45941) with their two frFR fill-ins, 45431 (12: UWOW's ride banter, returning on 46173, and two Crown Guard
--    lines that return in the group below with their two siblings).

UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_epl_fiona' WHERE `entry`=45417;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_epl_gidwin_idle' WHERE `entry` IN (45431,45730);

DELETE FROM `creature_text` WHERE `CreatureID` IN (45417,45431,45730);
DELETE FROM `creature_text_locale` WHERE `CreatureID`=45417 AND `GroupID` IN (0,1) AND `ID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(45417,0,0,'By the way, you''re welcome to borrow any supplies you find inside the caravan... as long as you bring them back when you''re done!',12,0,100,0,0,0,46090,0,0,0,'Fiona - on accepting Onward'),
(45431,0,0,'Alright, Gidwin... deep breaths...',12,0,100,0,0,0,46104,0,0,0,'Gidwin Goldbraids - pacing at Crown Guard Tower'),
(45431,0,1,'What''s the holdup, Fiona?',12,0,100,0,0,0,46103,0,0,0,'Gidwin Goldbraids - pacing at Crown Guard Tower'),
(45431,0,2,'I can''t BELIEVE that we''re stopping!  We''ve got a duty to do here!',12,0,100,0,0,0,46100,0,0,0,'Gidwin Goldbraids - pacing at Crown Guard Tower'),
(45431,0,3,'Why haven''t we left yet?  I''m ready to head off on my own if we don''t get going.',12,0,100,0,0,0,46101,0,0,0,'Gidwin Goldbraids - pacing at Crown Guard Tower'),
(45431,1,0,'Tarenar, you dolt!  The chapel is twenty yards away!  Let''s get moving!',12,0,100,0,0,0,45815,0,0,0,'Gidwin Goldbraids - by the statue of Light''s Hope'),
(45431,1,1,'Come on already!  Let''s go!',12,0,100,0,0,0,45814,0,0,0,'Gidwin Goldbraids - by the statue of Light''s Hope'),
(45431,1,2,'Can we go yet, Tarenar?  I want to join the Crusade!',12,0,100,0,0,0,45816,0,0,0,'Gidwin Goldbraids - by the statue of Light''s Hope'),
(45730,0,0,'That useless blood elf!  We have a DUTY to perform, and he wastes our time!',12,0,100,0,0,0,46108,0,0,0,'Gidwin Goldbraids - in the Eastwall tower'),
(45730,0,1,'I don''t know why I put up with his nonsense.  He never takes anything seriously.',12,0,100,0,0,0,46109,0,0,0,'Gidwin Goldbraids - in the Eastwall tower'),
(45730,0,2,'Tyrosus himself sent us to Northdale!  So why are we wasting our time with upstart nerubians?!',12,0,100,0,0,0,46110,0,0,0,'Gidwin Goldbraids - in the Eastwall tower'),
(45730,0,3,'I''ll throw my hammer upside his head if he makes us wait any longer.',12,0,100,0,0,0,46111,0,0,0,'Gidwin Goldbraids - in the Eastwall tower');
