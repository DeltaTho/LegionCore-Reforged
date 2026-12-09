-- Azshara: thirteen NPCs and creatures scale with the zone (10-60) like the rest of it.
--
-- What the player sees: Haggrum Bloodfist, Torg Twocrush, Captain Tork, Tora Halotrix, Sergeant Zelks, Gurlorn and
-- Bruno Flameretardant show the player's level like the quest givers beside them; The Evalcharr, the Eyes of Frost,
-- the Weeping Souls of the Trial of Shadow, Nine's Baby Raptors, Andorel's Image and the Valormok Wind Rider are no
-- longer a fixed level in a scaled zone.
-- 173 of the zone's spawned entries already have this row (10, 60, 0, 0, 0); these had none (legion_lint L9).
-- Left as they are: the level 79-88 story figures (Kalec, Xylem's images, Joanna, Azuregos), the level 83-85 Twilight
-- Highlands recruiters (their quests are level 84), invisible credit bunnies, holiday and Legion-era NPCs; the
-- Polymorphed Cockroach 35628 (an unscaled level-1 one-hit summon, A4's ruling) and Will Robotronic 35648 (A4's file).
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (8586, 8660, 35064, 35657, 35913, 36745, 36793, 36894, 36895, 36924, 36984, 37142, 49889);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(8586,10,60,0,0,0,NULL),(8660,10,60,0,0,0,NULL),(35064,10,60,0,0,0,NULL),(35657,10,60,0,0,0,NULL),(35913,10,60,0,0,0,NULL),
(36745,10,60,0,0,0,NULL),(36793,10,60,0,0,0,NULL),(36894,10,60,0,0,0,NULL),(36895,10,60,0,0,0,NULL),(36924,10,60,0,0,0,NULL),
(36984,10,60,0,0,0,NULL),(37142,10,60,0,0,0,NULL),(49889,10,60,0,0,0,NULL);
