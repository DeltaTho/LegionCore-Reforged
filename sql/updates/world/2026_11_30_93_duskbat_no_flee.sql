-- Greater Duskbat (1553) / Vampiric Duskbat (1554), as retail: no Sonic Burst, no low-health flee and no Ravage.
-- The base data cast Ravage (3242), then Sonic Burst (8281) at 15% health and fled for help without an emote, which played
-- as an unexplained fear. Retail Wowhead lists none of the three (Vampiric: Draining Touch, Growl; Greater: Flare, Growl);
-- Ravage was dropped from these bats around Cataclysm. The Vampiric Duskbat casts Draining Touch (29363) instead, on the
-- timer Cataclysm gives the Vampiric Mistbat (16354): 6 s into combat, then every 18 s.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (1553, 1554) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `target_type`, `comment`) VALUES
(1554, 0, 0, 0, 0, 0, 100, 0, 6000, 6000, 18000, 18000, 11, 29363, 0, 2, 'Vampiric Duskbat - In Combat - Cast Draining Touch');

-- the Greater Duskbat is left with melee only
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 1553 AND `AIName` = 'SmartAI';
