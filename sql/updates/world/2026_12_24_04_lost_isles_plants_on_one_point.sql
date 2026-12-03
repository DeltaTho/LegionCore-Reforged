-- The Lost Isles: one plant per point at the crash site. A Poison Spitter 35896 and a Freezya 35897 stood on the same point
-- (0.0 yd, phase 170) three times. TDB 12.1 has only a Spitter at the first and third point and both at the second (the
-- point's entry varies between sniffs); the Freezya goes each time. 14236 Weed Whacker keeps 113 Freezyas, 244 Spitters.
DELETE FROM `creature` WHERE `id` = 35897 AND `guid` IN (12924615, 12924617, 12924635);
