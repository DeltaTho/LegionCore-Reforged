-- Durotar: Ignoring the Warnings (25206): the Furious Earthguards 39595 and Teeming Waterguards 39596 trade blows with each
-- other and never take each other below 85 %; a player who attacks one fights it as before (12 kills, either kind counts).
-- Ours (as MoP's 2026_12_07_08, adapted; the user, play-testing on MoP 2026-11-23: they "should be in an eternal battle and
-- locked at relatively high health"). No sniff has them in combat (the TDBs: idle pairs with emote 35, file _51).
--  - The Waterguards take FactionTemplate 1681 (7.3.5 DB2: faction 957, enemy faction 74 = the Earthguards' 91; hostile to
--    players as 91, EnemyGroup 1), so the two kinds can fight (Unit::_IsValidAttackTarget, creature vs creature: one side
--    hostile is enough). The only other faction-74 NPCs in Durotar are the Foaming Sea Elementals 39272, 550+ yd away.
--  - Out of combat every 3 s each attacks the closest one of the other kind within 8 yd (pairs stand 3-4 yd apart).
--  - Legion has no creature_sparring_template: the cap is the Legion project's AI hook (wpl_sparring.h, ScriptName
--    npc_wpl_andorhal_sparring: a SmartAI, the entries' rows keep running) that never lets a creature nobody plays take one
--    below 85 % (MoP: 80 %). Players, their pets and summons are not capped.
--  - New here (not on MoP): their spells start only once a player has hit them. In 7.3.5 Splash 78542 does 182-211 flat
--    damage plus a knock-back to every enemy within 15 yd (MoP 5.4.8: 32) and Earth Spike's 90302 271 (spell_diff, DB2
--    SpellEffect); in a perpetual fight the Waterguards would splash every player walking past Thunder Ridge every ~25 s.
--    Their rows 0 (Legion's own casts, timers unchanged) run in event phase 1 only; a hit from a player sets phase 1;
--    Legion's SmartScript::OnReset (spawn, respawn, evade) sets phase 0. A phase-gated timer does not run outside its phase
--    (SmartScript::UpdateTimer), so the first cast still comes 2-6 s after the player's first hit, as before.
--    Ours: each player hit also (re)starts a 30 s action list (timer type 2, runs in combat; a new call restarts it) that sets
--    phase 0 again, so an elemental a player hit and left stops casting 30 s later instead of splashing passers-by for good.
-- Overwrites: creature_template 39596 faction 91 -> 1681; 39595/39596 ScriptName '' -> npc_wpl_andorhal_sparring (AIName stays
-- SmartAI); smart_scripts 39595/0 and 39596/0 event_phase_mask 0 -> 1 (spell, timers and target kept). New: rows 39595/39596 ids 1-3,
-- action lists 3959501/3959601, conditions 22/3/39595 and 22/3/39596.
-- Ported-From: MoP 5.4.8 a2b623e9.
UPDATE `creature_template` SET `faction` = 1681 WHERE `entry` = 39596 AND `faction` IN (91, 1681);
UPDATE `creature_template` SET `AIName` = 'SmartAI', `ScriptName` = 'npc_wpl_andorhal_sparring' WHERE `entry` IN (39595, 39596);

UPDATE `smart_scripts` SET `event_phase_mask` = 1 WHERE `source_type` = 0 AND `id` = 0
  AND ((`entryorguid` = 39595 AND `action_type` = 11 AND `action_param1` = 80117) OR (`entryorguid` = 39596 AND `action_type` = 11 AND `action_param1` = 78542));

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (39595, 39596) AND `source_type` = 0 AND `id` IN (1, 2, 3);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3959501, 3959601) AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`,
 `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`,
 `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`,
 `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39595, 0, 1, 0, '', 1, 0, 100, 0, 1000, 1000, 3000, 3000, 0, 49, 0, 0, 0, 0, 0, 0, 19, 39596, 8, 0, 0, 0, 0, 0, 0, 'Furious Earthguard - Out of Combat - Attack closest Teeming Waterguard (warring pair)'),
(39595, 0, 2, 3, '', 32, 0, 100, 0, 1, 2147483647, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Furious Earthguard - Damaged by a player - Phase 1 (casts Earth Spike)'),
(39595, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3959501, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Furious Earthguard - Linked - Action list: back to phase 0 30 s after the last player hit (ours)'),
(39596, 0, 1, 0, '', 1, 0, 100, 0, 1000, 1000, 3000, 3000, 0, 49, 0, 0, 0, 0, 0, 0, 19, 39595, 8, 0, 0, 0, 0, 0, 0, 'Teeming Waterguard - Out of Combat - Attack closest Furious Earthguard (warring pair)'),
(39596, 0, 2, 3, '', 32, 0, 100, 0, 1, 2147483647, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Teeming Waterguard - Damaged by a player - Phase 1 (casts Splash)'),
(39596, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 80, 3959601, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Teeming Waterguard - Linked - Action list: back to phase 0 30 s after the last player hit (ours)'),
(3959501, 9, 0, 0, '', 0, 0, 100, 0, 30000, 30000, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Furious Earthguard - Action list - 30 s after the last player hit: Phase 0 (spells off, sparring goes on)'),
(3959601, 9, 0, 0, '', 0, 0, 100, 0, 30000, 30000, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Teeming Waterguard - Action list - 30 s after the last player hit: Phase 0 (spells off, sparring goes on)');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 3 AND `SourceEntry` IN (39595, 39596) AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
 `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 3, 39595, 0, 0, 32, 0, 16, 0, 0, 0, 0, '', 'Furious Earthguard - spells only after a player''s hit'),
(22, 3, 39596, 0, 0, 32, 0, 16, 0, 0, 0, 0, '', 'Teeming Waterguard - spells only after a player''s hit');
