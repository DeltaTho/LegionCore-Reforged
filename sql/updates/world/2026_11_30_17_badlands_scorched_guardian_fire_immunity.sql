-- Lethlor Ravine: the Scorched Guardians 2726 take no fire damage (First Sample: Wild Eggs 27765 area).
--
-- Sourced: Wowhead comments 2010-11-29 [+2] (after the revamp: "still around in 4.X ... completely immune to fire"),
--   2010-03-13 [+2], 2006-12-30 [+7], 2007-07-09 [+7]; TDB 4.4.2 CreatureImmunitiesId -2 (no such column here).
-- Ours (as MoP 2cf771a8): the means, Immunity: Fire 7942 (7.3.5: aura 39 SCHOOL_IMMUNITY, misc 4 = fire; passive) as a template
--   addon aura. Legion's addon row (bytes1 0x03000000 = flying anim tier, bytes2 1) keeps its other columns; auras was NULL.
-- Ported-From: MoP 5.4.8 2cf771a8 "DB/Creature: Make the Scorched Guardians of Lethlor Ravine immune to fire"

UPDATE `creature_template_addon` SET `auras` = '7942' WHERE `entry` = 2726;
