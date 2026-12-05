-- Northern Barrens: Mor'shan Caravan Delivery (29111), Nagala Whipshank's armoured caravan from Dreadmist Camp to the Mor'shan
-- Rampart.
-- Legion before: Nagala's "I'm ready to ride." (menu 12754/0) had no condition, so anybody could summon a Master Caravan Kodo 52314
-- (and its kodo and cart copies) as often as he liked; the kodo appeared on the player (96749 aims at TARGET_DEST_DB and has no
-- spell_target_position row); anybody could board it; at the Mor'shan Rampart the delivery credit 52326 went to the kodo's summoner
-- (OWNER_OR_SUMMONER), not to whoever rode it; the kodo then cast "[PH] Teleport to Undercity" 5000 on itself instead of going
-- away (a no-op: a teleport effect toward map 0 on a creature on map 1; the native eject before it already made the core remove
-- the summoner's guardian kodo 200 ms later and Balgor 2 s later, Unit::_ExitVehicle); a rider who was not the summoner and
-- died on the way left it to drive on alone to the Rampart.
-- Now:
--   * Nagala's option shows, and her SmartAI summon row runs, only with 29111 in the log and incomplete and while no Master Caravan
--     Kodo stands within 40 yd of the player (one choice, one kodo; the "Speak to Nagala" credit 52505 stays on the summon spell
--     96749 itself, so a failed ride can be started again);
--   * the kodo stands at the head of the column Legion's own rows 52207/1-2 lay out (kodo copy at x 264.8, cart copy at x 253.6,
--     11.1 yd apart, facing 6.26: the lead kodo another 11.1 yd ahead, at x 275.9; path 52314 starts 11 yd further east; ours);
--   * only a player on 29111 can board it; Balgor 344311, its accessory, still takes seat 1 (source-18 conditions are checked for
--     the accessory too: Unit::HandleSpellClick);
--   * the delivery credit goes to the kodo's seated players (CALL_KILLEDMONSTER on the vehicle itself credits each seated player,
--     SmartScript.cpp), then the native eject; the core removes the summoner's guardian kodo 200 ms after he leaves the seat, and
--     FORCE_DESPAWN 5 s (the delay Legion's own Chief Caravan Kodo 52209 uses at the same point of ride 3) is only the backstop;
--   * when its rider leaves the seat before the Rampart (death or logout; no caravan seat can be left at will, VehicleHandler.cpp) the
--     kodo stops and cannot be boarded; the summoner's kodo is removed by the core 200 ms later, another rider's fades in 20 s;
--   * the kodo takes no damage (ours: the rider can still be hurt by the Burning Blade wind riders, MoP test sheet Q22).
-- Overwrites Legion's smart_scripts 52314 id 10 (target OWNER_OR_SUMMONER -> the kodo itself, i.e. its riders) and id 12 (CAST
-- 5000 "[PH] Teleport to Undercity" on itself -> despawn in 5 s). Keeps path 52314, Balgor's six lines, the kodo/cart copies, the
-- wind riders 52386 and the eject. Adds smart_scripts 52314 ids 13-16, conditions, spell_target_position 96749.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12754 AND `SourceEntry`=0 AND `ConditionTypeOrReference` IN (9,29);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup` IN (1,2,3) AND `SourceEntry`=52207 AND `SourceId`=0 AND `ConditionTypeOrReference` IN (9,29);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=52314 AND `SourceEntry`=46598;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12754,0,0,0,9,0,29111,0,0,0,0,'','Nagala Whipshank: ride option while Mor''shan Caravan Delivery is incomplete in the log'),
(15,12754,0,0,0,29,0,52314,40,0,1,0,'','Nagala Whipshank: ride option not while a Master Caravan Kodo is within 40 yd'),
(22,1,52207,0,0,9,0,29111,0,0,0,0,'','Nagala Whipshank: summon the Master Caravan Kodo only while Mor''shan Caravan Delivery is incomplete in the log'),
(22,1,52207,0,0,29,0,52314,40,0,1,0,'','Nagala Whipshank: summon the Master Caravan Kodo not while one is within 40 yd of the player'),
(22,2,52207,0,0,9,0,29111,0,0,0,0,'','Nagala Whipshank: kodo copy only while Mor''shan Caravan Delivery is incomplete in the log'),
(22,3,52207,0,0,9,0,29111,0,0,0,0,'','Nagala Whipshank: cart copy only while Mor''shan Caravan Delivery is incomplete in the log'),
(18,52314,46598,0,0,9,0,29111,0,0,0,0,'','Master Caravan Kodo: a player on Mor''shan Caravan Delivery can board it'),
(18,52314,46598,0,1,31,0,3,344311,0,0,0,'','Master Caravan Kodo: or its accessory Balgor Whipshank (seat 1)');

DELETE FROM `spell_target_position` WHERE `id`=96749;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(96749,1,275.876,-2555.14,91.668,6.261);

DELETE FROM `smart_scripts` WHERE `entryorguid`=52314 AND `source_type`=0 AND `id` IN (10,12,13,14,15,16);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(52314,0,10,11,'',40,0,100,0,23,52314,0,0,0,33,52326,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Master Caravan Kodo - On WP 23 - Delivery credit 52326 for its riders'),
(52314,0,12,0,'',61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Master Caravan Kodo - Linked - Despawn in 5 s'),
(52314,0,13,14,'',28,0,100,0,0,0,0,0,0,55,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Master Caravan Kodo - On passenger removed - Stop WP'),
(52314,0,14,15,'',61,0,100,0,0,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Master Caravan Kodo - Linked - Remove spellclick npcflag'),
(52314,0,15,0,'',61,0,100,0,0,0,0,0,0,41,20000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Master Caravan Kodo - Linked - Despawn in 20 s'),
(52314,0,16,0,'',54,0,100,0,0,0,0,0,0,42,0,100,0,0,0,0,1,0,0,0,0,0,0,0,0,'Master Caravan Kodo - On just summoned - Takes no damage');
