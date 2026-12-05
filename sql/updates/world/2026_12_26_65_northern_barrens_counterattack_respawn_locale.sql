-- Northern Barrens, Counterattack! (4021): a Regthar Deathgate killed during a battle no longer takes a new start the
-- moment he respawns (his respawn row set the idle phase unguarded; the reset row, guarded by "no battle Stormseer alive
-- within 250 yd", also runs at spawn and respawn and now does it alone). The retreat yell comes after the first wave too
-- (its Kolkar live 450 s from the start, Krom'zar comes at 160-240 s): 270 s after the phase-4 row instead of 230 s, the
-- new start 30 s later (unchanged total: 320 s after Krom'zar). "Where is Warlord Krom'zar?" gets its French text (as menu
-- 1882). Ours: the timing.
-- Removes Legion's smart_scripts 3389 id 0 (On Respawn - Set Phase 1).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3389 AND `source_type` = 0 AND `id` = 0 AND `event_type` = 11 AND `action_type` = 22;
UPDATE `smart_scripts` SET `event_param1` = 270000, `event_param2` = 270000 WHERE `entryorguid` = 338900 AND `source_type` = 9 AND `id` = 27 AND `action_type` = 1;
UPDATE `smart_scripts` SET `event_param1` = 30000, `event_param2` = 30000 WHERE `entryorguid` = 338900 AND `source_type` = 9 AND `id` = 28 AND `action_type` = 22;

DELETE FROM `gossip_menu_option_locale` WHERE `MenuID` = 21253 AND `OptionID` = 1 AND `Locale` = 'frFR';
INSERT INTO `gossip_menu_option_locale` (`MenuID`, `OptionID`, `Locale`, `OptionText`, `BoxText`)
SELECT 21253, 1, `Locale`, `OptionText`, `BoxText` FROM `gossip_menu_option_locale` WHERE `MenuID` = 1882 AND `OptionID` = 0 AND `Locale` = 'frFR';
