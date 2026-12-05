-- Northern Barrens: Mor'shan Caravan Pick-Up (29109), Rocco Whipshank's caravan ride from the Crossroads to Dreadmist Camp.
-- Legion before: Rocco's "I'm ready. Let's go!" (menu 52220/0) had no condition, so anybody, with or without the quest, could
-- summon a Chief Caravan Kodo 52209 and a pack kodo and cart, as often as he liked; the kodo appeared on the player, not at the
-- head of the waiting column (96566 aims at TARGET_DEST_DB and has no spell_target_position row: Spell.cpp falls back to the
-- caster); anybody could board it; a rider who died on the way left the kodo to drive on alone to Dreadmist Camp and play the
-- Burning Blade ambush for nobody.
-- Now:
--   * Rocco's option shows, and his SmartAI summon row runs, only with 29109 in the log and incomplete and while the player does
--     not carry Calling the Caravan 101668 (the 35 s aura the summon spell 96566 itself puts on him, effect 2), so one choice
--     brings one kodo; the copies of the pack kodo and cart (ids 1-2) need the quest too;
--   * the kodo stands at the head of the column, where Legion's own SmartAI row 52220/0 names the spot (-377.4, -2680.2, facing
--     6.04; the pack kodo and cart copies wait 13 and 24 yd behind it on the same line, path 52209 starts 4 yd ahead);
--   * only a player on 29109 can board it; Balgor 344310, the kodo's accessory, still takes seat 0 (the source-18 conditions are
--     checked for the accessory as well: Unit::HandleSpellClick, so his entry is allowed in an else-group);
--   * when its rider leaves the seat before the camp (death, logout; seat 5549 has no exit) the kodo stops, cannot be boarded and
--     goes without the ambush: the summoner's guardian kodo is removed by the core 200 ms later (Unit::_ExitVehicle), another
--     rider's fades in 20 s; at the camp the native eject ends the ride and the core removes the kodo 200 ms later (the native
--     5 s despawn is the backstop);
--   * the kodo takes no damage (MoP bef3865ac / aca3010f1: nobody attacks on this road; ours: the mechanism).
-- Kept (native): path 52209, Balgor's seven lines on the way, the arrival credit 96795 (KILL_CREDIT2 52303 on passenger 1, the
-- rider's seat: already rider-scoped), the eject, the Burning Blade ambush (52227, 52274-52276) and the pack kodo / cart copies.
-- Adds rows only: smart_scripts 52209 ids 20-23, conditions, spell_target_position 96566. Removes nothing of Legion's.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=52220 AND `SourceEntry`=0 AND `ConditionTypeOrReference` IN (1,9);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup` IN (1,2,3) AND `SourceEntry`=52220 AND `SourceId`=0 AND `ConditionTypeOrReference` IN (1,9);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=52209 AND `SourceEntry`=46598;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,52220,0,0,0,9,0,29109,0,0,0,0,'','Rocco Whipshank: ride option while Mor''shan Caravan Pick-Up is incomplete in the log'),
(15,52220,0,0,0,1,0,101668,0,0,1,0,'','Rocco Whipshank: ride option not while Calling the Caravan is on the player'),
(22,1,52220,0,0,9,0,29109,0,0,0,0,'','Rocco Whipshank: summon the Chief Caravan Kodo only while Mor''shan Caravan Pick-Up is incomplete in the log'),
(22,1,52220,0,0,1,0,101668,0,0,1,0,'','Rocco Whipshank: summon the Chief Caravan Kodo not while Calling the Caravan is on the player'),
(22,2,52220,0,0,9,0,29109,0,0,0,0,'','Rocco Whipshank: pack kodo copy only while Mor''shan Caravan Pick-Up is incomplete in the log'),
(22,3,52220,0,0,9,0,29109,0,0,0,0,'','Rocco Whipshank: cart copy only while Mor''shan Caravan Pick-Up is incomplete in the log'),
(18,52209,46598,0,0,9,0,29109,0,0,0,0,'','Chief Caravan Kodo: a player on Mor''shan Caravan Pick-Up can board it'),
(18,52209,46598,0,1,31,0,3,344310,0,0,0,'','Chief Caravan Kodo: or its accessory Balgor Whipshank (seat 0)');

DELETE FROM `spell_target_position` WHERE `id`=96566;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(96566,1,-377.362,-2680.23,95.717,6.0427);

DELETE FROM `smart_scripts` WHERE `entryorguid`=52209 AND `source_type`=0 AND `id` IN (20,21,22,23);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52209,0,20,21,'',28,0,100,0,0,0,0,0,0,55,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Chief Caravan Kodo - On passenger removed - Stop WP'),
(52209,0,21,22,'',61,0,100,0,0,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Chief Caravan Kodo - Linked - Remove spellclick npcflag'),
(52209,0,22,0,'',61,0,100,0,0,0,0,0,0,41,20000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Chief Caravan Kodo - Linked - Despawn in 20 s'),
(52209,0,23,0,'',54,0,100,0,0,0,0,0,0,42,0,100,0,0,0,0,1,0,0,0,0,0,0,0,0,'Chief Caravan Kodo - On just summoned - Takes no damage');
