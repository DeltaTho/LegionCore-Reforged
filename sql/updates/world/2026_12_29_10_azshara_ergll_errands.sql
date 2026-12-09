-- Azshara, Ergll's errands (14131 A Little Pick-me-up, 14132 That's Just Rude!) and the Makrinni Scrabbler's flee.
-- Dossier A2-mountainfoot-and-kalec-crossing, section 4 (quest-checks C1, C2) and hand-off from B1 (its H-2).
--
-- What the player sees: Ergll offers the beans and the Makrinni only after Friends Come In All Colors (14130) has
-- brought the player to him (both texts open on that meeting: "Azuregos... Azy? The dragon? We're friends ... maybe
-- something to help my memory?"); before, he offered both to any passer-by. Wash Out (14345) opens when the errands
-- are handed in (with B1's 2026_12_29_43, which adds Full of Hot Water 14324 to the same group and clears Wash Out's
-- dead PrevQuestID 14133).
-- Sourced: 7.3.5 QuestLineXQuest line 500 (14407, 14130, 14131, 14132, 14323, 14324, 14345 in this order), the
-- quests' own texts, Wowhead 2010-11-24 [+15] (the chain list: "Helping out Ergll" after Friends Come In All Colors),
-- 14133's text ("Now that you've finished his errands"). Neither TDB has an addon row for 14131 / 14132.
-- Legion's prerequisite code is TrinityCore's (Player::SatisfyQuestPreviousQuest): a quest whose NextQuestID names
-- Wash Out and whose ExclusiveGroup is negative opens it only when every member of the group is rewarded.
-- Idempotent: absolute UPDATEs.
UPDATE `quest_template_addon` SET `PrevQuestID` = 14130, `NextQuestID` = 14345, `ExclusiveGroup` = -14131 WHERE `ID` IN (14131, 14132);

-- Makrinni Scrabbler 6370: UWOW kept only the "say text at 15 %" half of the flee pair, and 6370 has no creature_text,
-- so the row did nothing. Both TDBs (4.4.2, 12.1): 6370/0/0 "Between 0-15% Health - Flee For Assist (No Repeat)".
-- SMART_ACTION_FLEE_FOR_ASSIST with param1 = 1 sends the "%s attempts to run away in fear!" emote itself
-- (SmartScript.cpp, BROADCAST_TEXT_FLEE_FOR_ASSIST), so no text row is needed.
UPDATE `smart_scripts` SET `action_type` = 25, `action_param1` = 1,
  `comment` = 'Makrinni Scrabbler - Between 0-15% Health - Flee For Assist (No Repeat)'
WHERE `entryorguid` = 6370 AND `source_type` = 0 AND `id` = 1 AND `event_type` = 2;
