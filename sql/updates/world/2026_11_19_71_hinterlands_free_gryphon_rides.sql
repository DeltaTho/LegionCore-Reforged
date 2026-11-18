-- The Hinterlands, Aerie Peak: Guthrum Thunderfist's gryphon to Andorhal for The Battle for Andorhal (28505) is a free ride, as quest
-- flights are on retail (the core no longer takes a fare when SmartAI ACTIVATE_TAXI has action_param2 = 1). Before, the flight took the
-- path's 58 copper and was refused to a player without it. His Out to the Front (26548) gryphon is a spell (83496, SEND_TAXI): spell flights
-- are free in the core itself, so its row (8018 id 5) needs no change.
UPDATE `smart_scripts` SET `action_param2` = 1, `comment` = 'Guthrum Thunderfist - Linked - Activate Taxi Path 2459 (Aerie Peak - Andorhal), free'
WHERE `entryorguid` = 8018 AND `source_type` = 0 AND `id` = 6 AND `action_type` = 52;
