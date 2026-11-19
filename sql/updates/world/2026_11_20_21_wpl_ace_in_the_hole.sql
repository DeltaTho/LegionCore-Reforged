-- Western Plaguelands, Ace in the Hole (27089, Horde): Sylvanas' val'kyr comes with you into Andorhal as a pet with Call to Arms on
-- its bar, raises each Frightened Provincial Minuteman you kill as a Forsaken Trooper, you mobilize them with Call to Arms and they
-- fight beside you; the hunt for Thassarian ends at Lurid's body.
-- Legion before: Sylvanas cast Summon Enthralled Val'kyr 84198 on accept (smart_scripts 44451 row 0), a plain guardian val'kyr 44492
-- that stayed at her feet (a Legion guardian gets no follow until its first evade; 44492's SmartAI has no follow row) and gave no pet
-- bar; a minuteman's death cast (45101 row 0) aimed at any 44492 within 30 yd, so whichever player's val'kyr stood nearest got the
-- raise, and none was ever near; "Hunt Thassarian" (credit 44453) came only from Thassarian's gossip menu 11895, which has no option,
-- on an Alliance NPC (faction 1078, hostile to the Horde). The quest could not be completed.
-- Sourced (5.4.8 and 7.3.5 DB2, unchanged): 84204 Bond of the Val'kyr (dummy aura); 84195 Notify Val'kyr (script effect, castable
-- while dead); 84197 Raise Forsaken (can target the dead; triggers 84196 Kill Credit 45102 on the caster's master); the risen
-- troopers 45058-45061 (84132-84135, one per minuteman model); AreaTrigger 6235 (1345.8, -1282.6, r 25, PhaseID 268) at Lurid's body
-- 45129, the quest's ender. Quest text: "kill these farmers, convert them to Forsaken, and mobilize them ... hunt down this death
-- knight, Thassarian"; Wowhead (2010-2012): "Once you get to the end you will see the mob on the ground dead", "Thassarian is gone".
-- Ours (as MoP c62e6a08 / bc318887): the val'kyr is Combat Training's pet 45080, summoned directly by the bond (scope C's
-- wpl_valkyr.h) in Andorhal (84198's area group 2705; 84149 is Felstone only and a summon created by an area-limited spell is
-- unsummoned outside its area in this core); "Hunt Thassarian" at areatrigger 6235 (at_wpl_lurids_body); the risen trooper waits
-- 2 min for its raiser's Call to Arms; 45058's level scaling as its three siblings'; the Frightened Minutemen 45101's scaling as
-- the battle's Defenders / Deathguards / minutemen 44447 / 44448 / 44944 (35-60, delta 0-1: they had none and stayed 39-40, grey
-- from about level 46).
-- Overwrites smart_scripts 45101 row 0 (target: any 44492 within 30 yd -> the killer); removes smart_scripts 44451 row 0 (84198 on
-- accept: a second, area-bound val'kyr next to the bond's; Sylvanas' row 1 stays until 2026_11_20_22); creature_template ScriptName
-- '' -> 'npc_wpl_forsaken_trooper' on 45058-45061 (no AIName: generic AI before, no spells). Legion's 44492 / 45240 rows stay (dead
-- code once 84198 is no longer cast). Inserts spell_area 84204 for 27089, spell_script_names 84195, areatrigger_scripts 6235,
-- creature_template_scaling 45058 and 45101 (none existed).
DELETE FROM `spell_area` WHERE `spell`=84204 AND `area`=28 AND `quest_start`=27089;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(84204,28,27089,0,0,0,0,0,2,1,10,0);

DELETE FROM `spell_script_names` WHERE `spell_id`=84195 AND `ScriptName`='spell_wpl_notify_valkyr';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(84195,'spell_wpl_notify_valkyr');

UPDATE `creature_template` SET `ScriptName`='npc_wpl_forsaken_trooper' WHERE `entry` IN (45058,45059,45060,45061);
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (45058,45101);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(45058,35,60,0,0,0,NULL),
(45101,35,60,0,1,0,NULL);

DELETE FROM `smart_scripts` WHERE `entryorguid`=44451 AND `source_type`=0 AND `id`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45101 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45101,0,0,0,'',6,0,100,0,0,0,0,0,0,11,84195,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Frightened Provincial Minuteman - On Death - Cast Notify Val''kyr on Killer');

DELETE FROM `areatrigger_scripts` WHERE `entry`=6235;
INSERT INTO `areatrigger_scripts` (`entry`,`ScriptName`) VALUES (6235,'at_wpl_lurids_body');
