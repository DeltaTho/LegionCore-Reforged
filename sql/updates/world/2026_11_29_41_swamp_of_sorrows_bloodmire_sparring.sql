-- Swamp of Sorrows, the Bloodmire and Stonard: the battles go on without end, NPC blows stop at 85 % health, and the battle
-- mounts and their riders stay together.
--
-- What was wrong in Legion: the Bloodmire's fighters (and the assault's invaders and defenders) fight each other to the death
-- and lie about until their respawn; the kodos and steeds run NullCreatureAI (their npc_spellclick row adds the spellclick
-- flag, CreatureAISelector.cpp:54) and die to the footmen and warriors without a swing; four kodos and three steeds wander
-- 7 yd while their wardrummer / cleric stands as a static spawn at seat height (Legion's kodos and steeds have VehicleId 0:
-- the riders are statics), so the rider floats in the air; a player sees a click cursor on these hostile mounts that does
-- nothing (46598 on a non-vehicle).
--
-- Sourced: Stonard Warriors fight Marshtide Footmen (27821, 27852), Stonard Ogres fight the Marshtide Knights (27795, 27854:
-- "our knights are well-matched against the brutes"), the defenders and invaders fight in Stonard (27849, 27857).
-- Ours: the cap and its value. Legion has no creature_sparring_template; the Western Plaguelands port's npc_wpl_andorhal_sparring
-- (wpl_sparring.h: a SmartAI whose DamageTaken clamps damage from creatures nobody plays at 85 % of the victim's health;
-- player, pet and summon damage is untouched, and Legion credits a kill with any player damage) is reused here (MoP: 80 %).
-- The script makes these creatures SmartAI, which ignores creature_template_spell: each entry's Legion list is rebuilt as
-- smart_scripts rows below (spells unchanged; events and timers from MoP's ability rows: the footman's Shield Bash
-- interrupts a casting victim, the cleric's Power Word: Shield once below 55 %), so no ability is lost. Mounts and riders keep
-- their sniffed spots: no combat movement (they swing at what stands beside them), and the seven wandering mounts stand still.
-- The click cursor goes (add_npc_flag 0); the spellclick and accessory rows stay (the accessory loader needs the spellclick
-- row, ObjectMgr.cpp:3239).
-- Overwrites creature_template_addon 46765 auras '70628' -> '' (the feign-death aura that kept the ogres lying passive).
-- Overwrites creature_template AIName '' -> 'SmartAI', ScriptName '' -> 'npc_wpl_andorhal_sparring' on the ten entries
-- (none had an AI, script or smart_scripts rows); npc_spellclick_spells add_npc_flag 1 -> 0 on 46748 / 46840; creature
-- MovementType 1 -> 0, spawndist 7 -> 0 on Legion spawns 88254, 88226, 88259, 88233 (kodos) and 88175, 88113, 88219 (steeds),
-- keyed on entry and movement (no guid).

UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='npc_wpl_andorhal_sparring' WHERE `entry` IN
 (46164,46166,46765,46414,46869,46870,46748,46749,46840,46841);

DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (46164,46166,46765,46414,46869,46870,46748,46749,46840,46841);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(46164,0,0,0,'',0,0,100,0,2000,4500,12000,20000,0,11,11976,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Marshtide Footman - In Combat - Cast Strike'),
(46164,0,1,0,'',13,0,100,0,20000,30000,0,0,0,11,11972,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Marshtide Footman - Victim Casting - Cast Shield Bash'),
(46166,0,0,0,'',4,0,100,0,0,0,0,0,0,11,22120,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Stonard Warrior - On Aggro - Cast Charge'),
(46166,0,1,0,'',0,0,100,0,5000,5000,13000,17500,0,11,11977,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Stonard Warrior - In Combat - Cast Rend'),
(46765,0,0,0,'',0,0,100,0,8000,8000,22000,28000,0,11,4955,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stonard Ogre - In Combat - Cast Fist of Stone'),
(46414,0,0,0,'',4,0,100,0,0,0,0,0,0,20,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Marshtide Knight - On Aggro - Allow Melee (the knight has no spells)'),
(46869,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Marshtide Invader - In Combat - Cast Cleave'),
(46869,0,1,0,'',0,0,100,0,9000,12000,22000,27000,0,11,38770,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Marshtide Invader - In Combat - Cast Mortal Wound'),
(46870,0,0,0,'',0,0,100,0,5000,8000,12000,13000,0,11,15496,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Stonard Defender - In Combat - Cast Cleave'),
(46870,0,1,0,'',0,0,100,0,7000,10000,14000,18000,0,11,79877,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Stonard Defender - In Combat - Cast Bloodthirst'),
(46870,0,2,0,'',2,0,100,0,0,40,22000,25000,0,11,79878,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stonard Defender - Below 40% Health - Cast Bloodthirst'),
(46748,0,0,0,'',25,0,100,0,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stonard Kodo Beast - On Reset - No Combat Movement (rider stands on it)'),
(46840,0,0,0,'',25,0,100,0,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Marshtide Steed - On Reset - No Combat Movement (rider stands on it)'),
(46749,0,0,0,'',25,0,100,0,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stonard Wardrummer - On Reset - No Combat Movement (seated on its kodo)'),
(46749,0,1,0,'',0,0,100,0,5000,8000,27000,32000,0,11,81219,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Stonard Wardrummer - In Combat - Cast Battle Shout'),
(46841,0,0,0,'',25,0,100,0,0,0,0,0,0,21,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Marshtide Cleric - On Reset - No Combat Movement (seated on its steed)'),
(46841,0,1,0,'',0,0,100,0,0,0,3400,4700,0,11,9734,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Marshtide Cleric - In Combat - Cast Holy Smite'),
(46841,0,2,0,'',2,0,100,1,0,55,0,0,0,11,11974,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Marshtide Cleric - Below 55% Health - Cast Power Word: Shield (once)'),
(46841,0,3,0,'',14,0,100,0,850,40,15000,18000,0,11,11642,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Marshtide Cleric - Friendly Missing Health - Cast Heal');

-- The Stonard Ogres stand up and fight: Legion's creature_template_addon 46765 carried aura 70628 Permanent Feign Death
-- (spell_creature_permanent_feign_death, spell_generic.cpp:773-781: dead look, stun, REACT_PASSIVE), so every ogre lay as a
-- corpse and never fought the knights or the player. Neither TDB nor MoP has that aura on 46765; the sources have live ogres
-- ("our knights are well-matched against the brutes", 27795). The row's other fields (bytes2 1) stay.
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=46765 AND `auras`='70628';

-- No click cursor on the hostile mounts (they are no vehicles in Legion; the click could only fail)
UPDATE `npc_spellclick_spells` SET `add_npc_flag`=0 WHERE `npc_entry` IN (46748,46840) AND `spell_id`=46598;

-- The mounts whose rider is a static spawn at seat height stand still
-- (Legion's spawns 88254, 88226, 88259, 88233 (kodos) and 88175, 88113, 88219 (steeds): the only random-movement spawns of the two
-- entries, all in the Bloodmire)
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `map`=0 AND `zoneId`=8 AND `id` IN (46748,46840) AND `MovementType`=1;
