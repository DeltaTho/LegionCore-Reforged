-- Realm-wide: the yearly holidays Winter Veil (2), Winter Veil: Gifts (52), Love is in the Air (8) and Pilgrim's Bounty (26)
-- ended for good in 2020-2021: their end_time is 2021-01-03 / 2021-01-03 / 2021-02-20 / 2020-12-01, and GameEventMgr checks
-- now < end_time before an occurrence can start (GameEventMgr.cpp:81-83), so none of them has run since. Every other yearly
-- holiday of world_legion (Lunar Festival, Noblegarden, Children's Week, Midsummer, Brewfest, Hallow's End, Day of the Dead,
-- ...) ends in 2030. Their end_time moves to the same year's matching date (2030 for the events inside one calendar year,
-- the 2030-31 season for Winter Veil and its gifts); start_time, occurence and length are untouched. Ours: the dates.
-- Legion rows overwritten: game_event 2, 8, 26, 52 end_time. Event 100 (First April, 2013) left alone.
UPDATE `game_event` SET `end_time`='2031-01-03 08:00:00' WHERE `eventEntry`=2 AND `end_time`='2021-01-03 08:00:00';
UPDATE `game_event` SET `end_time`='2031-01-03 12:00:00' WHERE `eventEntry`=52 AND `end_time`='2021-01-03 12:00:00';
UPDATE `game_event` SET `end_time`='2030-02-20 12:00:00' WHERE `eventEntry`=8 AND `end_time`='2021-02-20 12:00:00';
UPDATE `game_event` SET `end_time`='2030-12-01 12:00:00' WHERE `eventEntry`=26 AND `end_time`='2020-12-01 12:00:00';
