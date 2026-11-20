-- Searing Gorge, From Whence He Came 28062: Archduke Calcinder cannot be killed; on pull "The flames of Ragnaros will burn you
-- all."; at half health "Archduke Calcinder is weakened! Banish him now!"; the Consecrated Tripetricine works only on him and only
-- at or below half health: "NOOOOOO! THIS CANNOT BE! I... AM... IMMORTAL...!", the banish bubble, he stops fighting and vanishes
-- 4 s later, and the banish is credited; brought to 1 hp instead, he waits 5 s for the banish, then the next hit brings "Fools! You
-- cannot defeat me! I will only return again..." and he vanishes without credit (back after his respawn, 300 s in Legion).
-- 28062 already completes from the quest log in Legion (Flags 0x8210008).
-- Sourced: the texts (Legion's own rows, BT 50366 / 47654 / 47656 / 47657), the 50 % rule, 1 hp, the vanish, no kill (wiki;
-- Wowhead 2010-11-25 [+31], 2010-12-31 [+12], 2011-01-24 [+8]). Ours (MoP 4b0ab9e7): the aggro moment, 4 s, the 5 s grace,
-- immune and passive after the banish, the phases.
-- Translation: MoP's text groups 0/1/2/3 are Legion's 0/9/1/6; MoP 203 COMBAT_STOP has no Legion action: SET_REACT_STATE 0 with
-- stop-attack (param2 1) plus auto attack and combat movement off; CALL_KILLEDMONSTER credits the loot recipient's group when
-- he is tagged (Legion SmartScript.cpp 1149-1156), so one row replaces MoP's two (a banisher outside the tagging group gets
-- nothing: normal tagging, ours).
-- Legion rows removed: smart_scripts 47462 ids 0-2 (SPELLHIT 88547 at any health -> credit, bubble, despawn 8.5 s: banish at
-- full health worked and a plain kill completed the quest, the objective being his own entry), creature 179217 (static
-- Calcinder Banish Credit 47464 beside him; the item's 88549 still summons one for 60 s). New: his abilities (ids 0-3, TDB 4.4.2 =
-- mop_world, in phase mask 13 so they stop once he is banished; under SmartAI his creature_template_spell list is not cast).
-- Idempotent.

UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=47462;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47462 AND `source_type`=0 AND `id` BETWEEN 0 AND 24;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(47462,0,0,0,'',9,13,100,0,0,8,13600,14500,0,11,11970,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Within 0-8 Range - Cast Fire Nova (TDB)'),
(47462,0,1,0,'',0,13,100,0,8000,9000,22000,26000,0,11,80549,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Archduke Calcinder - In Combat - Cast Gout of Flame (TDB)'),
(47462,0,2,0,'',0,13,100,0,12000,14000,33000,35000,0,11,75068,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Archduke Calcinder - In Combat - Cast Lava Burst (TDB)'),
(47462,0,3,0,'',0,13,100,0,2000,4000,13000,16000,0,11,35377,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Archduke Calcinder - In Combat - Cast Scorch (TDB)'),
(47462,0,4,5,'',25,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - On Reset - Cannot Drop Below 1 HP'),
(47462,0,5,6,'',61,0,100,0,0,0,0,0,0,19,768,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - On Reset - Attackable'),
(47462,0,6,7,'',61,0,100,0,0,0,0,0,0,20,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - On Reset - Auto Attack On'),
(47462,0,7,8,'',61,0,100,0,0,0,0,0,0,21,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - On Reset - Combat Movement On'),
(47462,0,8,0,'',61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - On Reset - Phase 1 (the fight)'),
(47462,0,9,0,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - On Aggro - Say 0 (50366)'),
(47462,0,10,0,'',2,13,100,1,0,50,0,0,0,1,9,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - At 50% - Boss Emote Weakened (47654, once per fight)'),
(47462,0,11,0,'',2,1,100,1,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Below 1% (at the 1 hp floor) - Phase 3 (5 s grace)'),
(47462,0,12,0,'',0,4,100,1,5000,5000,0,0,0,22,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - 5 s at 1 hp - Phase 4'),
(47462,0,13,14,'',8,13,100,0,88547,0,0,0,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Hit by Consecrated Tripetricine - Yell Banished (47656)'),
(47462,0,14,15,'',61,0,100,0,0,0,0,0,0,11,88545,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Banished - Banish Effect'),
(47462,0,15,16,'',61,0,100,0,0,0,0,0,0,18,768,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Banished - Immune'),
(47462,0,16,17,'',61,0,100,0,0,0,0,0,0,8,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Banished - Passive, Stop Attack'),
(47462,0,17,18,'',61,0,100,0,0,0,0,0,0,20,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Banished - Auto Attack Off'),
(47462,0,18,19,'',61,0,100,0,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Banished - Combat Movement Off'),
(47462,0,19,20,'',61,0,100,0,0,0,0,0,0,33,47462,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Archduke Calcinder - Banished - Credit (tagging group, else the banisher)'),
(47462,0,20,21,'',61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Banished - Phase 2'),
(47462,0,21,0,'',61,0,100,0,0,0,0,0,0,41,4000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Banished - Vanish'),
(47462,0,22,23,'',32,8,100,1,1,10000000,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Hit Again at 1 hp - Yell Fools (47657)'),
(47462,0,23,24,'',61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Hit Again at 1 hp - Phase 2'),
(47462,0,24,0,'',61,0,100,0,0,0,0,0,0,41,500,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Archduke Calcinder - Hit Again at 1 hp - Vanish (no credit)');

-- the banish counts only while he is weakened (row 13: SourceGroup = id + 1; ConditionTarget 1 = Calcinder; COMP_TYPE_LOW_EQ 4)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=47462 AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,14,47462,0,0,38,1,50,4,0,0,0,'','Archduke Calcinder - banish only at or below 50% health');
-- the item works only on Calcinder (88547 effect 0, TARGET_UNIT_NEARBY_ENTRY; TYPEID_UNIT 3)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=88547;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,88547,0,0,31,0,3,47462,0,0,0,'','Consecrated Tripetricine - targets Archduke Calcinder only');

DELETE FROM `creature` WHERE `guid`=179217 AND `id`=47464;
