-- Burning Steppes, Done Nothing Wrong (28172 / 28417): at the hand-in to Mouton Flamestar, John J. Keeshan (Alliance) or Ariok
-- (Horde) yells "Flamestar!  I can return these dragons to their kind.  Let me take care of them." and Mouton answers "As you wish.
-- Just make sure they don't come to no harm." 4 s later.
-- Legion before [V]: the two lines exist as sniffed creature_text (47811 group 3 BroadcastTextID 48780, Yell, emote 25; 47779
-- group 3 BroadcastTextID 48781, Say, emote 1), but as timer chatter (MinTimer/MaxTimer) of creatures with no AIName, whose core
-- AIs never play group 3 (ReactorAI/AggressorAI::AddClientVisibility return at once); Ariok 48559 has no text; Mouton had no AI.
-- Nothing was said at the hand-in.
-- Sourced: wiki 28172 "On complete" (both lines, Keeshan for the Alliance, Ariok for the Horde), Wowhead 2011-06-16; texts and
-- emotes from Legion's sniffed rows (kept as they are). Ours (as MoP 7dd0a4f5): the trigger (Mouton's REWARD_QUEST event), the 4 s
-- delay, Ariok's row (BroadcastText 48780 as Keeshan's; no Horde sniff).
-- Legion rows: Mouton 47779 AIName '' -> 'SmartAI' (it had no smart_scripts rows); Legion's creature_text rows are used, not changed.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=47779 AND `ScriptName`='';
DELETE FROM `creature_text` WHERE `CreatureID`=48559 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48559,0,0,'Flamestar!  I can return these dragons to their kind.  Let me take care of them.',14,0,100,25,0,0,48780,0,0,0,'Ariok - Done Nothing Wrong (H) turned in to Mouton');
DELETE FROM `smart_scripts` WHERE `entryorguid`=47779 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47779,0,0,2,'',20,0,100,0,28172,0,0,0,0,1,3,0,0,0,0,0,19,47811,60,0,0,0,0,0,0,'Mouton Flamestar - On Done Nothing Wrong (A) rewarded - John J. Keeshan yells'),
(47779,0,1,2,'',20,0,100,0,28417,0,0,0,0,1,0,0,0,0,0,0,19,48559,60,0,0,0,0,0,0,'Mouton Flamestar - On Done Nothing Wrong (H) rewarded - Ariok yells'),
(47779,0,2,0,'',61,0,100,0,0,0,0,0,0,67,1,4000,4000,0,0,100,1,0,0,0,0,0,0,0,0,'Mouton Flamestar - Linked - Timed event 1 in 4 s'),
(47779,0,3,0,'',59,0,100,0,1,0,0,0,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Mouton Flamestar - On timed event 1 - Say reply');
