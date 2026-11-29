-- Durotar, Brewfest (game_event 24): the Drunken Brewfest Reveler 23698 lies Completely Hammered, and the Reveler and the Gordok
-- Festive Keg 23706 no longer carry an empty SmartAI.
-- Sourced: both TDBs (4.4.2, 12.1.0): creature_template_addon 23698 auras '43905' (Completely Hammered, a dummy visual, unchanged
-- in 7.3.5) and emote 93 (STATE_STUN_NOSHEATHE, in 7.3.5 Emotes); creature_template AIName '' for both (Legion: 'SmartAI' with no
-- smart_scripts rows at all, entry or guid). Legion's bytes2 4097 on 23698 is kept.
UPDATE `creature_template_addon` SET `auras` = '43905', `emote` = 93 WHERE `entry` = 23698;
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` IN (23698, 23706) AND `AIName` = 'SmartAI' AND `ScriptName` = '';
