-- Silverpine Forest: the five Cozy Fires in the Ivar Patch farmhouse burn once, not twice. Legion spawned each of them twice at
-- the same spot (position, rotation and phase identical; only spawntimesecs 120 / 180 differ): 6253-6257 and 115752-115756.
-- The second set goes; nothing (pools, events, SmartAI) refers to either set.
DELETE FROM `gameobject` WHERE `guid` IN (115752, 115753, 115754, 115755, 115756) AND `id` IN (22563, 22564, 22565, 22566, 22567);
