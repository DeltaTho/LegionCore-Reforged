-- Ongo'longo's Revenge (26367 Horde, 26515 Alliance): Ongo'longo can't be killed; brought down to his last hit point he yells,
-- smashes his attacker away, the objective "Ongo'longo Enraged" completes, and he is gone two seconds later (back after his
-- respawn time). He yells when the fight starts.
-- Legion before: no AIName, no ScriptName, no texts; the spellclick row 42815/46598 adds the spell-click npcflag, so the AI selector
-- gave him NullCreatureAI: he stood and took the beating without fighting back, and players had to kill him for the credit.
-- Sourced: objective 266899 is kill credit 42815 ("Ongo'longo Enraged"); Wowhead comments (2010-2013): "bring him down to 1HP (it
-- won't drop any lower) and you'll get credit", "hit him till he breaks free and runs off"; his yells, broadcast 42750 "PUNY TROLLS
-- NOT STOP ONGOLONGO!" and 42749 "NO MORE! ONGOLONGO GO HOME!" (hotfixes_legion broadcast_text); spell 79875 Ongolongo Smash!
-- (knockback, same in 7.3.5). Ours (MoP 4d18ea20): which yell goes where, the break (a 1 HP floor holds him; the health event 0-1 %
-- fires below 2 %, the percent being truncated), the smash on the victim, the exit (stops fighting, immune to players, despawn 2 s), the
-- reset re-arming the 1 HP floor.
-- Translated for Legion: MoP's COMBAT_STOP (MoP action 203; Legion 203 is SET_KD) becomes SET_REACT_STATE 4 (REACT_ATTACK_OFF: CreatureAI::UpdateVictim
-- returns false, so he selects no victim and swings no more) with stopAttack (AttackStop), plus IMMUNE_TO_PC and the despawn; REACT_PASSIVE
-- alone kept his victim and he hit his attacker for ~7 s, unseen for the last 5 (SmartAI's despawn hides at 2 s, removes 5 s later).
-- MoP's two CALL_KILLEDMONSTER rows (self, threat list) are one: Legion's handler gives the credit to the loot
-- recipient's group, or to the threat list's players when nobody tapped him.
-- Kept: Legion's faction 7 (TDB 14 would make him aggro on players walking past his chains) and its creature_template_spell list
-- (unused by SmartAI, as it was unused by NullCreatureAI before); Legion's spellclick row (2026_11_19_27 was not ported).
-- Overwrites Legion's creature_template 42815 AIName ('' -> SmartAI); adds smart_scripts and creature_text (Legion had none).
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=42815;

DELETE FROM `creature_text` WHERE `CreatureID`=42815;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(42815,0,0,'PUNY TROLLS NOT STOP ONGOLONGO!',14,0,100,0,0,0,42750,0,0,0,'Ongo''longo - On Aggro'),
(42815,1,0,'NO MORE! ONGOLONGO GO HOME!',14,0,100,0,0,0,42749,0,0,0,'Ongo''longo - Breaks free');

DELETE FROM `smart_scripts` WHERE `entryorguid`=42815 AND `source_type`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42815,0,0,1,'',25,0,100,0,0,0,0,0,0,42,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ongo''longo - On Reset - Set Invincibility 1 HP'),
(42815,0,1,2,'',61,0,100,0,0,0,0,0,0,8,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ongo''longo - Linked - Set React Aggressive'),
(42815,0,2,0,'',61,0,100,0,0,0,0,0,0,19,256,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ongo''longo - Linked - Remove Flag Immune To Players'),
(42815,0,3,0,'',4,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ongo''longo - On Aggro - Say Line 0'),
(42815,0,4,5,'',2,0,100,1,0,1,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ongo''longo - Below 2% Health (0-1 truncated) - Say Line 1 (No Repeat)'),
(42815,0,5,6,'',61,0,100,0,0,0,0,0,0,11,79875,2,0,0,0,0,2,0,0,0,0,0,0,0,0,'Ongo''longo - Linked - Cast ''Ongolongo Smash!'' on Victim'),
(42815,0,6,7,'',61,0,100,0,0,0,0,0,0,33,42815,0,0,0,0,0,24,0,0,0,0,0,0,0,0,'Ongo''longo - Linked - Quest Credit ''Ongo''longo Enraged'' (tapper group, else threat list)'),
(42815,0,7,8,'',61,0,100,0,0,0,0,0,0,8,4,1,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ongo''longo - Linked - Set React Attack Off, Stop Attacking'),
(42815,0,8,9,'',61,0,100,0,0,0,0,0,0,18,256,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ongo''longo - Linked - Set Flag Immune To Players'),
(42815,0,9,0,'',61,0,100,0,0,0,0,0,0,41,2000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Ongo''longo - Linked - Despawn In 2 s');
