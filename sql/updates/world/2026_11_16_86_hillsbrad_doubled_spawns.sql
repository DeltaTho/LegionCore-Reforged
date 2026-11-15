-- Hillsbrad Foothills: creatures and objects that stood twice on the same spot now stand once.
-- Legion has two spawn layers here: an older one (respawn 120 s) and a later one (respawn 180 s, creature guids from 343967,
-- gameobject guids 115700-115830) that adds the 7.x spawns (Aethas Sunreaver, Archmage Modera, Ok'rok Icetouch, extra Arcane
-- Remnants and Crushridge ogres) but also repeats spawns of the older layer: same entry, same phase, less than 1 yd apart.
-- Players met two Crushridge ogres, Argus Shadow Mages, Dalaran Summoners and Workers, an Arcane Remnant, a Ram or a Lake Frenzy
-- pulling as one, and doubled braziers, fires, Strahnbrad furniture and herb and ore nodes. The later copy goes; the older one
-- stays. Checked on world_legion 2026-11-16: none of the 89 removed guids has a creature_addon, pool, game_event, formation,
-- linked_respawn, movement override, waypoint, guid-keyed smart_scripts (own or as a target) or script-command row, and neither
-- has any of its kept twin, which has the same phase. Two more 180 s pairs (Crushridge Enforcer 344225 / 131689, Argus Shadow
-- Mage 344280 / 130817) stand 1.03 and 1.05 yd apart and are left as they are. Precedent: 2026_11_14_72 (Silverpine, the
-- same two layers). Zone 267 only.
DELETE FROM `creature` WHERE `guid` IN (344297,344272,344264,344241,344231,344201,344202,344205,344211,344213,344214,344215,344216,344220,344223,344226,344227,344236,344275,344286,344290,343997,344152,344155,344159,344166,344222,344156,344157,344158,344161,344164,344167,344169,344174,344176,344178,344179,344180,344001,343985) AND `id` IN (2098,2252,2253,2254,2256,2287,2318,2358,2416,2628,6033,45728) AND `spawntimesecs`=180;
DELETE FROM `gameobject` WHERE `guid` IN (115763,115810,115816,115792,115801,115805,115807,115768,115780,115737,115738,115781,115782,115770,115783,115784,115785,115771,115772,115773,115774,115775,115777,115769,115789,115776,115786,115778,115790,115779,115787,115791,115736,115731,115732,115721,115722,115723,115724,115725,115726,115727,115728,115729,115730,115767,115794,115800) AND `id` IN (1621,1622,1628,1732,1733,3770,3799,3800,22248,22250,22251,22253,22254,22255,22257,22258,22259,22260,22261,22262,37051,37089,37090,37091,37092,37093,37094,37095,37096,170073,191486,191487,191488,191489,191490,191491,191492,191493,191494,191495,191496,191497,206085) AND `spawntimesecs`=180;
