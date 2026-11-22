-- Swamp of Sorrows, the assault on Stonard: the Stonard Attack sky over the town while the assault is held.
--
-- What was wrong in Legion: spell 87292 "Stonard Attack - Skybox" (7.3.5 = 5.4.8: FORCE_WEATHER misc 21 and SCREEN_EFFECT 776,
-- infinite; both auras handled, SpellAuraEffects.cpp 260 / 331) is never applied: no spell_area row.
-- Sourced: the spell sits in the id block of the battle's spells (Marked for Retrieval 87293 / 87296) and nothing else
-- references it (MoP research S3 0.1 [V DBC]).
-- Ours (MoP plan question 4; no sniff or comment places it): Stonard (area 75) while Assault on Stonard, Cutting Supply or
-- We're Under Attack! is in the log (quest_start_status 10 = complete | incomplete; SpellArea::IsFitToRequirements,
-- SpellMgr.cpp:1183-1189). Legion's Player::SetQuestUpdate re-checks only the rows keyed on the changed quest (as quest_start
-- or quest_end) and removes the aura if none of them fits: the two Alliance rows are therefore keyed on each other as quest_end
-- with every status allowed (107 = none | complete | incomplete | failed | rewarded), so handing in one of the two while the
-- other is still held keeps the sky. The aura goes on leaving Stonard, on the last hand-in and on abandoning; spell_area auras
-- are never saved. New rows only (Legion has none for 87292).

DELETE FROM `spell_area` WHERE `spell`=87292;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(87292,75,27849,27851,0,0,0,0,2,1,10,107),
(87292,75,27851,27849,0,0,0,0,2,1,10,107),
(87292,75,27857,0,0,0,0,0,2,1,10,0);
