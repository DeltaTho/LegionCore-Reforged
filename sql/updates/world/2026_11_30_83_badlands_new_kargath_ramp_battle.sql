-- New Kargath: on the ramp below the town seven New Kargath Grunts fight the Darkflight dragonspawn that face them; players and
-- the vikings' companions can still kill either side, and the Grunts still attack Alliance players who come near (no PvP flag).
-- Legion (read 2026-11-22): the 12 Grunts 47073 and the Darkflight 46917 / 46918 stand on TDB 12.1.0's spots (0.0 yd), idle,
--   seven Grunts 3.3-3.7 yd from a dragonspawn, the two facing each other (123968 -> 123969, 123971 -> 123972, 123988 -> 123989,
--   123990 -> 123989, 124012 -> 124014, 124017 -> 124019, 124018 -> 124019). They never fight: FactionTemplate 83 (group 4,
--   enemies 2) and 16 (group 8, enemies 1) are neutral to each other both ways (7.3.5 DB2), and nothing starts a fight.
--   Legion's template addons record the battle: Curse of Agony 18266 on every Grunt and Sunder Armor 11971 on every Flameblade
--   and Shadowspeaker - the debuffs each side casts on the other, caught on the spawns by the 7.x sniff (neither TDB has a
--   template aura for the three entries).
-- Sourced: comments "watch out for the New Kargath grunts, they're fighting with the Darkflight on the ramp ... will attack you
--   ... won't make you pvp" (27830 evidence, 2011-05-27), "the grunts originally fighting the dragons in front of Gorn are the
--   only ones who will aggro on the dragons trying to invade" (2011-11-02); wiki "New Kargath Grunts are fending off the
--   dragonspawn"; the TDB / Legion pairs above; Legion's sniffed debuff auras (7.x).
-- Ours (mechanics, as MoP's 2026_11_20_37, rebuilt on Legion's guids): the five partner dragonspawn take FactionTemplate 2296
--   (faction 14, group 8, enemies 7: hostile to the Grunts' 83 and to every player, friendly to the Darkflight's 16) on RESET,
--   which Legion runs at spawn (SmartAI::InitializeAI), after a respawn (after RestoreFaction) and after every evade; each Grunt
--   attacks its own partner by spawn guid every 3 s out of combat (target CREATURE_GUID: 123968 -> 123969, 123971 -> 123972,
--   123988 and 123990 -> 123989, 124012 -> 124014, 124017 and 124018 -> 124019). A dead partner is refused by Unit::Attack, so
--   the Grunt idles until it respawns. Not a nearest-creature search: Legion measures that range edge to edge (both combat
--   reaches added), so even 4 yd reaches 7 yd and would pick the unpaired, neutral Shadowspeaker 124016 (4.4 yd from 124017)
--   while 124019 is dead - an attack/evade loop. A guid script replaces the entry
--   script (SmartScript::GetScript), so each guid script repeats its entry's TDB rows (2026_11_30_80). The template auras go:
--   the fight now puts the debuffs on, and as spawn auras they cursed every Grunt and sundered every dragonspawn in the zone.
--   With 2296 the partners are hostile to every Horde NPC; within 45 yd there is none but the Grunts and Gorn 1068 (faction 29:
--   2296 is hostile to him, but he is IMMUNE_TO_NPC, unit_flags 512, and level 57, so the partners' aggro radius on him is the
--   5 yd minimum at 24-29 yd), so no guard joins.
-- Endless fight: ScriptName npc_badlands_kargath_sparring on the three entries (zone_badlands_new_kargath.cpp, a SmartAI with
--   wpl_sparring.h's cap): a creature nobody plays never brings one of them below 85 % health; damage from players, their pets,
--   guardians and summons (the Vikings section's companions) is not touched, so 27830 / 27895 still credit. Template-wide (Legion
--   has no per-spawn ScriptName): the other Grunts and dragonspawn are capped against NPCs too, which changes nothing for them.
-- Enums by name, same numbers in Legion: events UPDATE_IC 0, UPDATE_OOC 1, HEALTH_PCT 2, RESET 25; actions SET_FACTION 2, CAST 11,
--   ATTACK_START 49; targets SELF 1, VICTIM 2, HOSTILE_LAST_AGGRO 4, CREATURE_GUID 10 (guid, entry).
-- Needs 2026_11_30_80 (AIName SmartAI on 47073 / 46917 / 46918).
-- Legion rows overwritten: creature_template.ScriptName '' -> 'npc_badlands_kargath_sparring' on 47073, 46917, 46918 (AIName
--   SmartAI from 2026_11_30_80 stays; the script is a SmartAI, so their rows keep running); creature_template_addon 47073 auras
--   '18266', 46917 and 46918 auras '11971' -> NULL. No guid
--   smart_scripts row of these spawns exists (the DELETE keeps the file idempotent).
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (-123968,-123971,-123988,-123990,-124012,-124017,-124018,-123969,-123972,-123989,-124014,-124019);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(-123968,0,0,0,'',1,0,100,0,1000,1000,3000,3000,0,49,0,0,0,0,0,0,10,123969,46917,0,0,0,0,0,0,'New Kargath Grunt - Out of Combat - Attack its Darkflight Flameblade (sniffed battle pair)'),
(-123968,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Sunder Armor'),
(-123968,0,2,0,'',2,0,100,1,0,40,0,0,0,11,82836,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Blood Fury at 40% HP'),
(-123971,0,0,0,'',1,0,100,0,1000,1000,3000,3000,0,49,0,0,0,0,0,0,10,123972,46918,0,0,0,0,0,0,'New Kargath Grunt - Out of Combat - Attack its Darkflight Shadowspeaker (sniffed battle pair)'),
(-123971,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Sunder Armor'),
(-123971,0,2,0,'',2,0,100,1,0,40,0,0,0,11,82836,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Blood Fury at 40% HP'),
(-123988,0,0,0,'',1,0,100,0,1000,1000,3000,3000,0,49,0,0,0,0,0,0,10,123989,46918,0,0,0,0,0,0,'New Kargath Grunt - Out of Combat - Attack its Darkflight Shadowspeaker (sniffed battle pair)'),
(-123988,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Sunder Armor'),
(-123988,0,2,0,'',2,0,100,1,0,40,0,0,0,11,82836,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Blood Fury at 40% HP'),
(-123990,0,0,0,'',1,0,100,0,1000,1000,3000,3000,0,49,0,0,0,0,0,0,10,123989,46918,0,0,0,0,0,0,'New Kargath Grunt - Out of Combat - Attack its Darkflight Shadowspeaker (sniffed battle pair)'),
(-123990,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Sunder Armor'),
(-123990,0,2,0,'',2,0,100,1,0,40,0,0,0,11,82836,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Blood Fury at 40% HP'),
(-124012,0,0,0,'',1,0,100,0,1000,1000,3000,3000,0,49,0,0,0,0,0,0,10,124014,46918,0,0,0,0,0,0,'New Kargath Grunt - Out of Combat - Attack its Darkflight Shadowspeaker (sniffed battle pair)'),
(-124012,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Sunder Armor'),
(-124012,0,2,0,'',2,0,100,1,0,40,0,0,0,11,82836,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Blood Fury at 40% HP'),
(-124017,0,0,0,'',1,0,100,0,1000,1000,3000,3000,0,49,0,0,0,0,0,0,10,124019,46918,0,0,0,0,0,0,'New Kargath Grunt - Out of Combat - Attack its Darkflight Shadowspeaker (sniffed battle pair)'),
(-124017,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Sunder Armor'),
(-124017,0,2,0,'',2,0,100,1,0,40,0,0,0,11,82836,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Blood Fury at 40% HP'),
(-124018,0,0,0,'',1,0,100,0,1000,1000,3000,3000,0,49,0,0,0,0,0,0,10,124019,46918,0,0,0,0,0,0,'New Kargath Grunt - Out of Combat - Attack its Darkflight Shadowspeaker (sniffed battle pair)'),
(-124018,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Sunder Armor'),
(-124018,0,2,0,'',2,0,100,1,0,40,0,0,0,11,82836,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'New Kargath Grunt - Cast Blood Fury at 40% HP'),
(-123969,0,0,0,'',2,0,100,1,0,30,0,0,0,11,8599,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Darkflight Flameblade - Cast Enrage at 30% HP'),
(-123969,0,1,0,'',0,0,100,0,4000,5000,18000,24000,0,11,38793,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Darkflight Flameblade - Cast Flameblade'),
(-123969,0,2,0,'',25,0,100,0,0,0,0,0,0,2,2296,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Darkflight Flameblade - On Reset - Set faction 2296 (fights the New Kargath Grunt)'),
(-123972,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - Cast Shadow Bolt'),
(-123972,0,1,0,'',0,0,100,0,8000,8000,17000,20000,0,11,18266,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - Cast Curse of Agony'),
(-123972,0,2,0,'',25,0,100,0,0,0,0,0,0,2,2296,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - On Reset - Set faction 2296 (fights the New Kargath Grunt)'),
(-123989,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - Cast Shadow Bolt'),
(-123989,0,1,0,'',0,0,100,0,8000,8000,17000,20000,0,11,18266,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - Cast Curse of Agony'),
(-123989,0,2,0,'',25,0,100,0,0,0,0,0,0,2,2296,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - On Reset - Set faction 2296 (fights the New Kargath Grunts)'),
(-124014,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - Cast Shadow Bolt'),
(-124014,0,1,0,'',0,0,100,0,8000,8000,17000,20000,0,11,18266,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - Cast Curse of Agony'),
(-124014,0,2,0,'',25,0,100,0,0,0,0,0,0,2,2296,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - On Reset - Set faction 2296 (fights the New Kargath Grunt)'),
(-124019,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,9613,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - Cast Shadow Bolt'),
(-124019,0,1,0,'',0,0,100,0,8000,8000,17000,20000,0,11,18266,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - Cast Curse of Agony'),
(-124019,0,2,0,'',25,0,100,0,0,0,0,0,0,2,2296,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Darkflight Shadowspeaker - On Reset - Set faction 2296 (fights the New Kargath Grunts)');
UPDATE `creature_template_addon` SET `auras`=NULL WHERE `entry`=47073 AND `auras`='18266';
UPDATE `creature_template_addon` SET `auras`=NULL WHERE `entry` IN (46917,46918) AND `auras`='11971';
UPDATE `creature_template` SET `ScriptName`='npc_badlands_kargath_sparring' WHERE `entry` IN (47073,46917,46918) AND `ScriptName` IN ('','npc_badlands_kargath_sparring');
