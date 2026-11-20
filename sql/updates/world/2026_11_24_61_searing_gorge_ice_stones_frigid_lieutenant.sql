-- Searing Gorge, Midsummer Fire Festival (Striking Back 11952): the Frigid Lieutenant comes when a player with the quest lays
-- a hand on one of the three Ice Stones at Firewatch Ridge; outside the festival the stones are gone.
-- Legion: a static Frigid Lieutenant 26214 (388038) stands at Firewatch Ridge for the whole festival (game event 1); Ice Stones
-- 188145 (56260) and 188147 (56259) stand there all year (no game_event_gameobject row), 188146 is not spawned. The three
-- templates have no AIName, so the stones' "Lay your hand on the Ice Stone." option (menus 9266-9268, shown to everyone: no
-- condition) does nothing; Legion's two rows on 188145 never load (no AIName) and key menu 9272, which is 188150's (Silithus).
-- Sourced: TDB 4.4.2 smart_scripts 188145-188147 (+ action lists 18814500/600/700) and conditions 15/9266-9268: on option 0 the
-- stone closes the gossip and summons the Lieutenant for 120 s (TEMPSUMMON_TIMED_DESPAWN) at its own point; the option shows
-- only with 11952 in the log or complete (quest state mask 10 -> QUESTTAKEN 9 or QUEST_COMPLETE 28). No static Lieutenant in
-- either TDB. MoP 5d93b3d8 did the same; the stones' positions are MoP's (mop_world 214331-214333, event 1), Legion's two
-- stand on the same spots.
-- Adapted for Legion: SMART_ACTION_FORCE_DESPAWN does nothing for a gameobject here (SmartScript.cpp:1300-1310, IsSmart() is
-- creature-only), so the TDB's "stone despawns" step is replaced by a 120 s cooldown on the gossip event (RecalcTimer leaves the
-- event inactive until it runs out, SmartScript.cpp:3750-3757, 3956-3964): one Lieutenant per stone at a time. The summon and
-- close-gossip rows follow Legion's own pattern on the other zones' stones (188137, 188138, 188148: event 62 -> 12 with a link
-- to 72). Ours: the cooldown in place of the despawn.
-- Legion rows removed or overwritten:
-- - creature 388038 (static Lieutenant) and its game_event_creature row (event 1): replaced by the stones' summons.
-- - smart_scripts 188145 source 1 ids 0-1 (menu 9272, never loaded): replaced by the per-stone rows below.
-- - gameobject_template.AIName '' -> SmartGameObjectAI on 188145-188147.
-- New: gameobject 25945201 (188146 on MoP's spot), game_event_gameobject (1, 56259/56260/25945201), conditions 15/9266-9268,
-- conditions 22/1/188146-188147; a third row per stone closes the gossip when the summon row is held back (cooldown or condition).
DELETE FROM `game_event_creature` WHERE `guid`=388038 AND `eventEntry`=1;
DELETE FROM `creature` WHERE `guid`=388038 AND `id`=26214;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI' WHERE `entry` IN (188145,188146,188147) AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (188145,188146,188147) AND `source_type`=1 AND `id` IN (0,1,2);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(188145,1,0,1,'',62,0,100,0,9266,0,120000,120000,0,12,26214,3,120000,0,0,0,8,0,0,0,0,-6631.12,-661.678,234.804,0.5,'Ice Stone - On Gossip Option 0 Selected - Summon Frigid Lieutenant (120 s; once per 120 s)'),
(188145,1,1,0,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ice Stone - Linked - Close Gossip'),
(188145,1,2,0,'',62,0,100,0,9266,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ice Stone - On Gossip Option 0 Selected - Close Gossip (also while the summon waits on its cooldown or condition)'),
(188146,1,0,1,'',62,0,100,0,9267,0,120000,120000,0,12,26214,3,120000,0,0,0,8,0,0,0,0,-6607.44,-648.12,235.142,3.40001,'Ice Stone - On Gossip Option 0 Selected - Summon Frigid Lieutenant (120 s; once per 120 s)'),
(188146,1,1,0,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ice Stone - Linked - Close Gossip'),
(188146,1,2,0,'',62,0,100,0,9267,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ice Stone - On Gossip Option 0 Selected - Close Gossip (also while the summon waits on its cooldown or condition)'),
(188147,1,0,1,'',62,0,100,0,9268,0,120000,120000,0,12,26214,3,120000,0,0,0,8,0,0,0,0,-6620.22,-631.247,234.566,4.944,'Ice Stone - On Gossip Option 0 Selected - Summon Frigid Lieutenant (120 s; once per 120 s)'),
(188147,1,1,0,'',61,0,100,0,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ice Stone - Linked - Close Gossip'),
(188147,1,2,0,'',62,0,100,0,9268,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ice Stone - On Gossip Option 0 Selected - Close Gossip (also while the summon waits on its cooldown or condition)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (9266,9267,9268) AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,9266,0,0,0,9,0,11952,0,0,0,0,'','Ice Stone - option only with Striking Back (Searing Gorge) in the log'),
(15,9266,0,0,1,28,0,11952,0,0,0,0,'','Ice Stone - or complete'),
(15,9267,0,0,0,9,0,11952,0,0,0,0,'','Ice Stone - option only with Striking Back (Searing Gorge) in the log'),
(15,9267,0,0,1,28,0,11952,0,0,0,0,'','Ice Stone - or complete'),
(15,9268,0,0,0,9,0,11952,0,0,0,0,'','Ice Stone - option only with Striking Back (Searing Gorge) in the log'),
(15,9268,0,0,1,28,0,11952,0,0,0,0,'','Ice Stone - or complete');
-- Legion's own condition on the summon row of 188145 (22/1/188145: no Frigid Lieutenant within 50 yd of the player, the
-- pattern of every other Ice Stone, 188137/188138/188148) stays; the same row is added for 188146 and 188147 (ours), so no
-- stone summons while a Lieutenant is near the player, whoever summoned it.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry` IN (188146,188147) AND `SourceId`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,188146,1,0,29,0,26214,50,0,1,0,'','Ice Stone - summon only if no Frigid Lieutenant within 50 yd'),
(22,1,188147,1,0,29,0,26214,50,0,1,0,'','Ice Stone - summon only if no Frigid Lieutenant within 50 yd');
DELETE FROM `gameobject` WHERE `guid`=25945201;
INSERT INTO `gameobject` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`position_x`,`position_y`,`position_z`,`orientation`,`rotation0`,`rotation1`,`rotation2`,`rotation3`,`spawntimesecs`,`animprogress`,`state`) VALUES
(25945201,188146,0,51,1442,1,1,'',-6649.22,-682.236,234.316,3.38594,0,0,-0.992546,0.12187,300,255,1);
DELETE FROM `game_event_gameobject` WHERE `guid` IN (56259,56260,25945201);
INSERT INTO `game_event_gameobject` (`eventEntry`,`guid`) VALUES (1,56259),(1,56260),(1,25945201);
