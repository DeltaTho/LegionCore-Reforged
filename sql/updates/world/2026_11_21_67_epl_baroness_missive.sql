-- Eastern Plaguelands, The Baroness' Missive (27551): the missive 61378 from Omasum Blighthoof 45867 or Karthis Darkrune 45868 starts
-- the quest only after Blind Fury (27524), and it always drops.
--
-- Sourced (MoP 2026_11_14_71): two comments of 2010-11-24 ([+18], [+11]) had the item refuse "You don't meet the requirements" until
-- Blind Fury was done. Without it anyone who kills a lieutenant can start 27551 and be offered Gidwin's Fate Revealed past the whole
-- caravan chain (Legion: PrevQuestID 0; 61378 starts 27551 by its 7.3.5 ItemSparse StartQuestID).
-- Drop: both TDBs 100 %; Legion 45.4 % / 56.2 % (Wowhead-style rates); a 2011 comment had it "not dropping after 10 kills": not
-- certain, so the less grindy value (the user's rule).
UPDATE `quest_template_addon` SET `PrevQuestID`=27524 WHERE `ID`=27551;
UPDATE `creature_loot_template` SET `Chance`=100 WHERE `Entry` IN (45867,45868) AND `Item`=61378;
