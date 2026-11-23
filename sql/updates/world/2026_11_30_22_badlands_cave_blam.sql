-- The Hidden Clutch: Dr. Hieronymus Blam stands in the cave only once Devastation is handed in, to give and take The Egg Lives On.
--
-- Before this Legion's cave copy of Blam (250455, 9 yd from Rhea's Final Note) stood there for everyone from the start, offering
-- his Agmond's End quests (Troggish Troubles, Dustwind Dig / Bloodwatcher Point, the egg deliveries) on the Hidden Clutch hill
-- long before the story brings the player there.
-- Now 250455 carries Generic Quest Invisibility 12 (83323, type 20, amount 100) and the player gets the cave's "See Quest Invis
-- 12" (87428, type 20, amount 1000, AreaGroup {5592 The Hidden Clutch}; otherwise unused) from Devastation 27930 rewarded on.
-- Sourced: "Upon completing the quest, Dr. Hieronymus Blam appears at the mouth of the cave" (wiki, Devastation notes); 83323 and
--   87428 (7.3.5 = 5.4.8). Kept from Legion: the spot (sniff precision; the Wowhead pins (17.8,30.6) / (18,30.4) put him about
--   30 yd further out, at the mouth, where MoP placed its own copy by hand: not moved without a sniff to prefer).
-- Ours (as MoP 62ba4800): the bound (from Devastation rewarded, for good).
-- Legion rows replaced: none (new guid creature_addon row: it replaces the template addon for 250455, whose values it copies:
--   bytes1 0, bytes2 2 = sheathed, emote 0, plus the aura).
-- The Egg Lives On 27859 is already gated on Devastation in Legion (quest_template_addon PrevQuestID 27930).
-- Ported-From: MoP 5.4.8 62ba4800 "DB/Creature: Put Dr. Blam at the Hidden Clutch cave after Devastation"

DELETE FROM `creature_addon` WHERE `guid` = 250455;
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(250455, 0, 0, 0, 2, 0, '83323');

DELETE FROM `spell_area` WHERE `spell` = 87428;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(87428, 5592, 27930, 0, 0, 0, 0, 0, 2, 1, 64, 0);  -- Devastation rewarded
