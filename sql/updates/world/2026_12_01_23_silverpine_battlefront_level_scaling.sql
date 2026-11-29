-- Silverpine Forest: the Battlefront's fighters, Commander Lorna Crowley and the zone's remaining quest givers and service NPCs
-- scale with the player from 10 to 60 like the rest of the zone. In game (2026-11-29) the 7th Legion Scouts (45883, Lessons in
-- Fear 27548, QuestMaxScalingLevel 60) stayed level 18-19. 2026_11_14_73 kept the Battlefront fighters fixed to keep their
-- fight even, but scaling never changes a creature-vs-creature fight: Creature::GetLevelForTarget clamps a creature target's
-- own level (17-20) into 10-60, so only players see scaled stats. Retail TDB 12.1 gives every entry here ContentTuningID 7
-- (Silverpine's tuning, the same as the scaled Submariners 45403 and Rushers 45375); Legion's own Silverpine quest givers and
-- vendors already scale 10-60. Ours, not sniffed (no 7.3.5 sniff for these entries). None spawns outside zones 130/4706.
-- Left fixed: guards, the story leaders Legion keeps high, flight masters, scene copies, triggers and critters (see 2026_11_14_73).
-- Legion before this file: none of these entries has a creature_template_scaling row.
DELETE FROM `creature_template_scaling` WHERE `Entry` IN
(45883, 45995, 45855, 45996, 45997, 45882, 46057, 44899,
 44778, 44784, 44789, 44790, 45489, 45490, 45491, 1952, 6389, 45496, 45910,
 3557, 6739, 9979, 49715, 49716, 49718, 49720, 49870, 49958, 49960);
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`) VALUES
(45883, 10, 60, 0, 0, 0), -- 7th Legion Scout (Lessons in Fear 27548)
(45995, 10, 60, 0, 0, 0), -- General Marstone (Sowing Discord 27580)
(45855, 10, 60, 0, 0, 0), -- Dwarven Infantry (Battlefront)
(45996, 10, 60, 0, 0, 0), -- Worgen Warbringer (Battlefront)
(45997, 10, 60, 0, 0, 0), -- Commander Lorna Crowley (fights the player, 27594)
(45882, 10, 60, 0, 0, 0), -- Forsaken Vanguard (Battlefront)
(46057, 10, 60, 0, 0, 0), -- Orc Sea Dog (Battlefront)
(44899, 10, 60, 0, 0, 0), -- Deathstalker Rane Yorick
(44778, 10, 60, 0, 0, 0), -- Apothecary Witherbloom
(44784, 10, 60, 0, 0, 0), -- High Apothecary Shana T'veen
(44789, 10, 60, 0, 0, 0), -- Deathstalker Commander Belmont
(44790, 10, 60, 0, 0, 0), -- Deathstalker
(45489, 10, 60, 0, 0, 0), -- Apothecary Chase
(45490, 10, 60, 0, 0, 0), -- Apothecary Marry
(45491, 10, 60, 0, 0, 0), -- Apothecary Harrington
(1952, 10, 60, 0, 0, 0), -- High Executor Hadrec
(6389, 10, 60, 0, 0, 0), -- Deathguard Podrig
(45496, 10, 60, 0, 0, 0), -- Commander Hickley
(45910, 10, 60, 0, 0, 0), -- Cowering Trooper (Of No Consequence 27547)
(3557, 10, 60, 0, 0, 0), -- Guillaume Sorouy
(6739, 10, 60, 0, 0, 0), -- Innkeeper Bates
(9979, 10, 60, 0, 0, 0), -- Sarah Goode
(49715, 10, 60, 0, 0, 0), -- Dark Cleric Pordon
(49716, 10, 60, 0, 0, 0), -- Thom Denger
(49718, 10, 60, 0, 0, 0), -- Bee Bruxworthy
(49720, 10, 60, 0, 0, 0), -- Eugene Daller
(49870, 10, 60, 0, 0, 0), -- Angela Hipple
(49958, 10, 60, 0, 0, 0), -- Matt Bruxworthy
(49960, 10, 60, 0, 0, 0); -- Hobbes
