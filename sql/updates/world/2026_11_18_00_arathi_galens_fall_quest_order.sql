-- Arathi Highlands: at Galen's Fall, Dark Ranger Alina offers The Forsaken Trollbane (26023) and The Traitor Orc (26025) only
-- after First Blood (26022) is handed in, and Deathstalker Maudria offers The Real Threat (26029) only after Call to Arms (26027).
-- Legion: PrevQuestID 0 on 26023, 26025 and 26029, so Alina offered all three of her quests at once and Maudria offered The Real
-- Threat before the ogres were dealt with. Nothing points NextQuestID at these three, so PrevQuestID alone gates them
-- (Player::SatisfyQuestPreviousQuest). A player who already holds one of them keeps it.
-- Sourced: warcraft.wiki.gg infoboxes (First Blood "Next: The Forsaken Trollbane, The Traitor Orc"; The Forsaken Trollbane
-- "Previous: First Blood"; The Real Threat "Previous: Call to Arms"), Wowhead comment on 26029 (2010-12-05) "This quest becomes
-- available after you complete Call to Arms". Ours: a hard gate (as MoP, tested there).
-- Overwrites Legion rows: quest_template_addon PrevQuestID 0 -> 26022 (26023, 26025) and 0 -> 26027 (26029).
UPDATE `quest_template_addon` SET `PrevQuestID`=26022 WHERE `ID` IN (26023,26025);
UPDATE `quest_template_addon` SET `PrevQuestID`=26027 WHERE `ID`=26029;
