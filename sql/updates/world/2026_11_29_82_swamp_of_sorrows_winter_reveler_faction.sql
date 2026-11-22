-- Winter Veil: the Winter Revelers in the inns (two in Stonard, two in every other inn of both factions) are friendly to everyone,
-- not Horde-coloured.
-- Legion (read 2026-11-22): creature_template 15760 faction 775 (FactionTemplate 775: faction 40, FactionGroup 5, FriendGroup 4,
-- a Horde template; Alliance players see the revelers in their own inns as neutral). Both TDBs (4.4.2 build 57294, 12.1.0 build
-- 69497) give 35 (friendly to all). MoP ba56cc68 made the same change from its 774 (an Alliance template).
-- Entry-wide on purpose: it changes every Winter Reveler (every spawn is in an inn).
-- Legion rows overwritten: creature_template 15760 faction 775 -> 35.
UPDATE `creature_template` SET `faction`=35 WHERE `entry`=15760;
