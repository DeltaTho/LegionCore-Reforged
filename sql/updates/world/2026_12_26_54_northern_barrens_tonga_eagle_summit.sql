-- Northern Barrens, A Growing Problem (13988): Tonga's eagle follows its owner, circles the Thunderhead Summit banner and
-- a ghostly Tonga appears and speaks; the objective completes for the eagle's owner only
-- (npc_northern_barrens_tonga_eyes, zone_northern_barrens_s6.cpp).
-- Sourced: Wowhead 13988 comments 2010-07-07 beta, 2011-01-14 [+20], 2012-02-19 [+214] and replies, 2013-04-04 [+9],
-- 2014-02-09; broadcast texts 34863 (eagle emote) and 34864-34868 (Tonga's spirit, all five his as the wiki gives them).
-- Ours: the lines private to the eagle's owner (TalkToPlayer), the scene timing.

-- The eagle runs the scene and keeps gravity off while it flies (Flight 1 = DisableGravity in the air).
UPDATE `creature_template` SET `ScriptName` = 'npc_northern_barrens_tonga_eyes' WHERE `entry` = 34615 AND `AIName` = '';
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 34615;
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(34615, 1, 0, 1, 0, 0, NULL);

-- The summit object's two timer rows go: row 0 gave 34631 to every player within 7 yd of any eagle, row 1 cast 65763 from
-- the object at a position (SmartScript returns before casting for a gameobject source), so no spirit ever came.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 195146 AND `source_type` = 1 AND `id` IN (0, 1);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` IN (1, 2) AND `SourceEntry` = 195146 AND `SourceId` = 1;
UPDATE `gameobject_template` SET `AIName` = '' WHERE `entry` = 195146 AND `AIName` = 'SmartGameObjectAI';

-- Tonga's spirit is the eagle's actor now: its own rows (say line 0 to everyone, step forward, despawn after 8 s) would cut
-- the five lines short. It keeps AIName SmartAI with no rows; the eagle speaks its lines and despawns it.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34623 AND `source_type` = 0 AND `id` IN (0, 1, 2);

-- Lines (Legion's 34623 group 0, BT 34864, stays)
DELETE FROM `creature_text` WHERE `CreatureID` = 34615 AND `GroupID` = 0;
DELETE FROM `creature_text` WHERE `CreatureID` = 34623 AND `GroupID` IN (1, 2, 3, 4);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(34615, 0, 0, 'Tonga''s eagle calls out, then circles toward the peak.', 16, 0, 100, 0, 0, 0, 34863, 0, 0, 0, 'Tonga''s Eyes - 13988 summit reached'),
(34623, 1, 0, 'Merciful Earthmother, look at the scope of the devastation! We''re lucky the entirety of the Barrens isn''t crumbling into the sea.', 12, 0, 100, 0, 0, 0, 34865, 0, 0, 0, 'Tonga''s Spirit - 13988 summit'),
(34623, 2, 0, 'But what''s this? Something else is happening to the land south of the fissure.', 12, 0, 100, 0, 0, 0, 34866, 0, 0, 0, 'Tonga''s Spirit - 13988 summit'),
(34623, 3, 0, 'Indeed, the flora is growing unchecked, devouring the land. Similar to our findings from the oases.', 12, 0, 100, 0, 0, 0, 34867, 0, 0, 0, 'Tonga''s Spirit - 13988 summit'),
(34623, 4, 0, 'We must do everything in our power to stop the same from happening here. We''ll have to step up our investigations of the oases and stop this phenomenon at the source. We''ll talk again at Crossroads!', 12, 0, 100, 0, 0, 0, 34868, 0, 0, 0, 'Tonga''s Spirit - 13988 summit');
