-- Burning Steppes, The Kodocaller's Horn 28252 / 28435: some Blackrock War Kodos 48111 turn on the horn-blower and submit at half
-- health; the called ones walk back to camp.
--
-- Before (Legion smart_scripts 48111 ids 0-2): every horned kodo wandered 15 yd at random, gave the credit and despawned 10 s
-- later; none ever turned hostile, though the quest says so ("Use this horn near a kodo ... If a kodo turns hostile, fight it until
-- it submits"; "Sometimes the kodos get a little feisty"; 28435 [+13]; 28252 [+1] "only 2 of 7 attacked"). The horn (89477,
-- TARGET_UNIT_DEST_AREA_ENTRY 15 yd) had no target condition, so it put its 2-minute aura on every unit in reach.
-- Now (from mop_world's kodo SmartAI with MoP 1eb904c6's evade rows, translated): horned -> the player is stored; one of two action
-- lists at random: called (credit, walk to the camp, despawn after 5 s) or feisty (faction 14, cannot drop below 1 hp, attacks the
-- horn-blower, event phase 1); in phase 1 at 50 % it stops fighting (passive + stop attack; MoP's COMBAT_STOP 203 is SET_KD in
-- Legion), gives the credit, turns friendly and walks to camp. A feisty kodo that evades (player flew off) gets its template
-- faction (40) back and loses the 1 hp floor (28252 [+15] Landon + reply); a submitting kodo loses the floor too (SmartAI keeps
-- mInvincibilityHpLevel across a respawn: it is zeroed only in its constructor, SmartAI.cpp:73). The evade restore runs only in
-- event phase 1 (feisty, still fighting): a submitted kodo (phase 2, friendly) that leaves combat before its despawn keeps its
-- faction 35 and does not turn Blackrock again (SmartAI processes the EVADE event before its Reset sets phase 0). Kodo Stomp 6266 in combat (its creature_template_spell
-- row, ignored under SmartAI; = TDB). One horn call per kodo per 2 minutes (ours, MoP's).
-- Removed: Legion's smart_scripts 48111 ids 0-2 (random move, credit, despawn), replaced by the rows below. The credit is
-- CALL_KILLEDMONSTER to the stored horn-blower; SmartAI gives it to the kodo's loot recipient and his group first
-- (SmartScript.cpp:1149-1156), so a feisty kodo another player tapped credits that player instead.
-- Ours: the 50/50 split, the camp point (-8131.9, -1895.8, 133.2), the phase gating.
-- Legion-only (Burning Steppes port, scope B); mop_world rows as the model.

DELETE FROM `smart_scripts` WHERE `entryorguid`=48111 AND `source_type`=0 AND `id` BETWEEN 0 AND 12;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (4811101,4811102) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48111,0,0,1,'',8,0,100,0,89477,0,120000,120000,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Blackrock War Kodo - On Spellhit Horn of the Callers - Store Target List'),
(48111,0,1,0,'',61,0,100,0,0,0,0,0,0,87,4811101,4811102,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Linked - Call Random Timed Action List (called / feisty)'),
(48111,0,2,3,'',2,1,100,1,0,50,0,0,0,8,0,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Between 0-50% Health (feisty) - Set Passive and Stop Attack'),
(48111,0,3,4,'',61,0,100,0,0,0,0,0,0,33,48112,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Blackrock War Kodo - Linked - Quest Credit to Stored Player'),
(48111,0,4,5,'',61,0,100,0,0,0,0,0,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Linked - Set Faction 35'),
(48111,0,5,6,'',61,0,100,0,0,0,0,0,0,69,0,0,0,0,0,0,8,0,0,0,0,-8131.9,-1895.8,133.2,0,'Blackrock War Kodo - Linked - Move To Camp'),
(48111,0,6,11,'',61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Linked - Despawn in 5 s'),
(48111,0,7,0,'',9,0,100,0,0,8,15000,25000,0,11,6266,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Within 0-8 yd - Cast Kodo Stomp'),
(48111,0,8,9,'',7,1,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - On Evade - Restore Template Faction'),
(48111,0,9,10,'',61,0,100,0,0,0,0,0,0,42,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Linked - Clear Invincibility HP Level'),
(48111,0,10,0,'',61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Linked - Set Event Phase 0 (not feisty)'),
(48111,0,11,12,'',61,0,100,0,0,0,0,0,0,42,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Linked - Clear Invincibility HP Level (submitted)'),
(48111,0,12,0,'',61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Linked - Set Event Phase 2 (submitted: no evade restore)'),
(4811101,9,0,0,'',0,0,100,0,0,0,0,0,0,33,48112,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Blackrock War Kodo - Called - Quest Credit to Stored Player'),
(4811101,9,1,0,'',0,0,100,0,0,0,0,0,0,69,0,0,0,0,0,0,8,0,0,0,0,-8131.9,-1895.8,133.2,0,'Blackrock War Kodo - Called - Move To Camp'),
(4811101,9,2,0,'',0,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Called - Despawn in 5 s'),
(4811102,9,0,0,'',0,0,100,0,0,0,0,0,0,2,14,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Feisty - Set Faction 14'),
(4811102,9,1,0,'',0,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Feisty - Cannot Drop Below 1 HP'),
(4811102,9,2,0,'',0,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Blackrock War Kodo - Feisty - Set Event Phase 1'),
(4811102,9,3,0,'',0,0,100,0,0,0,0,0,0,49,0,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Blackrock War Kodo - Feisty - Attack the Stored Player');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=89477;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,89477,0,0,31,0,3,48111,0,0,0,'','Horn of the Callers - Blackrock War Kodo only');
