-- Northern Barrens: Waptor Twapping (14068) - every loaded trap holds a Wittle Waptor, and Kala'ma's two lines on the hand-in.
-- Legion: the Woaded Waptor Twap 195239 (summoned by the trap 34831 when a raptor reaches it, Legion's native SmartAI) holds the
-- quest item 46851 at 99.2575 %, so about one catch in 135 came up empty; Kala'ma 34828 had no AI and said nothing on the hand-in.
-- Sourced: Kala'ma's lines (BroadcastText 35118, 35119; Wowhead 14068 comment 2011-03-02), the item's place in the chest's loot
-- (Legion's own row, quest-only). Ours: 100 % (the dossier's ruling, the quest drop rule: a catch is the objective itself), the
-- line timings 1 s and 5 s after the reward (as MoP 5.4.8 fb1dfdb4's).
-- Kept from Legion: the trap, the raptors' distance-driven runs, the chest and its 10 s life (dossier H4).
-- frFR: both lines carry their BroadcastTextID, whose frFR text the core sends.
UPDATE `gameobject_loot_template` SET `Chance` = 100 WHERE `Entry` = 27298 AND `Item` = 46851 AND `QuestRequired` = 1 AND `Chance` < 100;

DELETE FROM `creature_text` WHERE `CreatureID` = 34828 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34828, 0, 0, 'Oh - I fowgot the voodoo to enwawge them.', 12, 0, 100, 0, 0, 0, 35118, 0, 0, 0, 'Kala''ma - Waptor Twapping rewarded'),
(34828, 1, 0, '...We''re gonna need some smawwer twolls!', 12, 0, 100, 0, 0, 0, 35119, 0, 0, 0, 'Kala''ma - Waptor Twapping rewarded');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 34828 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE (`entryorguid` = 34828 AND `source_type` = 0 AND `id` = 0) OR (`entryorguid` = 3482800 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34828, 0, 0, 0, '', 20, 0, 100, 0, 14068, 0, 0, 0, 0, 80, 3482800, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Kala''ma - On Quest ''Waptor Twapping'' Rewarded - Run Script'),
(3482800, 9, 0, 0, '', 0, 0, 100, 0, 1000, 1000, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Kala''ma - On Script - Say Line 0'),
(3482800, 9, 1, 0, '', 0, 0, 100, 0, 4000, 4000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Kala''ma - On Script - Say Line 1');
