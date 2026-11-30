-- Mulgore: the old Darkmoon Faire building site south-west of Thunder Bluff no longer comes up for a day before each faire;
-- the faire's greeter stands at the portal while the faire runs; no "Coming Soon!" signs during the faire; no faire wagons,
-- outhouses, haybales, troughs or banners at the old site during Brewfest, Pilgrim's Bounty or Midsummer.
-- Legion's events: 75 Darkmoon Faire (holiday 479 = TDB 12.1 event 3), 3 "Darkmoon Faire (Building)" (1 day every 30 days,
-- holiday 0), 1 Midsummer, 24 Brewfest, 26 Pilgrim's Bounty.
-- Sourced: TDB 12.1 (its portal faire, event 3, puts the greeter 55396 at (-1457.24,194.587,-7.70401) and the Stormwind Gypsy
-- Wagon 180045 and a Fence 209634 on the spots of Legion's 548838 / 72270; its "Darkmoon Faire Building" event 23 has no spawn
-- anywhere, and it has no Darkmoon Carnie 14849 or faire prop in Mulgore outside event 3); warcraft.wiki.gg Darkmoon Faire (the
-- faire left Mulgore for Darkmoon Island in 4.3). MoP did the same for its own leftovers.
-- Ours: which props go (every Mulgore object of Legion's event 3 except the wagon TDB has; the old-site props of events 1/24/26
-- with no TDB spawn); the Darkmoon banner 72729 stays in the faire only; the Brewfest Banner 186717 72900 stays (a Brewfest object); the other faire banners (179965, 34 in event 75, 9 in TDB) stay: about 17 line the road from the old site to the portal,
-- harmless and shown only while the faire runs (left as a lead).
-- Replaces Legion rows: event-3 spawns below (UWOW's pre-4.3 building day), creature_addon 504319-504322 (the carnies' emote 234),
-- game_event_creature 504323 (3 -> 75), game_event_gameobject 548838 (3 -> 75), 72270 and 72729 (their Midsummer link 1 dropped, faire 75 kept), and the greeter's position.
-- Rechecked 2026-11-30: no pool, formation or guid SmartAI row ties to any of them.

-- 1) Darkmoon Faire (Building), event 3: four carnies and 34 props of the pre-4.3 faire site
DELETE FROM `game_event_creature` WHERE `guid` IN (504319,504320,504321,504322);
DELETE FROM `creature_addon` WHERE `guid` IN (504319,504320,504321,504322);
DELETE FROM `creature` WHERE `id`=14849 AND `guid` IN (504319,504320,504321,504322);
DELETE FROM `game_event_gameobject` WHERE `guid` IN (548815,548816,548817,548818,548819,548820,548821,548822,548824,548825,548826,548827,548828,548829,548830,548831,548832,548833,548834,548835,548836,548837,548839,548840,548841,548842,548843,548844,548845,548846,548847,548848,548849,548854);
DELETE FROM `gameobject` WHERE `guid` IN (548815,548816,548817,548818,548819,548820,548821,548822,548824,548825,548826,548827,548828,548829,548830,548831,548832,548833,548834,548835,548836,548837,548839,548840,548841,548842,548843,548844,548845,548846,548847,548848,548849,548854);

-- 2) The greeter and the wagon belong to the faire itself (event 75), the greeter on TDB 12.1's spot
DELETE FROM `game_event_creature` WHERE `guid`=504323;
INSERT INTO `game_event_creature` (`eventEntry`,`guid`) VALUES (75,504323);
UPDATE `creature` SET `position_x`=-1457.24, `position_y`=194.587, `position_z`=-7.70401, `orientation`=1.93731 WHERE `guid`=504323 AND `id`=55396;
DELETE FROM `game_event_gameobject` WHERE `guid` IN (548838,72270);
INSERT INTO `game_event_gameobject` (`eventEntry`,`guid`) VALUES (75,548838),(75,72270);

-- 3) "DARKMOON FAIRE - Coming Soon!" 179964 shown while the faire runs (TDB 12.1: none)
DELETE FROM `game_event_gameobject` WHERE `guid` IN (72901,72921,73881);
DELETE FROM `gameobject` WHERE `id`=179964 AND `guid` IN (72901,72921,73881);

-- 4) Old faire-site props in other holidays (TDB 12.1: none): troughs in Pilgrim's Bounty, outhouses, haybales and a crate in
--    Brewfest. The Darkmoon banner 72729 and the fence 72270 were linked to Midsummer as well as to the faire: Midsummer link off
--    (the fence's faire link is rewritten in 2)).
DELETE FROM `game_event_gameobject` WHERE `guid` IN (72731,72732,72733,72734,72735,72736,73879);
DELETE FROM `gameobject` WHERE `guid` IN (72731,72732,72733,72734,72735,72736,73879);
DELETE FROM `game_event_gameobject` WHERE `eventEntry`=1 AND `guid`=72729;
