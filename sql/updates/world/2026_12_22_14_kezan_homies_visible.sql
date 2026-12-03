-- Kezan (KA2, MoP ledger 56 / and 75): Ace, Gobber and Izzy are seen only by a player on Rolling with
-- my Homies (14071), glowing, until he picks each one up.
--
-- Legion: the three homies 34892 Ace / 34954 Gobber / 34890 Izzy already carry their quest invisibility (template auras
-- 66403 / 66404 / 66405, types 7 / 8 / 9) as both TDBs, but nothing in Kezan gives the detections: no spell_area row for
-- 49416 / 49417 / 60922 in 4737 or its areas, and npc_hot_rod (kezan.cpp:194, the only code that set the detection by hand)
-- is commented out of AddSC_kezan (kezan.cpp:1534). Nobody ever sees them; Megs' public 300 s stand-ins stood in for them
-- (removed in 2026_12_22_13).
-- Sourced: TDB 4.4.2 and 12.1.0 spell_area 49416 area 4767 / 49417 zone 4737 / 60922 area 4765, quest_start 14071, start
-- status 8 (in progress), end status 11, autocast; Wowhead 14071 2010-12-26 [+3] (the homies glow: 70571 Holy Zone Visual,
-- as MoP). Spawns: Ace 240082 in area 4767, Izzy 240080 in 4765, Gobber 240081 in 4737 (zone level), as the rows need.
-- Ours (as MoP): once a homie's objective is done (QUEST_OBJECTIVE_DONE 41 keyed on the objective's ObjectID: 34957 Ace,
-- 34958 Gobber, 34959 Izzy - Player::GetQuestObjectiveData(questId, objectId), Player.cpp:21704), his detection is refused in
-- Kezan, so spell_area cannot bring the static homie back beside the copy riding or walking with the player after an area
-- or zone change or a relog. The pickup itself removes the aura (event brief E1).
-- Legion already has one spell condition on 49417 (ElseGroup 0: not while aura 187307 "Examining"). ElseGroups are ORed, so
-- the Kezan rows are built around it: group 0 keeps its meaning outside Kezan (+ "not in zone 4737"), group 1 is Kezan only
-- (zone 4737 AND objective not done). 49416 and 60922 have no Legion conditions; they get the same two groups.
UPDATE `creature_template_addon` SET `auras` = '70571 66403' WHERE `entry` = 34892 AND `auras` = '66403';
UPDATE `creature_template_addon` SET `auras` = '70571 66404' WHERE `entry` = 34954 AND `auras` = '66404';
UPDATE `creature_template_addon` SET `auras` = '70571 66405' WHERE `entry` = 34890 AND `auras` = '66405';
DELETE FROM `spell_area` WHERE `quest_start` = 14071 AND ((`spell` = 49416 AND `area` = 4767) OR (`spell` = 49417 AND `area` = 4737) OR (`spell` = 60922 AND `area` = 4765));
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(49416, 4767, 14071, 0, 0, 0, 0, 0, 2, 1, 8, 11),
(49417, 4737, 14071, 0, 0, 0, 0, 0, 2, 1, 8, 11),
(60922, 4765, 14071, 0, 0, 0, 0, 0, 2, 1, 8, 11);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceGroup` = 0 AND `SourceId` = 0 AND (
  (`SourceEntry` IN (49416, 49417, 60922) AND `ElseGroup` = 0 AND `ConditionTypeOrReference` = 4 AND `ConditionValue1` = 4737) OR
  (`SourceEntry` IN (49416, 49417, 60922) AND `ElseGroup` = 1 AND `ConditionTypeOrReference` = 4 AND `ConditionValue1` = 4737) OR
  (`SourceEntry` = 49416 AND `ElseGroup` = 1 AND `ConditionTypeOrReference` = 41 AND `ConditionValue1` = 14071 AND `ConditionValue2` = 34957) OR
  (`SourceEntry` = 49417 AND `ElseGroup` = 1 AND `ConditionTypeOrReference` = 41 AND `ConditionValue1` = 14071 AND `ConditionValue2` = 34958) OR
  (`SourceEntry` = 60922 AND `ElseGroup` = 1 AND `ConditionTypeOrReference` = 41 AND `ConditionValue1` = 14071 AND `ConditionValue2` = 34959));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 49416, 0, 0, 4, 0, 4737, 0, 0, 1, 0, '', 'Generic Quest Invisibility Detection 1: outside Kezan as before'),
(17, 0, 49416, 0, 1, 4, 0, 4737, 0, 0, 0, 0, '', 'Generic Quest Invisibility Detection 1: in Kezan ...'),
(17, 0, 49416, 0, 1, 41, 0, 14071, 34957, 0, 1, 0, '', '... only until Ace is picked up (14071)'),
(17, 0, 49417, 0, 0, 4, 0, 4737, 0, 0, 1, 0, '', 'Generic Quest Invisibility Detection 2: outside Kezan as before (with the Examining row)'),
(17, 0, 49417, 0, 1, 4, 0, 4737, 0, 0, 0, 0, '', 'Generic Quest Invisibility Detection 2: in Kezan ...'),
(17, 0, 49417, 0, 1, 41, 0, 14071, 34958, 0, 1, 0, '', '... only until Gobber is picked up (14071)'),
(17, 0, 60922, 0, 0, 4, 0, 4737, 0, 0, 1, 0, '', 'Generic Quest Invisibility Detection 3: outside Kezan as before'),
(17, 0, 60922, 0, 1, 4, 0, 4737, 0, 0, 0, 0, '', 'Generic Quest Invisibility Detection 3: in Kezan ...'),
(17, 0, 60922, 0, 1, 41, 0, 14071, 34959, 0, 1, 0, '', '... only until Izzy is picked up (14071)');
