-- Kezan KTC HQ: Sister Goldskimmer's drive-by Fortitude (KA1 row 62).
--
-- Sister Goldskimmer (34692) buffs Power Word: Fortitude on a player who passes her without it and says a line
--    (Wowhead 2011-07-19 [+11] "buffs you ... if you are near her and do not have the buff"; TDB 4.4.2 / 12.1.0: OOC LoS
--    1-8 yd, cast 74973 + say 0; BT 36721-36728).
--    Legion: SmartAI id 0 OOC_LOS (noHostile 1, 8 yd, cd 5-6 s) casts 74973 triggered on SMART_TARGET_PLAYER_RANGE 0-8: every
--    player within 8 yd is re-buffed on every trigger, whether he has the buff or not, and she never speaks (no creature_text).
--    Now: the cast goes to the invoker (the player who came into sight), only when he lacks 74973 (conditions on a SmartAI row
--    are checked, SmartScript.cpp ProcessEvent), and is linked to a random line of her set (they use $n / $g: the invoker
--    is a player, so the tokens fill in). Removed Legion row: smart_scripts 34692 id 0 (replaced).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34692 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34692,0,0,1,'',10,0,100,0,1,8,5000,6000,0,11,74973,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sister Goldskimmer - Within 1-8 Range Out of Combat LoS - Cast Power Word: Fortitude on the player (without the buff)'),
(34692,0,1,0,'',61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sister Goldskimmer - Linked - Say Line 0 to the player');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 34692 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,34692,0,0,32,0,16,0,0,0,0,'','Sister Goldskimmer - Fortitude only for players'),
(22,1,34692,0,0,1,0,74973,0,0,1,0,'','Sister Goldskimmer - Fortitude only when the player lacks it');
DELETE FROM `creature_text` WHERE `CreatureID` = 34692 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34692, 0, 0, 'I really should charge you for that.', 12, 0, 100, 1, 0, 0, 36721, 0, 0, 0, 'Sister Goldskimmer - Fortitude'),
(34692, 0, 1, 'Light be with you... for the very low price of a one silver tithe!', 12, 0, 100, 1, 0, 0, 36722, 0, 0, 0, 'Sister Goldskimmer - Fortitude'),
(34692, 0, 2, 'Nothing wrong with a little drive-by fortitude!', 12, 0, 100, 1, 0, 0, 36723, 0, 0, 0, 'Sister Goldskimmer - Fortitude'),
(34692, 0, 3, 'Hope you don''t mind the extra fortitude, boss-$g man : lady;.', 12, 0, 100, 1, 0, 0, 36724, 0, 0, 0, 'Sister Goldskimmer - Fortitude'),
(34692, 0, 4, 'That one''s free of charge, $g sir : ma''am;.', 12, 0, 100, 1, 0, 0, 36725, 0, 0, 0, 'Sister Goldskimmer - Fortitude'),
(34692, 0, 5, 'I was wondering when I''d see you again, $n.', 12, 0, 100, 1, 0, 0, 36726, 0, 0, 0, 'Sister Goldskimmer - Fortitude'),
(34692, 0, 6, 'It''s not much, but it just might keep your green skin intact.', 12, 0, 100, 1, 0, 0, 36727, 0, 0, 0, 'Sister Goldskimmer - Fortitude'),
(34692, 0, 7, 'Just wanted to let you know that we''re all counting on you!', 12, 0, 100, 1, 0, 0, 36728, 0, 0, 0, 'Sister Goldskimmer - Fortitude');
