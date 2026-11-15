-- Hillsbrad Foothills, Ruins of Southshore: Helcular's Rod Giveth... 28331 credits a Dark Ranger once per channel, not
-- every tick. LEGION-ONLY (no MoP fix): Legion's Dark Ranger 48269 row 0 (SPELLHIT Helcular's Ire 89824 -> say, linked kill
-- credit) has no cooldown, and Helcular's Rod 89821 triggers Helcular's Ire every 5 s of its channel (7.3.5 DB2), so one
-- ranger held in the channel gave all 8 "Dark Ranger empowered" credits. The objective (and the quest text, "empower eight
-- Dark Rangers") counts rangers. A 60 s cooldown per ranger, as LoA's row had (mop_world 48269 id 1). The text is
-- Legion's (48513-48517, one line per credit).
UPDATE `smart_scripts` SET `event_param3` = 60000, `event_param4` = 60000
WHERE `entryorguid` = 48269 AND `source_type` = 0 AND `id` = 0 AND `event_type` = 8 AND `event_param1` = 89824;
