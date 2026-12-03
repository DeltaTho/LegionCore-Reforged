-- Kezan (KA2, MoP ledger 55 / and 119): Megs Dreadshredder's lines for Rolling with my Homies (14071)
-- and Robbing Hoods (14121); 14071 as both TDBs (auto-accepted, keys kept, Keys to the Hot Rod reminder).
--
-- Legion: Megs 34874 has no creature_text. Her SmartAI (ids 0-3, UWOW) on accepting 14071 summons public stand-ins of the
-- homie followers 34958 / 34957 / 34959 next to the (invisible) homies for 300 s and sets unit flags 0x8200 on every 34959
-- within 200 yd. Those copies are seen by every player near, carry npcflag 3/3/1 and never move; they go with this file
-- (the real homies 34890 / 34892 / 34954 become visible to the player on 14071 in 2026_12_22_14; event brief E1).
-- 14071 Flags 8 (TDB 4.4.2 / 12.1.0: 0x3A0000 = DISPLAY_ITEM_IN_TRACKER | AUTO_ACCEPT | PLAYER_CAST_ON_ACCEPT |
-- PLAYER_CAST_ON_COMPLETE); Player::RewardQuest destroys the StartItem (the keys 46856) at the hand-in unless SpecialFlags
-- has 0x10 NOT_REMOVE_SOURCE (Player.cpp ~19647, TakeQuestSourceItem), so every player needs Megs' spare set for 14121.
-- Sourced: TDB 4.4.2 / 12.1.0 SmartAI 34874 (14071 taken: say 0 then boss emote 1; 14071 finished: say 2; 14121 taken:
-- boss emote 3; gossip hello: random emote 1/3/5/6) and creature_text 34874 (BroadcastText 49019, 48504, 49020, 48844);
-- wiki Rolling with my Homies (On accept / On complete); Wowhead 14071 2010-07-15 [+7] (keys kept after the quest) and
-- 28607's own text ("a spare set").
-- Ours: the two hints are boss whispers (type 42: CreatureTextMgr sends them to the invoker only) instead of the sniffed boss
-- emote 41, so bystanders at the hub do not get another player's key or loot hint (Legion has no TextRange). The keys'
-- reminder aura 91551 by spell_area (MoP's row: 14071 taken/complete/rewarded until 14125 is rewarded, not while 66908).
DELETE FROM `creature_text` WHERE `CreatureID` = 34874 AND `GroupID` IN (0, 1, 2, 3);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34874, 0, 0, 'Ooh, I think you''re gonna like this, boss!', 12, 0, 100, 1, 0, 0, 49019, 0, 0, 0, 'Megs Dreadshredder - 14071 accepted'),
(34874, 1, 0, 'Use the Keys to the Hot Rod |TInterface\\Icons\\inv_misc_key_12.blp:32|t to get into your car. Pick up your friends, Izzy, Ace, and Gobber.', 42, 0, 100, 0, 0, 0, 48504, 0, 0, 0, 'Megs Dreadshredder - 14071 accepted, key hint (boss whisper: the player only)'),
(34874, 2, 0, 'There they are! Okay, you three make sure that you help $g him : her; out today. $G He''s : She''s; got a lot of stuff to take care of before the party!', 12, 0, 100, 1, 0, 0, 49020, 0, 0, 0, 'Megs Dreadshredder - 14071 rewarded'),
(34874, 3, 0, 'Use your Hot Rod |TInterface\\Icons\\inv_misc_key_12.blp:32|t to run over Hired Looters and get their loot.', 42, 0, 100, 0, 0, 0, 48844, 0, 0, 0, 'Megs Dreadshredder - 14121 accepted, loot hint (boss whisper: the player only)');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34874 AND `source_type` = 0 AND `id` IN (0, 1, 2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34874, 0, 0, 1, '', 19, 0, 100, 0, 14071, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Megs Dreadshredder - On Quest 14071 Accepted - Say Line 0'),
(34874, 0, 1, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Megs Dreadshredder - Linked - Boss Whisper Line 1 (Hot Rod keys)'),
(34874, 0, 2, 0, '', 20, 0, 100, 0, 14071, 0, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Megs Dreadshredder - On Quest 14071 Rewarded - Say Line 2'),
(34874, 0, 3, 0, '', 19, 0, 100, 0, 14121, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Megs Dreadshredder - On Quest 14121 Accepted - Boss Whisper Line 3 (loot hint)'),
(34874, 0, 4, 0, '', 64, 0, 100, 0, 0, 0, 0, 0, 0, 10, 1, 3, 5, 6, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Megs Dreadshredder - On Gossip Hello - Play Random Emote (1, 3, 5, 6)');
UPDATE `quest_template` SET `Flags` = `Flags` | 0x3A0000 WHERE `ID` = 14071;
UPDATE `quest_template_addon` SET `SpecialFlags` = `SpecialFlags` | 0x10 WHERE `ID` = 14071;
DELETE FROM `spell_area` WHERE `spell` = 91551 AND `area` = 4737 AND `quest_start` = 14071 AND `aura_spell` = -66908;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(91551, 4737, 14071, 14125, -66908, 0, 0, 0, 2, 1, 74, 11);
