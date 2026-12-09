-- Orgrimmar, Weapons of Mass Dysfunction (26294): the inspection of the three Hellscream Demolishers is scripted
-- (zone_orgrimmar.cpp: npc_orgrimmar_hellscream_demolisher, npc_orgrimmar_chief_engineer). Lands WITH that C++.
--
-- What the player sees: right-clicking a demolisher (spanner cursor) casts Inspection. At the two working ones the
-- Chief Engineer boasts ("Ready for inspection, sir!" / "See that? Ironclad!"; "The Throttler" / "Takes a lickin'...")
-- and can be punted for 30 s, for nothing. The third one, nearest the city centre, falls apart: "Discovered" credit;
-- its engineer cowers and pleads ("Uh oh. Um. Oops." ... "Wanna see?"), and a punt (Discipline, on foot) during the
-- pleading credits the punter, while the nearby Goblin Siegeworkers run to the wreck ("We'll get right on this, sir!").
-- Unpunished, he takes off running. The wreck and its engineer are back two minutes after the fall.
-- Before: neither demolisher nor engineer had any AI, text or credit; the quest could not be completed.
--
-- Sourced: both TDBs (spellclick spells 79545 / 79568, as world_legion already has; 120 s respawn; Siegeworker lines and
-- emotes; the engineer lines of the faulty demolisher), broadcast texts 42555-42568 / 42587-42590 (frFR in
-- hotfixes_legion.broadcast_text_locale), Wowhead comments and the wiki (line order, "the third one", "punt",
-- "a minute or two"; MoP research D3). Ours: the timings, the cheer on the second lines, the conditions below.
-- Idempotent: DELETE + INSERT of exactly the rows added; absolute UPDATEs.

-- Respawn as both TDBs (world_legion 180). The faulty pair's return is set by the script (120 s after the fall).
UPDATE `creature` SET `spawntimesecs` = 120 WHERE `guid` IN (265046, 265054, 265060) AND `id` = 42673;
UPDATE `creature` SET `spawntimesecs` = 120 WHERE `guid` IN (265047, 265050, 265061) AND `id` = 42671;

UPDATE `creature_template` SET `ScriptName` = 'npc_orgrimmar_hellscream_demolisher' WHERE `entry` = 42673;
UPDATE `creature_template` SET `ScriptName` = 'npc_orgrimmar_chief_engineer' WHERE `entry` = 42671;

-- Both spells are TARGET_UNIT_NEARBY_ENTRY (38), which takes its entry from conditions; without them the nearest unit
-- of any kind within 10 yd is hit (a demolisher click could inspect the engineer, a punt kick a passer-by).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (79545, 79568);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,79545,0,0,31,0,3,42673,0,0,0,'','Inspection - on a Hellscream Demolisher'),
(13,1,79568,0,0,31,0,3,42671,0,0,0,'','Discipline - on a Chief Engineer');

-- Only players on the quest can inspect or punt (a shared scene: an idle click by anyone else would wreck the faulty
-- demolisher for two minutes).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` IN (42673, 42671) AND `SourceEntry` IN (79545, 79568);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,42673,79545,0,0,9,0,26294,0,0,0,0,'','Hellscream Demolisher - Inspection only with Weapons of Mass Dysfunction in progress'),
(18,42671,79568,0,0,9,0,26294,0,0,0,0,'','Chief Engineer - Discipline only with Weapons of Mass Dysfunction in progress');

-- Chief Engineer: one group per line, the script picks them (world_legion has no 42671 text).
DELETE FROM `creature_text` WHERE `CreatureID` = 42671 AND `GroupID` BETWEEN 0 AND 12;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(42671,0,0,'Ready for inspection, $gsir:ma''am;!',12,0,100,66,0,0,42555,0,0,0,'Chief Engineer - first working demolisher inspected (26294)'),
(42671,1,0,'See that? Ironclad!',12,0,100,4,0,0,42558,0,0,0,'Chief Engineer - first working demolisher holds'),
(42671,2,0,'This baby is all mine! I call her, "The Throttler."',12,0,100,66,0,0,42556,0,0,0,'Chief Engineer - second working demolisher inspected'),
(42671,3,0,'That''s right. Takes a lickin'' but keeps on kickin'' butt!',12,0,100,4,0,0,42559,0,0,0,'Chief Engineer - second working demolisher holds'),
(42671,4,0,'Ready for inspection! ...Be gentle.',12,0,100,66,0,0,42557,0,0,0,'Chief Engineer - faulty demolisher inspected'),
(42671,5,0,'Uh oh. Um. Oops.',12,0,100,0,0,0,42561,0,0,0,'Chief Engineer - faulty demolisher fell apart, pleading 1'),
(42671,6,0,'Look, look, it''s okay! It''s just a tiny little glitch. See?',12,0,100,0,0,0,42562,0,0,0,'Chief Engineer - pleading 2'),
(42671,7,0,'A little paint and it''ll be fine!',12,0,100,0,0,0,42563,0,0,0,'Chief Engineer - pleading 3'),
(42671,8,0,'It''s still good enough to ship. I can fix it with a patch!',12,0,100,0,0,0,42568,0,0,0,'Chief Engineer - pleading 4'),
(42671,9,0,'I ... I never wanted to be an engineer anyways.',12,0,100,0,0,0,42564,0,0,0,'Chief Engineer - pleading 5'),
(42671,10,0,'I always wanted to be... a dancer! Power tools frighten me.',12,0,100,0,0,0,42565,0,0,0,'Chief Engineer - pleading 6'),
(42671,11,0,'I can float. On my toes. I''m like a butterfly. Wanna see?',12,0,100,0,0,0,42566,0,0,0,'Chief Engineer - pleading 7'),
(42671,12,0,'%s takes off running.',16,0,100,0,0,0,42567,0,0,0,'Chief Engineer - not punished, runs off');

-- Goblin Siegeworker: as both TDBs (world_legion has no 42650 text).
DELETE FROM `creature_text` WHERE `CreatureID` = 42650 AND `GroupID` BETWEEN 0 AND 2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(42650,0,0,'We''ll get right on this, $gsir:ma''am;!',12,0,100,432,0,0,42587,0,0,0,'Goblin Siegeworker - sent to the faulty demolisher (26294)'),
(42650,1,0,'We''re on it!',12,0,100,432,0,0,42589,0,0,0,'Goblin Siegeworker - sent to the faulty demolisher'),
(42650,2,0,'Yes $gsir:ma''am;! Right away, $gsir:ma''am;! ',12,0,100,432,0,0,42590,0,0,0,'Goblin Siegeworker - sent to the faulty demolisher');
