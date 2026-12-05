-- Northern Barrens: Witchwing Roguefeather's line at 15% health, "My talons will shred your puny body, <race>.", names the
-- race of the nearest player (within 30 yd) instead of printing "$R" when no player started the event.
-- Legion: the HEALTH_PCT event passes no unit and the row targeted the harpy herself, so the text had a player only when an
-- earlier event had left one as the last invoker (legion_lint L1). Sourced: BroadcastText 2230; ours: the 30 yd nearest
-- player (a victim target would let a hunter's pet speak the line: TALK makes a creature target the speaker).
UPDATE `smart_scripts` SET `target_type` = 21, `target_param1` = 30, `comment` = 'Witchwing Roguefeather - At 15% HP - Say Line 0 (nearest player for $r)'
WHERE `entryorguid` = 3277 AND `source_type` = 0 AND `id` = 3 AND `event_type` = 2 AND `action_type` = 1;
