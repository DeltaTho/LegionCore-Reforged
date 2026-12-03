-- The Lost Isles: a Brute Overseer 39193 says one line on aggro, then sweats acid. Legion had two smart_scripts rows with
-- id 0 (both On Aggro - Say group 0); the one with link 0 is a copy of the one that links to id 1 (Acidic Sweat 76136).
-- Removes Legion's smart_scripts 39193/0/0 link 0; the linked row keeps the line.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39193 AND `source_type` = 0 AND `id` = 0 AND `link` = 0;
