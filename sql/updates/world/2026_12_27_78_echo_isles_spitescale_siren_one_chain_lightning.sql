-- Echo Isles: the Spitescale Siren (38301) casts Chain Lightning once per cycle, not twice (user decision, 2026-12-06).
-- Her SmartAI held two identical Chain Lightning rows, ids 9 and 10: same event (in combat, first after 5-8 s, repeat
-- 22-24 s, phase mask 1), same spell 15117, same cast flag 1 (interrupt previous), same target. Each row runs its own
-- timer, so she cast it twice per 22-24 s and one cast could cut the other (or her Water Bolt) off.
-- Row 10 goes; row 9 stays as it is (with the reduced damage of 2026_12_27_77). Row 10 is the last row of the script and
-- no row links to it. The sniffed TDB gives 38301 no Chain Lightning at all; keeping one cast is our own choice.
DELETE FROM `smart_scripts`
WHERE `entryorguid` = 38301 AND `source_type` = 0 AND `id` = 10
  AND `action_type` IN (11, 210) AND `action_param1` = 15117;
