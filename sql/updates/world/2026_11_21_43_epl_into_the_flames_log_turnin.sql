-- Eastern Plaguelands, Into the Flames (27482): offered on the ziggurat when Out of the Ziggurat is handed in from the log,
-- and handed in from the log once the body has burned ("End: Automatic"); the summoned Vex'tul is no quest giver.
-- SHIPS ONLY WITH scope A's follower lifetime (the summoned Vex'tul 45741 despawns when aura 85334 goes): Legion's Vex'tul
--   despawns only on a 27482 reward given by him (smart_scripts 45741 id 0); with a log turn-in he would otherwise follow
--   the player out of Zul'Mashar until logout.
-- Sourced: both TDBs (4.4.2, 12.1.0) Flags 589824 = AUTO_ACCEPT | AUTOCOMPLETE on 27482, 45741 npcflag 0 and no quest
--   rows, 27482's ender 45574; wiki "End: Automatic". 27481 already has AUTOCOMPLETE in Legion (Flags 134283272).
-- Overwrites / removes: quest_template 27482 Flags 0 -> 589824 (Legion's 0 lacks even SHARABLE, which all 13 sibling
--   quests carry: a fill-in, not a sniff); creature_queststarter 45741/27482; creature_questender 45741/27481 and
--   45741/27482; creature_template 45741 npcflag 2 -> 0. Kept: 45574 as starter and ender of 27481 / 27482 (re-take after
--   a drop), the bunny's credit (smart_scripts 45738 id 0).
UPDATE `quest_template` SET `Flags`=589824 WHERE `ID`=27482;
DELETE FROM `creature_queststarter` WHERE `id`=45741 AND `quest`=27482;
DELETE FROM `creature_questender` WHERE `id`=45741 AND `quest` IN (27481,27482);
UPDATE `creature_template` SET `npcflag`=0 WHERE `entry`=45741;
