-- Mulgore (Camp Narache) and Dun Morogh (Gnomeregan): one Spirit Healer at each graveyard instead of three and two.
--
-- Legion had three unphased Spirit Healers (6491) at the Red Cloud Mesa graveyard (34): 167377 (-2949,-142,67.09),
-- 169351 (-2947.75,-142.424,70.7789) and 170203 (-2944.82,-153.509,69.97); and two at Gnomeregan (Micro) GY (1881):
-- 145978 (-5119.52,896.673,283.769) and 367079 (-5120.4,899.307,283.768). A ghost saw stacked healers.
-- Sourced: TDB 12.1 has exactly one healer at each spot, at the coordinates of 169351 (294774) and 145978 (259376); those two
-- stay. Removed: 167377, 170203, 367079. No other table refers to these guids (addon, SmartAI, formations, events, pools,
-- linked respawn, conversation, idle chat, movement override, event model/npcflag/vendor, waypoints checked).
DELETE FROM `creature` WHERE `id` = 6491 AND `guid` IN (167377, 170203, 367079);
