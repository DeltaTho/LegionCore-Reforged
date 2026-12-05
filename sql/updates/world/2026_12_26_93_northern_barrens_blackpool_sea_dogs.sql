-- Northern Barrens, the Blackpool (Repel Boarders! 24934): two extra Rageroar Sea Dogs on the deck.
-- Both TDBs (4.4.2, 12.1) have six Sea Dogs on the Blackpool, at exactly Legion's 92543-92548 (120 s); Legion adds 152283
-- (-2142.2,-4055.7,11.1) and 152292 (-2139.6,-4056.5,11.1), 5 yd from 92544, on 600 s respawns: a UWOW extra layer. No addon,
-- pool, event, formation or guid script refers to them.
DELETE FROM `creature` WHERE `guid` IN (152283,152292) AND `id`=38661;
