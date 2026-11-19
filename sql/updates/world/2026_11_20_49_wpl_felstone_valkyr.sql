-- Western Plaguelands, Felstone Field: the Enthralled Val'kyr of When Death is Not Enough 26937 and Combat Training 26938 raise
-- the plagued laborers and mobilize the Forsaken Troopers.
-- Lands in the same commit as the C++ (wpl_valkyr.h, registered from zone_wpl_felstone_hearthglen.cpp: npc_wpl_enthralled_valkyr,
-- npc_wpl_forsaken_trooper, spell_wpl_bond_of_the_valkyr, spell_wpl_notify_valkyr, spell_wpl_call_to_arms) and after 2026_11_20_44.
-- Before (Legion): 26937 was credited by killing any working Alliance Laborer 44433 (UWOW SmartAI: credit 45089 + a 30 s
-- Forsaken Trooper 45241), the guardian val'kyr 44491 (Lindsay's accept cast of 84016) followed doing nothing; 26938 could not be
-- completed: nothing gave 45090 "Forsaken Trooper mobilized" (no pet 45080, no Call to Arms 84155, no 84177 caster).
-- Sourced (7.3.5 DB2, same as 5.4.8): 84204 Bond of the Val'kyr (dummy aura); 84016 / 84149 Summon Enthralled Val'kyr 44491
-- (SummonProperties 3030, guardian) / 45080 (3032, pet), both area group 2726 = Felstone 199 + the Charred Outpost 5392; 84145
-- Notify Val'kyr (script effect, the laborer's spell); 84143 Raise Forsaken (triggers 84187 Kill Credit 45089 to the master);
-- 84129-84131 Summon FT Felstone 01-03; 84155 Call to Arms (dummy); 84177 Forsaken Trooper (KILL_CREDIT 45090). Quest texts:
-- "Take my enthralled val'kyr with you ... Once they are dead, she will bring them back"; "Use your Enthralled Val'kyr's Call to
-- Arms ability to mobilize 5 Forsaken Troopers"; Wowhead 26938: "Pet bar has the undead face button for Call to Arms".
-- Ours: as MoP 2026_11_10_87 (Bond while either quest is in the log, zone-wide; Call to Arms as the pet's first spell), with
-- Legion's forms: spell_area statuses as TC (10 = complete|incomplete), smart_scripts with Difficulties, the plagued laborer's
-- SmartAI (its creature_template_spell list holds 84145, which the generic AI would cast at random in a fight: AIName SmartAI
-- stops that; Boot Toss 85681 kept on a timer).
-- Removed: Lindsay's accept cast of 84016 (smart_scripts 44466 id 0, her only row): a val'kyr created by the spell is bound to its
-- area group 2726 (unsummoned 2 s after leaving Felstone/the Charred Outpost) and would be a second val'kyr next to the one the bond
-- aura calls on the same accept (Legion's summon slots do not evict). The bond aura (84204, applied by the accept) calls her.
-- Kept from Legion: 44491's creature_template_movement, 44433's credit rows (out of a 26937 player's sight since 2026_11_20_44).
-- Legion rows changed: creature_template 44491/45080 ScriptName '' -> npc_wpl_enthralled_valkyr, 45080 spell1 0 -> 84155,
-- 45085/45048-45050 ScriptName '' -> npc_wpl_forsaken_trooper, 45047 AIName '' -> SmartAI; smart_scripts 44466 id 0 removed.
-- Ported-From: MoP 5.4.8 cebc46ef "Scripts/WesternPlaguelands: Give the Horde its val'kyr on Felstone Field"
DELETE FROM `spell_area` WHERE `spell`=84204 AND `area`=28 AND `quest_start` IN (26937,26938);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(84204,28,26937,0,0,0,0,0,2,1,10,0),
(84204,28,26938,0,0,0,0,0,2,1,10,0);
DELETE FROM `spell_script_names` WHERE `spell_id` IN (84204,84145,84155);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(84204,'spell_wpl_bond_of_the_valkyr'),
(84145,'spell_wpl_notify_valkyr'),
(84155,'spell_wpl_call_to_arms');
DELETE FROM `smart_scripts` WHERE `entryorguid`=44466 AND `source_type`=0 AND `id`=0 AND `event_type`=19 AND `action_param1`=84016;
UPDATE `creature_template` SET `ScriptName`='npc_wpl_enthralled_valkyr' WHERE `entry` IN (44491,45080);
UPDATE `creature_template` SET `spell1`=84155 WHERE `entry`=45080;
UPDATE `creature_template` SET `ScriptName`='npc_wpl_forsaken_trooper' WHERE `entry` IN (45085,45048,45049,45050);
DELETE FROM `creature_template_movement` WHERE `CreatureId`=45080;
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`,`Random`,`InteractionPauseTimer`) VALUES
(45080,1,1,2,0,0,NULL);
UPDATE `creature_template` SET `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=45047;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45047 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45047,0,0,0,'',0,0,100,0,5000,9000,15000,20000,0,11,85681,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Alliance Laborer (plagued) - In Combat - Cast Boot Toss'),
(45047,0,1,0,'',6,0,100,0,0,0,0,0,0,11,84145,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Alliance Laborer (plagued) - On Death - Cast Notify Val''kyr on Killer');
