-- Burning Steppes: no Wild Turkeys on the spirit healers and the Midsummer celebrants' spots during Pilgrim's Bounty, no Midsummer
-- celebrants or bonfire bunny during Hallow's End and Pilgrim's Bounty, and one Midsummer Bonfire bunny on the Horde bonfire, not a
-- second one floating 18 yd above it.
-- Legion (read 2026-11-20):
-- - 15 Wild Turkeys 32820 in game event 26 (Pilgrim's Bounty), standing on the three spirit-healer spots (186186 Flame Crest, 188286
--   Fields of Honor, 188287 Valley of Ashes), on the eight Midsummer celebrant spots of both bonfires (188367-188370, 188488-188492),
--   by the Redridge border (186184, 186185) and on Dreadmaul Rock (188429). The classic turkey layer MoP's 9e9be24b found (ledger
--   row 52): TDB 12.1.0, whose Burning Steppes box does carry the Pilgrim's Bounty layout (Bountiful Tables 32823, hostesses
--   34653/34654), has no turkey in the zone; Pilgrim's Bounty turkeys belong to the capital zones.
-- - Midsummer Celebrants 195787 / 195788, the Horde bonfire faction bunny 195799 and bonfire bunny 195798 are in game events 1, 12
--   (Hallow's End) and 26 (Pilgrim's Bounty): they stand at the Alliance / Horde bonfire spots in October and November too. A
--   UWOW pattern of about 88 guids world-wide (lead in the dossier); here only the zone's four.
-- - Midsummer Bonfire 16592: 195798 at z 143.9 and 196508 at z 125.7 on the same x/y (-7597.3,-2086.2); the Horde Bonfire object
--   187956 (guid 67360) stands at z 125: 195798 floats (MoP removed its floating twin 352728 the same way, ledger row 52).
-- Legion rows removed: creature 186184-186186, 188286, 188287, 188367-188370, 188429, 188488-188492 (Wild Turkey) and 195798 (the
-- floating bunny) with their game_event_creature rows; game_event_creature (12 / 26, 195787 / 195788 / 195799). None of these guids has
-- a creature_addon, pool, formation, linked respawn or guid smart_scripts row.
DELETE FROM `game_event_creature` WHERE `guid` IN (186184,186185,186186,188286,188287,188367,188368,188369,188370,188429,188488,188489,188490,188491,188492,195798);
DELETE FROM `creature` WHERE `guid` IN (186184,186185,186186,188286,188287,188367,188368,188369,188370,188429,188488,188489,188490,188491,188492) AND `id`=32820;
DELETE FROM `creature` WHERE `guid`=195798 AND `id`=16592;
DELETE FROM `game_event_creature` WHERE `guid` IN (195787,195788,195799) AND `eventEntry` IN (12,26);
