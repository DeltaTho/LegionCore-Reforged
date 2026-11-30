-- Mulgore: the Winterhoof and Thunderhorn cleansing spells (4975 / 4977, SEND_EVENT 466 / 467) no longer try to respawn two
-- Outland objects. Legion's event_scripts 466 and 467 respawned gameobject guids 46424 / 46425, which are entry 185549 spawns on
-- map 530 (stale guids): on map 1 the command finds nothing and only logs an error. The cleansing glow 2904 already stands at both
-- wells all the time (spawns 32672 / 32923, respawn 120, as TDB 12.1.0 and 4.4.2 spawns 214698 / 214397), and neither TDB has
-- event_scripts 466 or 467. The quest credit comes from the spells' QUEST_COMPLETE effect and is untouched. Idempotent.
DELETE FROM `event_scripts` WHERE `id` IN (466, 467) AND `command` = 9 AND `datalong` IN (46424, 46425);
