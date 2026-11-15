-- Hillsbrad Foothills: Aid of the Frostwolf is offered after Heroes of the Horde!, and Cry of the Banshee after March of the Stormpike.
-- Aid of the Frostwolf 28587 after Heroes of the Horde! 28400; Cry of the Banshee 28538 after March of the Stormpike 28506.
-- Sourced: warcraft.wiki.gg "Previous" and Wowhead comments on 28587/28616 (the TDBs have no addon rows). Legion offers both at once.
UPDATE `quest_template_addon` SET `PrevQuestID`=28400 WHERE `ID`=28587;
UPDATE `quest_template_addon` SET `PrevQuestID`=28506 WHERE `ID`=28538;
