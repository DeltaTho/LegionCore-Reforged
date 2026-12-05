-- Northern Barrens: Got Wood? (13628) - Kadrak's reins, the click on the parked Brutusk and the ride to the Warsong Labor Camp.
-- Legion before: Kadrak's option (10411/0) read "lumbuer" with no BroadcastText and Kadrak said nothing; the parked Brutusk
-- 33374's click (62885) had no conditions: anyone, without the quest or the reins, could ride; 33386's SmartAI credited
-- every player within 10 yd of point 14 (PLAYER_DISTANCE target), not only the rider; a mounted clicker was refused.
-- Now: the option text is BT 33514 and Kadrak answers BT 33515 to that player; the click needs 13628 in the log and the
-- reins (CONDITION_SOURCE_TYPE_SPELL_CLICK_EVENT 18, SourceGroup = clicker npc, SourceEntry = spell); 33386 runs
-- npc_nb_brutusk_got_wood (zone_northern_barrens_s3.cpp), which drives Legion's own path 33386 (waypoints table, kept),
-- credits only the seated player at point 14, adds the sourced ambush beat (BT 33537 / 33521 / 33522) and lets him off at
-- the camp.
-- Removed / overwritten Legion rows (reason):
--   smart_scripts (33386,0,0) JUST_SUMMONED -> WP_START 33386 and (33386,0,1) MOVEMENTINFORM 14 -> CALL_KILLEDMONSTER 33374 on
--     PLAYER_DISTANCE 10: replaced by the C++ ride (same path, same point, the credit scoped to the rider); AIName -> ''.
--   gossip_menu_option (10411,0) OptionText typo and OptionBroadcastTextID 0 -> 33514; its conditions (item 45051 negative,
--     13628 taken) and Kadrak's SmartAI rows 0-1 (add the reins, close) are kept.
--   creature_template 8582 / 33374 / 33386 / 34101 ScriptName '' -> the scripts below (8582 keeps AIName SmartAI: npc_nb_kadrak
--     derives from SmartAI and runs Legion's rows).
-- Kept: npc_spellclick_spells (33374,62885,1,0,1), waypoints 33386 points 1-15, 34101's two dormant smart_scripts rows (AIName
-- stays '').

UPDATE `creature_template` SET `ScriptName`='npc_nb_kadrak' WHERE `entry`=8582;
UPDATE `creature_template` SET `ScriptName`='npc_nb_brutusk_parked' WHERE `entry`=33374;
UPDATE `creature_template` SET `ScriptName`='npc_nb_brutusk_got_wood', `AIName`='' WHERE `entry`=33386;
UPDATE `creature_template` SET `ScriptName`='npc_nb_morshan_actor' WHERE `entry`=34101;

DELETE FROM `smart_scripts` WHERE `entryorguid`=33386 AND `source_type`=0 AND `id` IN (0,1);

UPDATE `gossip_menu_option` SET `OptionText`='Truun is in need of lumber from the Warsong Camp. I need to use Brutusk to haul it.', `OptionBroadcastTextID`=33514
WHERE `MenuID`=10411 AND `OptionID`=0;

-- Click on the parked Brutusk: 13628 taken (QUESTTAKEN 9 = incomplete) and the reins (ITEM 2, count 1, bags only)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=18 AND `SourceGroup`=33374 AND `SourceEntry`=62885;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,33374,62885,0,0,9,0,13628,0,0,0,0,'','Brutusk - Ride Brutusk only with Got Wood? taken'),
(18,33374,62885,0,0,2,0,45051,1,0,0,0,'','Brutusk - Ride Brutusk only with Kadrak''s Reins');

-- Lines (BroadcastText; every line goes to the one player through TalkToPlayer)
DELETE FROM `creature_text` WHERE `CreatureID`=8582 AND `GroupID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=33386 AND `GroupID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=34101 AND `GroupID` IN (0,1);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(8582,0,0,'Very well, $c. But be careful, Brutusk can be very... spirited.',12,0,100,0,0,0,33515,0,0,0,'Kadrak - gives the reins'),
(33386,0,0,'Brutusk roars as he leaps into the ambush!',16,0,100,0,0,0,33537,0,0,0,'Brutusk - leaps into the ambush'),
(34101,0,0,'Kill the Kodo and capture the rider!',14,0,100,0,0,0,33521,0,0,0,'Ashenvale Skirmisher - Got Wood? ambush'),
(34101,1,0,'Do not let it pass!',14,0,100,0,0,0,33522,0,0,0,'Ashenvale Skirmisher - Got Wood? ambush');
