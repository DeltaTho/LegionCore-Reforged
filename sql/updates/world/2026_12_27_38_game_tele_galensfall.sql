-- .tele GalensFall: Galen's Fall, Hillsbrad Foothills, at Deathstalker Maudria (41966). Position from the user's .gps.
DELETE FROM `game_tele` WHERE `id` = 2007 OR `name` = 'GalensFall';
INSERT INTO `game_tele` (`id`, `position_x`, `position_y`, `position_z`, `orientation`, `map`, `name`) VALUES
(2007, -959.082, -1592.586, 51.303, 0, 0, 'GalensFall');
