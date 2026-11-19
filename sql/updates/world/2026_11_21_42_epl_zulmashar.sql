-- Eastern Plaguelands, Zul'Mashar: Out of the Ziggurat (27481) needs Honor and Strength (27449); Into the Flames (27482)
-- has its completion window text; Thresh'jin comes back in three minutes and always drops his body; a Shallow Grave raises
-- its Infected Mossflayer for a player 4 yd away, not 5.3.
-- Sourced: 27481 previous 27449 (wiki; MoP ruling R3, user question 7 "Built: yes"); 27482's completion text (both TDBs);
--   "He now has a 3 minute respawn timer" (comment 2013-07-22); one grave, one troll: "the dirt mounds spawn infected trolls"
--   (27481 comment 2010-12-03 [+9]; "every grave you step on spawns one" is an older, pre-revamp comment on 27479), with
--   TrinityCore's reach (trap data2 8 is a diameter: 4 yd).
-- Overwrites: quest_template_addon 27481 PrevQuestID 0 -> 27449; creature 127585 spawntimesecs 120 -> 180 (Legion's 120 is
--   the zone-wide import default, every Zul'Mashar spawn has it); creature_loot_template 10822 / 61315 Chance 86.9085 -> 100
--   (the quest's only objective from a unique elite: a missed roll costs a respawn; drop-rate rule); gameobject_template
--   177677 Data2 8 -> 6 (Legion reads the trap reach as Data2 * 2/3, GameObject.cpp:602: 8 gave 5.3 yd; 6 gives TC's 4 yd,
--   22 of the graves lie 4-6 yd apart, MoP report 18).
UPDATE `quest_template_addon` SET `PrevQuestID`=27449 WHERE `ID`=27481;
DELETE FROM `quest_offer_reward` WHERE `ID`=27482;
INSERT INTO `quest_offer_reward` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`RewardText`,`VerifiedBuild`) VALUES
(27482,0,0,0,0,0,0,0,0,'Vex''tul has passed on into the next realm.  Your job here in Zul''Mashar is done.$b$bWait, what''s this?  Vex''tul must have dropped it on his way into the fire.',0);
UPDATE `creature` SET `spawntimesecs`=180 WHERE `guid`=127585 AND `id`=10822;
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry`=10822 AND `Item`=61315;
UPDATE `gameobject_template` SET `Data2`=6 WHERE `entry`=177677 AND `type`=6;
