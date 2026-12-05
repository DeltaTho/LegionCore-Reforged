-- Northern Barrens, Drag it Out of Them (13961) / The Grol'dom Militia (13973): the Grol'dom Net ensnares a Razormane
-- Pillager (idle or fighting the player or a Grunt): it turns green, emotes "is ensnared!" and lies rooted for 300 s; the
-- netter pounds it (<Pound this chump.>) and drags the Hogtied Razormane on a rope for up to ten minutes to Togrik (Legion's
-- own pulse, 34513 id 0, credits it within 7 yd). Pillagers flee for help below 15 %. Scripts in zone_northern_barrens_s8.cpp.
--
-- Removes Legion's smart_scripts 34503 ids 0-1 (SpellHit 65580 -> invoker casts 65595, link -> despawn): the one-click
-- replacement that skipped the net, the green state and the pound gossip; the C++ AI casts 65595 from the pound option.
-- Overwrites creature_template 34503 AIName 'SmartAI' -> '' (no rows left; ScriptName chosen first anyway) and 34514's empty
-- ScriptName (its SmartAI rows 0-4 stay and run: npc_nb_hogtied_razormane derives from SmartAI).

-- The pillager: C++ net / pound / flee AI
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_nb_razormane_pillager' WHERE `entry` = 34503;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34503 AND `source_type` = 0 AND `id` = 0 AND `event_type` = 8 AND `action_type` = 85;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34503 AND `source_type` = 0 AND `id` = 1 AND `event_type` = 61 AND `action_type` = 41;

-- The hogtied copy: drag aura, cleanup, faction (SmartAI-derived)
UPDATE `creature_template` SET `ScriptName` = 'npc_nb_hogtied_razormane' WHERE `entry` = 34514;

-- Net emotes (7.3.5 BroadcastText 34691 / 34690; frFR comes from broadcast_text_locale)
DELETE FROM `creature_text` WHERE `CreatureID` = 34503 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34503, 0, 0, '%s is ensnared!', 16, 0, 100, 0, 0, 0, 34691, 0, 0, 0, 'Razormane Pillager - netted'),
(34503, 1, 0, '%s breaks out of the net.', 16, 0, 100, 0, 0, 0, 34690, 0, 0, 0, 'Razormane Pillager - net ends');

-- The net only on a Razormane Pillager, only while 13961 is in progress
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceGroup` = 0 AND `SourceEntry` = 65580;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(17, 0, 65580, 0, 0, 31, 1, 3, 34503, 0, 0, 0, '', 'Grol''dom Net - target must be a Razormane Pillager'),
(17, 0, 65580, 0, 0, 9, 0, 13961, 0, 0, 0, 0, '', 'Grol''dom Net - caster has Drag it Out of Them in progress');

