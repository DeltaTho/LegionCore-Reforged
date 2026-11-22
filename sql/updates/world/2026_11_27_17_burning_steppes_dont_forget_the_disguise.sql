-- Burning Steppes, Into the Black Tooth Hovel 28239 / 28432: "Don't forget to put on that disguise!" (broadcast 48439) from Colonel
-- Troteman 48110 (Alliance) / Eitrigg 48568 (Horde) when the quest is accepted (wiki 28239 / 28432 notes).
-- Troteman's line is Legion's own creature_text 48110 group 3 (kept; it was only timer chatter that no AI plays); Keeshan 48109,
-- the Alliance giver, makes the nearest Troteman say it. Eitrigg had no text: group 0 added. New smart_scripts ids 1 on 48109 /
-- 48568; their Legion ids 0 (the disguise on accepting General Thorg'izog) stay. A SAY: every player nearby hears it (Legion's
-- creature_text has no per-row range).
-- Ported-From: MoP 5.4.8 1eb904c6 (the reminder part).
DELETE FROM `creature_text` WHERE `CreatureID`=48568 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48568,0,0,'Don''t forget to put on that disguise!',12,0,100,0,0,0,48439,0,0,0,'Eitrigg - Into the Black Tooth Hovel accepted');
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (48109,48568) AND `source_type`=0 AND `id`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48109,0,1,0,'',19,0,100,0,28239,0,0,0,0,1,3,0,0,0,0,0,19,48110,15,0,0,0,0,0,0,'John J. Keeshan - On Quest Into the Black Tooth Hovel Accepted - Colonel Troteman Say Line 3'),
(48568,0,1,0,'',19,0,100,0,28432,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Eitrigg - On Quest Into the Black Tooth Hovel Accepted - Say Line 0');
