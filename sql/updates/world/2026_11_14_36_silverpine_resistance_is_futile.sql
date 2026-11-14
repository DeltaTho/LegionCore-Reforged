-- Resistance is Futile (27423) is given on the way out of Emberstone Village (warcraft.wiki.gg: it comes over the F.C.D.,
-- "<The F.C.D. buzzes.> This is Commander Lorna Crowley..."). Legion, like both world databases, has only Forward Commander
-- Onslaught offer it, and he stands at Forward Command, which is overrun (and his holding camp phased away, 2026_11_14_31) by the
-- time Fall Back! is handed in at Emberstone: the quest could not be had, and The Great Escape needs it (2026_11_14_30).
-- The Cataclysm Classic database ties area triggers 6256-6259 to this quest: there they are four area-trigger objectives of 27423
-- itself (quest_objectives 441383-441386, type 10), not starters; Legion's 27423 has only its kill objective. The triggers sit
-- around Emberstone's Belmont (6256, radius 30), on the road out (6257, 6258, radius 15) and across the way south (6259, a band
-- 393 yd wide), all with phase 274 in AreaTrigger.db2. Offering the quest from them is ours, as MoP 986_50 did with its
-- areatrigger_queststarter (a table Legion lacks): Legion's SmartTrigger offers it in its window on entering (SMART_ACTION_OFFER_QUEST
-- from an area trigger lets the player accept a quest offered by no NPC; CanTakeQuest keeps the prerequisite Fall Back! rewarded
-- and stops once it is taken). All four are kept so that a player who declines, or leaves by another way, is offered it again
-- further on; 6259 catches everyone heading for Tempest's Reach. With the prerequisite, these triggers are the only giver in
-- practice: Onslaught (phase 199) is gone once Fall Back! is taken.
DELETE FROM `areatrigger_scripts` WHERE `entry` IN (6256, 6257, 6258, 6259);
INSERT INTO `areatrigger_scripts` (`entry`, `ScriptName`) VALUES
(6256, 'SmartTrigger'), (6257, 'SmartTrigger'), (6258, 'SmartTrigger'), (6259, 'SmartTrigger');
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (6256, 6257, 6258, 6259) AND `source_type`=2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(6256, 2, 0, 0, '', 46, 0, 100, 0, 6256, 0, 0, 0, 0, 7, 27423, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Emberstone Village - On Trigger - Offer Quest ''Resistance is Futile'''),
(6257, 2, 0, 0, '', 46, 0, 100, 0, 6257, 0, 0, 0, 0, 7, 27423, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Emberstone Village - On Trigger - Offer Quest ''Resistance is Futile'''),
(6258, 2, 0, 0, '', 46, 0, 100, 0, 6258, 0, 0, 0, 0, 7, 27423, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Emberstone Village - On Trigger - Offer Quest ''Resistance is Futile'''),
(6259, 2, 0, 0, '', 46, 0, 100, 0, 6259, 0, 0, 0, 0, 7, 27423, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Emberstone Village - On Trigger - Offer Quest ''Resistance is Futile''');
