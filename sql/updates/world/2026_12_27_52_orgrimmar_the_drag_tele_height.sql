-- .tele TheDrag (game_tele 1049) put the player at z 23.16, under the Cataclysm-era street of the Drag (Orgrimmar), and they fell
-- through the ground. Spawns within 25 yd stand at z 23.6-25.2 (Darkspear Headhunter 264724 at 25.22, 17 yd off); our choice:
-- the same x/y at z 26.5, so the player drops a metre or two onto the street. Was z 23.16.
UPDATE `game_tele` SET `position_z` = 26.5 WHERE `id` = 1049 AND `name` = 'TheDrag';
