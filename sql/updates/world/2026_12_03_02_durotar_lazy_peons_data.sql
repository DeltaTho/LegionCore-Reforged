-- Durotar, Lazy Peons: a smacked peon says one of four lines with the "boink" (B_PeonBackToWork), and every peon sleeps on
-- his spot under the trees. Ships with the npc_lazy_peon rework in zone_durotar.cpp (event brief A-EB1); harmless alone.
--
-- Lines. Sourced: both TDBs creature_text 10556 group 0, four lines with Sound 7514 (SoundKit 7514 is in the 7.3.5 DB2;
-- broadcast_text 5774 / 40936 / 40937 / 40938 carry no sound of their own, so CreatureTextMgr plays only creature_text.Sound);
-- Wowhead 2010-12-24 [+16] "smacking peons produces a cartoonish boink -sound"; wiki and Wowhead quote the lines.
-- Legion had three of the four lines (no 40938 "Just was resting eyes!") and no sound. Replaces Legion's creature_text 10556
-- group 0 ids 0-2 (same texts and broadcast ids, Sound 0). frFR comes from broadcast_text_locale (40936-40938 have it).
DELETE FROM `creature_text` WHERE `CreatureID` = 10556 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(10556, 0, 0, 'Ow!  OK, I''ll get back to work, $n!', 12, 1, 100, 0, 0, 7514, 5774, 0, 0, 0, 'Lazy Peon - Awoken by the Foreman''s Blackjack'),
(10556, 0, 1, 'OK boss, I get back to tree-hitting.', 12, 1, 100, 0, 0, 7514, 40937, 0, 0, 0, 'Lazy Peon - Awoken by the Foreman''s Blackjack'),
(10556, 0, 2, 'Just was resting eyes!  Back to work now!', 12, 1, 100, 0, 0, 7514, 40938, 0, 0, 0, 'Lazy Peon - Awoken by the Foreman''s Blackjack'),
(10556, 0, 3, 'Sleepy... so sleepy...', 12, 1, 100, 0, 0, 7514, 40936, 0, 0, 0, 'Lazy Peon - Awoken by the Foreman''s Blackjack');

-- Spot. Sourced: both TDBs, all 20 Lazy Peons idle (MovementType 0). Legion's guid 81334 wandered 7 yd, which fights the
-- script's sleep root and its walk home. The other 19 are idle already.
UPDATE `creature` SET `MovementType` = 0, `spawndist` = 0 WHERE `id` = 10556 AND `guid` = 81334;
