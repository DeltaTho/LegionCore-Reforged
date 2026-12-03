-- The Lost Isles: Jungle Cats claw and the Alliance Captains shout. Both run the generic AI (no AIName / ScriptName) with an
-- empty creature_template_spell list, so they only meleed. The template list is Legion's form for a plain timed cast
-- (AggressorAI). Wowhead abilities as MoP's PR 15 wave 1; spells checked in 7.3.5:
--   35904 Jungle Cat        31289 Claw (weapon 150 %, melee range; same as 5.4.8)        67 spawns, 170-172
--   36153 Alliance Captain  13730 Demoralizing Shout (-5 % attack power around him)    3 spawns, the ships
DELETE FROM `creature_template_spell` WHERE (`entry`,`spell`) IN ((35904,31289),(36153,13730));
INSERT INTO `creature_template_spell` (`entry`,`spell`,`difficultyMask`,`Difficulties`,`comment`) VALUES
(35904,31289,0,'','@Claw'),
(36153,13730,0,'','@Demoralizing Shout');
