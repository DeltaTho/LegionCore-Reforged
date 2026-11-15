-- Hillsbrad Foothills, Durnholde Keep: D-1000 (D-1000, 28647) changes shape as he loses health: a yeti at 70% (Swipe), a gargoyle
-- at 50% (Gargoyle Strike), a frost wyrm at 25% (Frost Breath), and he enrages at 30%. After an evade he is back in his own form.
-- Legion before this file: no AIName, so the generic AI cast all four spells from the pull in his own form, Enrage every 5-10 s.
-- Sourced: the forms, their order and thresholds (Wowhead npc_49268 comment, 2011; shapeshifting also in comments of 2010 and on
-- 28647 in 2012), the four abilities (Wowhead Abilities tab), Enrage at 30% and the Swipe and Frost Breath repeats (TDB 4.4.2 and
-- 12.1.0). The form models are the sniffed, unspawned templates 51343 (yeti, display 25113), 51344 (gargoyle, 30403) and 51345
-- (frost wyrm, 26594). Ours (as on MoP 965c67e8): morphing rather than changing entry, each ability only in its form, the first
-- timers, Gargoyle Strike every 4-6 s for the comment's "spam".
-- Ours, Legion only: Legion's SmartAI never runs its reset when a creature evades home (SmartAI::EnterEvadeMode leaves the evade
-- state set, JustReachedHome does not call OnReset; only a respawn does), so MoP's one-shot (NOT_REPEATABLE) health events would
-- stay spent and the form would stay after a wipe. The forms are driven by event phases instead: aggro sets phase 1, each health
-- step fires only in the phase before it, evading takes him back to his own model and phase 0. Enrage is cast when he does not
-- have it below 30% (checked every 30 s), so it comes once a fight unless it is dispelled.
-- Event 2 HEALTH_PCT (min %, max %, repeat min/max), 0 UPDATE_IC (first min/max, repeat min/max), 4 AGGRO, 7 EVADE, 61 LINK;
-- action 3 MORPH_TO_ENTRY_OR_MODEL (entry; 0 = own model), 11 CAST (spell, cast flags: 32 AURA_NOT_PRESENT), 22 SET_EVENT_PHASE;
-- targets 1 SELF, 2 VICTIM. Phase masks: 1 = phase 1 (own form, fighting), 2 = yeti, 4 = gargoyle, 8 = frost wyrm.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=49268;
DELETE FROM `smart_scripts` WHERE `entryorguid`=49268 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(49268,0,0,0,'',4,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'D-1000 - On Aggro - Set Event Phase 1'),
(49268,0,1,2,'',2,1,100,0,0,70,0,0,0,3,51343,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'D-1000 - Below 70% Health (Phase 1) - Morph to yeti'),
(49268,0,2,0,'',61,0,100,0,0,0,0,0,0,22,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'D-1000 - Linked - Set Event Phase 2'),
(49268,0,3,4,'',2,2,100,0,0,50,0,0,0,3,51344,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'D-1000 - Below 50% Health (Phase 2) - Morph to gargoyle'),
(49268,0,4,0,'',61,0,100,0,0,0,0,0,0,22,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'D-1000 - Linked - Set Event Phase 3'),
(49268,0,5,6,'',2,4,100,0,0,25,0,0,0,3,51345,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'D-1000 - Below 25% Health (Phase 3) - Morph to frost wyrm'),
(49268,0,6,0,'',61,0,100,0,0,0,0,0,0,22,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'D-1000 - Linked - Set Event Phase 4'),
(49268,0,7,0,'',0,2,100,0,3000,5000,10000,22000,0,11,31279,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'D-1000 - In Combat (Yeti) - Cast Swipe'),
(49268,0,8,0,'',0,4,100,0,1000,2000,4000,6000,0,11,16564,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'D-1000 - In Combat (Gargoyle) - Cast Gargoyle Strike'),
(49268,0,9,0,'',0,8,100,0,2000,4000,20000,24000,0,11,95970,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'D-1000 - In Combat (Frost Wyrm) - Cast Frost Breath'),
(49268,0,10,0,'',2,0,100,0,0,30,30000,30000,0,11,61369,32,0,0,0,0,1,0,0,0,0,0,0,0,0,'D-1000 - Below 30% Health - Cast Enrage (Aura Not Present)'),
(49268,0,11,12,'',7,0,100,0,0,0,0,0,0,3,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'D-1000 - On Evade - Back to own form'),
(49268,0,12,0,'',61,0,100,0,0,0,0,0,0,22,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'D-1000 - Linked - Set Event Phase 0');
