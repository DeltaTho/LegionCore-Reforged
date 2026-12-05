-- Northern Barrens, Verog the Dervish (851): only Wyneth's death calls Verog. She calls out for her mate, Verog yells
-- "I am summoned! Intruders, come to my tent and face your death!", charges and attacks her killer (a killer beyond leash
-- range of his summon spot makes him evade), and goes away 2 minutes
-- after his fight ends (or 2 minutes after his death, to leave time to loot his head). A second Verog is not called while
-- the first one is still alive near Wyneth.
-- Sourced: killing other Kolkar no longer summons Verog since Cataclysm (Wowhead comments 2010-07-07 beta [+52], 2010-11-24
-- [+3], 2014-09-28 [+12] "Just kill Wyneth and Verog the Dervish will spawn"); Wyneth's emote
-- BroadcastText 35124; Verog's yell BroadcastText 1079 and his Rushing Charge on aggro (both TDBs). Ours: the 2-minute
-- lifetime (as the MoP fix), attacking the killer, the one-Verog guard (80 yd), and removing the Kolkar death summons
-- against both TDBs (they keep the Vanilla rows: 3274 3%, 3397 20%), on the strength of those comments (the TDB rows are Vanilla conversions,
-- not sniffs).
-- Removes Legion's 20% / 10% "I am slain! Summon Verog!" death summons of Kolkar Pack Runner 3274 (ids 1-2), Kolkar
-- Bloodcharger 3397 (ids 2-3) and the orphan death line of Kolkar Marauder 3275 (id 1 link 2, which linked to its Tetanus
-- row), and their group-0 texts (BroadcastText 1017), which no other row speaks.

-- Kolkar no longer call Verog (exact keys; 3275 has a second id 1, the Strike, which stays).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3274 AND `source_type` = 0 AND `id` = 1 AND `link` = 2 AND `event_type` = 6 AND `action_type` = 12;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3274 AND `source_type` = 0 AND `id` = 2 AND `link` = 0 AND `event_type` = 61 AND `action_type` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3397 AND `source_type` = 0 AND `id` = 2 AND `link` = 3 AND `event_type` = 6 AND `action_type` = 12;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3397 AND `source_type` = 0 AND `id` = 3 AND `link` = 0 AND `event_type` = 61 AND `action_type` = 1;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3275 AND `source_type` = 0 AND `id` = 1 AND `link` = 2 AND `event_type` = 6 AND `action_type` = 1;
DELETE FROM `creature_text` WHERE `CreatureID` IN (3274, 3275, 3397) AND `GroupID` = 0 AND `ID` = 0 AND `BroadcastTextID` = 1017;

-- Wyneth: her death calls Verog for 2 minutes out of combat, attacking her killer (action_param5 attackInvoker).
UPDATE `smart_scripts` SET `action_param2` = 4, `action_param3` = 120000, `action_param5` = 1,
    `comment` = 'Wyneth - On Death - Summon Verog the Dervish (2 min out of combat), attack killer'
WHERE `entryorguid` = 34846 AND `source_type` = 0 AND `id` = 0 AND `link` = 0 AND `event_type` = 6 AND `action_type` = 12;

-- No second Verog while one is alive near her (Wyneth respawns every 300 s; Verog stays while he fights).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 34846 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 1, 34846, 0, 0, 29, 1, 3395, 80, 0, 1, 0, '', 'Wyneth - summon Verog only when no living Verog is within 80 yd of her');

DELETE FROM `creature_text` WHERE `CreatureID` = 34846 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34846, 0, 0, '%s calls out for her mate!', 16, 0, 100, 0, 0, 0, 35124, 0, 0, 0, 'Wyneth - death');

DELETE FROM `creature_text` WHERE `CreatureID` = 3395 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(3395, 0, 0, 'I am summoned!  Intruders, come to my tent and face your death!', 14, 0, 100, 0, 0, 0, 1079, 0, 0, 0, 'Verog the Dervish - summoned');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 34846 AND `source_type` = 0 AND `id` = 3;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3395 AND `source_type` = 0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34846, 0, 3, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wyneth - On Death - Emote Line 0 (calls out for her mate)'),
(3395, 0, 1, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Verog the Dervish - On Just Summoned - Yell Line 0'),
(3395, 0, 2, 0, '', 4, 0, 100, 1, 0, 0, 0, 0, 0, 11, 6268, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Verog the Dervish - On Aggro - Cast Rushing Charge on victim (No Repeat)');
