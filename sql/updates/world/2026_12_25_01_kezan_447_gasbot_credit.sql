-- Kezan: 447 (14125) - the Gasbot objective is credited when the Gasbot sets KTC Headquarters ablaze, not on accept.
--
-- Legion: quest_start_scripts 14125 (delay 0, command 8 KILL_CREDIT 37598) gave "KTC Headquarters Set Ablaze with Gasbot!"
-- (objective 266734) the moment the quest was accepted (smoke run1: progress 1/1 in the accept's second), so 447 was finished
-- by the three sabotages alone and the Gasbot Control Panel was optional (walk WC W1). UWOW's stand-in from before Legion's
-- npc_kezan_gasbot existed (f3ad59bd).
-- Now: the only credit is npc_kezan_gasbot's KilledMonsterCredit(37598) when its explosion goes off (the panel 201736 casts
-- 70253 -> spell_kezan_gasbot_master summons the Gasbot while 14125 is incomplete). Source: quest text, wiki, MoP's test sheet
-- (credit on the Gasbot's arrival). Removes Legion's quest_start_scripts row 14125 (its only row) and sets StartScript 0.
DELETE FROM `quest_start_scripts` WHERE `id` = 14125 AND `command` = 8 AND `datalong` = 37598;
UPDATE `quest_template` SET `StartScript` = 0 WHERE `ID` = 14125;
