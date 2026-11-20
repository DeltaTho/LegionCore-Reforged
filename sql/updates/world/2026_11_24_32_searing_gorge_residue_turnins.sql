-- Searing Gorge: Burninate offers the Dark Iron residue turn-ins (Gaining Even More Acceptance 7737, Gaining Acceptance 13662) after
-- Welcome to the Brotherhood 28064, Gaining Acceptance can be repeated up to Exalted, and Overseer Oilfist offers Welcome to the
-- Brotherhood again to a player who abandoned it.
-- Legion before [V world_legion 2026-11-20]: 7737 / 13662 PrevQuestID 7722 What the Flux?, which no one starts (retired: Wowhead
-- 13662 2011-08-11 [+44] "quest 7722 has been deleted"), so Burninate never offered either; 13662 one-shot (SpecialFlags 0, no
-- maximum reputation); 28064 had no starter (only 28062's RewardNextQuest), so an abandoned copy could never be taken again.
-- Sourced: residue after 28064 (Wowhead 7737 2010-12-05 / 12-09 / 11-27, 13662 2011-08-11 [+44], 2012-04-28 [+30]; wiki previous =
-- Welcome to the Brotherhood); 13662 repeatable up to Exalted (13662 2011-04-20 [+5], 2012-03-17 [+10]; wiki).
-- Ours (MoP 3e8e677d / 7e17717e): Oilfist (14625, 28064's ender) as its starter; PrevQuestID 28062 (rewarded) keeps it from being
-- offered early. 13662's 59 / 42000 are MoP's values (Thorium Brotherhood, Exalted).
-- SHIP ORDER: with scope C's 28062 / 28064 work (28064 must be reachable), never before it.
-- Replaces: quest_template_addon PrevQuestID 7722 on 7737 / 13662 (-> 28064); 13662 SpecialFlags 0 / RequiredMaxRepFaction 0 /
-- RequiredMaxRepValue 0 (-> 1 / 59 / 42000). 7737 keeps Legion's 59 / 9000 and SpecialFlags 1 (already as MoP).
UPDATE `quest_template_addon` SET `PrevQuestID`=28064 WHERE `ID` IN (7737,13662);
UPDATE `quest_template_addon` SET `SpecialFlags`=1, `RequiredMaxRepFaction`=59, `RequiredMaxRepValue`=42000 WHERE `ID`=13662;

DELETE FROM `creature_queststarter` WHERE `id`=14625 AND `quest`=28064;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (14625,28064);
