-- Echo Isles: Zuni goes with the player twice. At the first bridge towards Kijara's island she catches up (A Troll's Truest
-- Companion 24622), says three lines and runs off when Saving the Young 24623 is taken; in Spitescale Cavern she fights beside the
-- player through No More Mercy 24812 / Territorial Fetish 24813 with kill quips and runs up the hill to the statue when they are done
-- (zone_echo_isles_rides.cpp: at_echo_isles_zuni_bridge, npc_echo_isles_zuni_bridge, spell_echo_isles_zuni_cave_aura,
-- npc_echo_isles_zuni_cave, player_echo_isles_rides).
-- Sourced: the lines and when they are said (warcraft.wiki.gg A Troll's Truest Companion, Saving the Young and No More Mercy, Notes;
-- Wowhead 24813 2011-08-25), their broadcast texts 39066-39070 and 38255-38262 (hotfixes_legion broadcast_text, with sounds); the
-- entries 38930 / 38932 and the aura 73130 Summon Zuni (Lvl 4) Aura, castable only in Spitescale Cavern 4913 (7.3.5 DB2).
-- Ours (MoP's design): AreaTrigger 5677 (the box over the first bridge) as the place she appears; spell_area 73130 in 4913 while either
-- cave quest is in progress (status 8 = incomplete). Player::SetQuestUpdate re-checks only the rows keyed on the quest that changed and
-- removes the aura when none of them fits, so two more rows carry "the other quest is in progress" on each quest's key. They take
-- aura_spell -73132 (Zuni Guardian Aura, which nobody has) only because spell_area's primary key (spell, area, quest_start,
-- aura_spell, racemask, gender, classmask, active_event) has no quest_end: without it they would collide with the first two rows.
-- (The loader would keep them: rows whose race masks share no bit are never duplicates, and racemask 0 shares none.) Quest status masks: NONE 1, COMPLETE 2, INCOMPLETE 8, FAILED 32, REWARDED 64 (99 = all but
-- incomplete).
-- Replaces Legion's creature_text of 38930 group 3 (four rows, two of them German, timer chatter: 39066-39069) and of 38932 groups 3
-- and 4 (three German rows: 39070, 38256, 38262). Neither entry was spawned or scripted, so nothing played them; the same broadcast
-- texts are now groups 0-3 / 0-1 with Legion's sniffed emotes kept (5, 6, 1, 1; 1), said by the scripts to the player only. No creature_text_locale rows existed; the broadcast texts
-- carry the translations. 38930 / 38932 had no AI, 5677 no areatrigger row, 73130 no spell_area or spell script row (searched).
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_echo_isles_zuni_bridge' WHERE `entry` = 38930;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_echo_isles_zuni_cave' WHERE `entry` = 38932;

DELETE FROM `creature_text` WHERE `CreatureID` = 38930 AND `GroupID` IN (0, 1, 2, 3);
DELETE FROM `creature_text` WHERE `CreatureID` = 38932 AND `GroupID` IN (0, 1, 3, 4);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(38930, 0, 0, 'Wait up, mon!', 12, 0, 100, 5, 0, 21368, 39066, 0, 0, 0, 'Zuni (Lvl 2) - appears at the bridge'),
(38930, 1, 0, 'You finished with ya trainin'' too? Glad you make it through, mon!', 12, 0, 100, 6, 0, 21370, 39067, 0, 0, 0, 'Zuni (Lvl 2) - at the bridge'),
(38930, 2, 0, 'I know dis is prolly busy work, but I don''t mind. Dese baby raptors are cute lil devils.', 12, 0, 100, 1, 0, 21371, 39068, 0, 0, 0, 'Zuni (Lvl 2) - at the bridge'),
(38930, 3, 0, 'Try not ta make me look too bad, eh?', 12, 0, 100, 1, 0, 21373, 39069, 0, 0, 0, 'Zuni (Lvl 2) - Saving the Young accepted'),
(38932, 0, 0, 'Ha! I caught up with ya! Let''s stick together in ''ere, okay?', 12, 0, 100, 1, 0, 21387, 39070, 0, 0, 0, 'Zuni (Lvl 4) - catches up in Spitescale Cavern'),
(38932, 1, 0, 'Ya momma was bait fish.', 12, 0, 100, 0, 0, 21375, 38255, 0, 0, 0, 'Zuni (Lvl 4) - naga killed'),
(38932, 1, 1, 'Die snakefish!', 12, 0, 100, 0, 0, 21376, 38256, 0, 0, 0, 'Zuni (Lvl 4) - naga killed'),
(38932, 1, 2, 'If I fished ya up, I''d throw ya back. Waste of good fish meat.', 12, 0, 100, 0, 0, 21378, 38257, 0, 0, 0, 'Zuni (Lvl 4) - naga killed'),
(38932, 1, 3, 'Go suck on a trident.', 12, 0, 100, 0, 0, 21379, 38258, 0, 0, 0, 'Zuni (Lvl 4) - naga killed'),
(38932, 1, 4, 'Ya mest with da wrong trolls, fishhead.', 12, 0, 100, 0, 0, 21380, 38259, 0, 0, 0, 'Zuni (Lvl 4) - naga killed'),
(38932, 1, 5, 'Ya about to be darkspeared.', 12, 0, 100, 0, 0, 21382, 38260, 0, 0, 0, 'Zuni (Lvl 4) - naga killed'),
(38932, 1, 6, 'Wow. Ya even ugly for a naga.', 12, 0, 100, 0, 0, 21384, 38261, 0, 0, 0, 'Zuni (Lvl 4) - naga killed'),
(38932, 1, 7, 'Oi mon, it reeks of bad fish in ''ere.', 12, 0, 100, 0, 0, 21385, 38262, 0, 0, 0, 'Zuni (Lvl 4) - naga killed');

DELETE FROM `areatrigger_scripts` WHERE `entry` = 5677;
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(5677, 'at_echo_isles_zuni_bridge');

DELETE FROM `spell_area` WHERE `spell` = 73130 AND `area` = 4913;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(73130, 4913, 24812, 0, 0, 0, 0, 0, 2, 1, 8, 0),
(73130, 4913, 24813, 0, 0, 0, 0, 0, 2, 1, 8, 0),
(73130, 4913, 24812, 24813, -73132, 0, 0, 0, 2, 1, 99, 8),
(73130, 4913, 24813, 24812, -73132, 0, 0, 0, 2, 1, 99, 8);

DELETE FROM `spell_script_names` WHERE `spell_id` = 73130 AND `ScriptName` = 'spell_echo_isles_zuni_cave_aura';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(73130, 'spell_echo_isles_zuni_cave_aura');
