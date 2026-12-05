-- The Lost Isles (25265 Victory!): taking the quest from Sassy rockets the player to Thrall on the docks once, not twice.
-- Legion's own quest_start_scripts 25265 (cast 74028 Rockin' Powder Infused Rocket Boots, target = the player) already
-- does the jump; the port's Sassy 38387 SmartAI id 11 (ACCEPTED_QUEST 25265 -> INVOKER_CAST 74028) added a second cast a
-- tick earlier. Only id 11 goes; id 10 (the dismount at the 25251 hand-in) stays.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 38387 AND `source_type` = 0 AND `id` = 11;
