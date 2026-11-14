-- Silverpine Forest: the quest-invisibility detections both TDBs (4.4.2 and retail, identical rows) give at Forsaken High
-- Command and the Forsaken Rear Guard (the user's b179e298 986_65). LANDS TOGETHER WITH A1's carriers (see dossier B).
--   83232 Detect: Quest Invis Zone 1, Forsaken High Command: The Warchief Cometh rewarded until Lordaeron is complete (TDB's
--         Deathstalkers 44790 and High Warlord Cromush carry Apply Quest Invis Zone 1: A1 gives them their spawns and auras).
--         TDB ends it when Lordaeron is taken; here it ends when it is complete, when Cromush appears at the Sepulcher (file
--         26), so his Warchief's Command: Hillsbrad Foothills! always has a starter in view (ours).
--   83989 Detect: Quest Invis Zone 3, Forsaken High Command: from either Warchief's Command or The Warchief Cometh until Rise,
--         Forsaken is taken, and from No Escape rewarded until Lordaeron is taken (Agatha). Replaces Legion's single row
--         (The Warchief Cometh complete or rewarded, no end).
--   84241 Detect: Quest Invis Zone 5, Forsaken Rear Guard: The Warchief's Fleet taken until Lordaeron is rewarded (Torok and
--         Hatchet carry Apply Quest Invis Zone 5 there, and stand at the Sepulcher from then on: file 22). TDB ends it when
--         Lordaeron is taken; ending it at the reward leaves no state without the pair, so every Rear Guard quest keeps its
--         giver and ender at the Rear Guard until the Sepulcher pair takes over (ours). Replaces Legion's
--         81004 (another Detect: Quest Invis Zone 5, same invisibility type 13) from The Warchief's Fleet taken with no end.
DELETE FROM `spell_area` WHERE `spell` = 83232 AND `area` = 5369;
DELETE FROM `spell_area` WHERE `spell` = 83989 AND `area` = 5369;
DELETE FROM `spell_area` WHERE `spell` IN (84241, 81004) AND `area` = 5386;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(83232, 5369, 26965, 27098, 0, 0, 0, 0, 2, 1, 64, 9),  -- 27098 none or in progress
(83989, 5369, 26964, 27097, 0, 0, 0, 0, 2, 1, 66, 1),
(83989, 5369, 26965, 27097, 0, 0, 0, 0, 2, 1, 64, 1),
(83989, 5369, 27099, 27098, 0, 0, 0, 0, 2, 1, 64, 1),
(83989, 5369, 28568, 27097, 0, 0, 0, 0, 2, 1, 66, 1),
(84241, 5386, 27065, 27098, 0, 0, 0, 0, 2, 1, 74, 11); -- 27098 none, in progress or complete
