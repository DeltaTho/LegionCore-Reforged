-- Badlands, Tomb of the Watchers: The Warden 46768 and The Sentinel 46769 wake for Ancient Protectors 27793 / 27887.
--
-- Legion before: both golems had AIName SmartAI with no rows and gossip_menu_id 0 (UWOW), although Legion holds their sniffed
--   menus 12146 / 12147 (texts 17072+17074 / 17073+17075) and the option "<Place the pawn in the indentation.>" (BroadcastText
--   46824). So clicking a golem showed no text and no option, nothing could wake it, and Ancient Protectors could not be done.
-- What the player sees now: with Ancient Protectors in progress, the quest text ("Judging by its color, this must be The Warden
--   ..." / "This red statue looks a lot like the Sentinel's pawn ...") and the option; everyone else the inert text and no
--   option. On the option the gossip closes, the golem loses its freeze aura 87134, casts Ancient Protectors: Awaken 87147, says
--   Legion's own sniffed line (group 1: the Warden "Online." 78318, the Sentinel "Active." 50356; MoP had them the other way and
--   in group 0), and about 3 s later turns hostile (470) and attacks that player; in the fight Shockwave 83370 / Heave 83368.
--   After an evade (6 s without combat after waking, or the player dead or gone) and after a respawn it is friendly and frozen
--   again (JustReachedHome -> OnReset -> RESET rows; SmartAI::JustRespawned restores the template faction, the addon aura is
--   reloaded).
-- Sourced: texts and option (Legion's sniffed gossip rows; wiki), the stretch and attack (comment 2010-12-08), the abilities
--   (Wowhead abilities tabs), 87147 (DB2). Ours: 3 s, the ability timers, the 6 s evade, the conditions.
-- Translated from MoP 38fecbb6: CONDITION_QUESTSTATE 47 (missing in Legion; 47 is TERRAIN_SWAP) -> CONDITION_QUESTTAKEN 9
--   (incomplete only, = MoP mask 8); TALK group 0 -> Legion's group 1; a source-22 condition on row 0 because sGossipSelect runs
--   before the menu check in Legion (a forged select would otherwise wake the golem for anyone). Same SmartAI numbers otherwise
--   (enum_map: no flags), SET_REACT_STATE values 0/2 only (the loader rejects > 2).
-- Legion rows overwritten: creature_template.gossip_menu_id 0 of 46768 / 46769 (UWOW left it 0; the menus exist). No Legion
--   smart_scripts or conditions exist for these ids (checked 2026-11-22): the deletes only clear this file's own rows.

UPDATE `creature_template` SET `gossip_menu_id` = 12146, `AIName` = 'SmartAI' WHERE `entry` = 46768;
UPDATE `creature_template` SET `gossip_menu_id` = 12147, `AIName` = 'SmartAI' WHERE `entry` = 46769;

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (46768, 46769) AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(46768, 0, 0, 1, '', 62, 0, 100, 0, 12146, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - On pawn option selected - Close gossip'),
(46768, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 87134, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - Linked - Remove Guardian Freeze Aura'),
(46768, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 87147, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - Linked - Cast Ancient Protectors: Awaken'),
(46768, 0, 3, 4, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - Linked - Say Line 1 (Online)'),
(46768, 0, 4, 5, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - Linked - Store invoker'),
(46768, 0, 5, 6, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - Linked - Set phase 1 (woken)'),
(46768, 0, 6, 7, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - Linked - Passive until in combat'),
(46768, 0, 7, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 3000, 3000, 0, 0, 100, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - Linked - Timed event 1 in 3 s'),
(46768, 0, 8, 9, '', 59, 0, 100, 0, 1, 0, 0, 0, 0, 2, 470, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - On timed event 1 - Set faction 470'),
(46768, 0, 9, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'The Warden - Linked - Attack stored invoker'),
(46768, 0, 10, 0, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - On aggro - Aggressive'),
(46768, 0, 11, 0, '', 0, 0, 100, 0, 5000, 7000, 8000, 12000, 0, 11, 83370, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - In combat - Cast Shockwave'),
(46768, 0, 12, 13, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - On reset - Template faction'),
(46768, 0, 13, 14, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 75, 87134, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - Linked - Add Guardian Freeze Aura'),
(46768, 0, 14, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - Linked - Aggressive'),
(46768, 0, 15, 0, '', 1, 1, 100, 0, 6000, 6000, 2000, 2000, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Warden - Out of combat 6 s after waking (phase 1) - Evade (back friendly and frozen)'),
(46769, 0, 0, 1, '', 62, 0, 100, 0, 12147, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - On pawn option selected - Close gossip'),
(46769, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 87134, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - Linked - Remove Guardian Freeze Aura'),
(46769, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 87147, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - Linked - Cast Ancient Protectors: Awaken'),
(46769, 0, 3, 4, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - Linked - Say Line 1 (Active)'),
(46769, 0, 4, 5, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - Linked - Store invoker'),
(46769, 0, 5, 6, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - Linked - Set phase 1 (woken)'),
(46769, 0, 6, 7, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - Linked - Passive until in combat'),
(46769, 0, 7, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 67, 1, 3000, 3000, 0, 0, 100, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - Linked - Timed event 1 in 3 s'),
(46769, 0, 8, 9, '', 59, 0, 100, 0, 1, 0, 0, 0, 0, 2, 470, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - On timed event 1 - Set faction 470'),
(46769, 0, 9, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - Linked - Attack stored invoker'),
(46769, 0, 10, 0, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - On aggro - Aggressive'),
(46769, 0, 11, 0, '', 0, 0, 100, 0, 5000, 7000, 8000, 12000, 0, 11, 83368, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - In combat - Cast Heave'),
(46769, 0, 12, 13, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - On reset - Template faction'),
(46769, 0, 13, 14, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 75, 87134, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - Linked - Add Guardian Freeze Aura'),
(46769, 0, 14, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - Linked - Aggressive'),
(46769, 0, 15, 0, '', 1, 1, 100, 0, 6000, 6000, 2000, 2000, 0, 24, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'The Sentinel - Out of combat 6 s after waking (phase 1) - Evade (back friendly and frozen)');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` IN (14, 15) AND `SourceGroup` IN (12146, 12147);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 1 AND `SourceEntry` IN (46768, 46769) AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12146, 0, 0, 0, 9, 0, 27793, 0, 0, 0, 0, '', 'The Warden - pawn option while Ancient Protectors (A) is in progress'),
(15, 12146, 0, 0, 1, 9, 0, 27887, 0, 0, 0, 0, '', 'The Warden - pawn option while Ancient Protectors (H) is in progress'),
(15, 12147, 0, 0, 0, 9, 0, 27793, 0, 0, 0, 0, '', 'The Sentinel - pawn option while Ancient Protectors (A) is in progress'),
(15, 12147, 0, 0, 1, 9, 0, 27887, 0, 0, 0, 0, '', 'The Sentinel - pawn option while Ancient Protectors (H) is in progress'),
(14, 12146, 17074, 0, 0, 9, 0, 27793, 0, 0, 0, 0, '', 'The Warden - indentation text while Ancient Protectors (A) is in progress'),
(14, 12146, 17074, 0, 1, 9, 0, 27887, 0, 0, 0, 0, '', 'The Warden - indentation text while Ancient Protectors (H) is in progress'),
(14, 12146, 17072, 0, 0, 9, 0, 27793, 0, 0, 1, 0, '', 'The Warden - inert text unless Ancient Protectors (A) is in progress'),
(14, 12146, 17072, 0, 0, 9, 0, 27887, 0, 0, 1, 0, '', 'The Warden - inert text unless Ancient Protectors (H) is in progress'),
(14, 12147, 17075, 0, 0, 9, 0, 27793, 0, 0, 0, 0, '', 'The Sentinel - pawn text while Ancient Protectors (A) is in progress'),
(14, 12147, 17075, 0, 1, 9, 0, 27887, 0, 0, 0, 0, '', 'The Sentinel - pawn text while Ancient Protectors (H) is in progress'),
(14, 12147, 17073, 0, 0, 9, 0, 27793, 0, 0, 1, 0, '', 'The Sentinel - old statue text unless Ancient Protectors (A) is in progress'),
(14, 12147, 17073, 0, 0, 9, 0, 27887, 0, 0, 1, 0, '', 'The Sentinel - old statue text unless Ancient Protectors (H) is in progress'),
(22, 1, 46768, 0, 0, 9, 0, 27793, 0, 0, 0, 0, '', 'The Warden - wake only for a player on Ancient Protectors (A)'),
(22, 1, 46768, 0, 1, 9, 0, 27887, 0, 0, 0, 0, '', 'The Warden - wake only for a player on Ancient Protectors (H)'),
(22, 1, 46769, 0, 0, 9, 0, 27793, 0, 0, 0, 0, '', 'The Sentinel - wake only for a player on Ancient Protectors (A)'),
(22, 1, 46769, 0, 1, 9, 0, 27887, 0, 0, 0, 0, '', 'The Sentinel - wake only for a player on Ancient Protectors (H)');
