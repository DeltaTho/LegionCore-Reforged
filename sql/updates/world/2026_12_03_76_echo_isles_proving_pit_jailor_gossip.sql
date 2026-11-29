-- Proving Pit: only a player on a Proving Pit quest can ask the Darkspear Jailor for the challenge; the caged scout is no quest giver.
-- Legion's jailor option (menu 10974 option 1, broadcast 37885) and its SmartAI gossip-select row had no conditions: anyone could
-- start the event and summon a scout. Sourced: MoP / TDB 12.1.0 gate the option on the quest being taken (any of the nine Proving
-- Pit quests). Conditions on the option (source 15) and on SmartAI row 39062 id 0 (source 22, SourceGroup = id + 1), because
-- sGossipSelect runs before the menu check. 38142 npcflag 2 -> 0 (TDB 4.4.2 / 12.1.0 / mop: 0; it starts and ends nothing).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10974 AND `SourceEntry` = 1;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` = 39062 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 10974, 1, 0, 0, 9, 0, 24642, 0, 0, 0, 0, '', 'Darkspear Jailor - challenge option while Proving Pit (warrior) is taken'),
(15, 10974, 1, 0, 1, 9, 0, 24754, 0, 0, 0, 0, '', 'Darkspear Jailor - challenge option while Proving Pit (mage) is taken'),
(15, 10974, 1, 0, 2, 9, 0, 24762, 0, 0, 0, 0, '', 'Darkspear Jailor - challenge option while Proving Pit (shaman) is taken'),
(15, 10974, 1, 0, 3, 9, 0, 24768, 0, 0, 0, 0, '', 'Darkspear Jailor - challenge option while Proving Pit (druid) is taken'),
(15, 10974, 1, 0, 4, 9, 0, 24774, 0, 0, 0, 0, '', 'Darkspear Jailor - challenge option while Proving Pit (rogue) is taken'),
(15, 10974, 1, 0, 5, 9, 0, 24780, 0, 0, 0, 0, '', 'Darkspear Jailor - challenge option while Proving Pit (hunter) is taken'),
(15, 10974, 1, 0, 6, 9, 0, 24786, 0, 0, 0, 0, '', 'Darkspear Jailor - challenge option while Proving Pit (priest) is taken'),
(15, 10974, 1, 0, 7, 9, 0, 26276, 0, 0, 0, 0, '', 'Darkspear Jailor - challenge option while Proving Pit (warlock) is taken'),
(15, 10974, 1, 0, 8, 9, 0, 31161, 0, 0, 0, 0, '', 'Darkspear Jailor - challenge option while Proving Pit (monk) is taken'),
(22, 1, 39062, 0, 0, 9, 0, 24642, 0, 0, 0, 0, '', 'Darkspear Jailor - gossip select only on Proving Pit (warrior)'),
(22, 1, 39062, 0, 1, 9, 0, 24754, 0, 0, 0, 0, '', 'Darkspear Jailor - gossip select only on Proving Pit (mage)'),
(22, 1, 39062, 0, 2, 9, 0, 24762, 0, 0, 0, 0, '', 'Darkspear Jailor - gossip select only on Proving Pit (shaman)'),
(22, 1, 39062, 0, 3, 9, 0, 24768, 0, 0, 0, 0, '', 'Darkspear Jailor - gossip select only on Proving Pit (druid)'),
(22, 1, 39062, 0, 4, 9, 0, 24774, 0, 0, 0, 0, '', 'Darkspear Jailor - gossip select only on Proving Pit (rogue)'),
(22, 1, 39062, 0, 5, 9, 0, 24780, 0, 0, 0, 0, '', 'Darkspear Jailor - gossip select only on Proving Pit (hunter)'),
(22, 1, 39062, 0, 6, 9, 0, 24786, 0, 0, 0, 0, '', 'Darkspear Jailor - gossip select only on Proving Pit (priest)'),
(22, 1, 39062, 0, 7, 9, 0, 26276, 0, 0, 0, 0, '', 'Darkspear Jailor - gossip select only on Proving Pit (warlock)'),
(22, 1, 39062, 0, 8, 9, 0, 31161, 0, 0, 0, 0, '', 'Darkspear Jailor - gossip select only on Proving Pit (monk)');
UPDATE `creature_template` SET `npcflag` = 0 WHERE `entry` = 38142;
