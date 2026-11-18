-- Stable masters and pet vendors: "I'd like to heal and revive my battle pets." now heals and revives the player's battle pets
-- at the 60 creatures below. Before, the option took its 10 silver (free on Lio and Serr'ah) and did nothing: Legion has no gossip
-- option type for battle-pet healing (GossipOptionNpc has none; Player::OnGossipSelect's None branch only closes the menu and
-- charges BoxMoney), so the heal comes only from a SmartAI GOSSIP_SELECT row casting Revive Battle Pets 133994 on the invoker,
-- which only part of the NPCs had (Legion's rows on 6749, 9981, 9987, 10050, 10063, 11069, 17485, 17666, 47764, 63014-63086,
-- 80833, 80854, 86056, 10055, and 10061/43766 from 2026_11_19_73). Each creature here gets the same row (ours, Legion's pattern).
-- Option: gossip_menu_option 9821/2 (BroadcastText 64115, BoxMoney 1000, box text 66369) = TDB 4.4.2/12.1.0; 21580/2 as 9821/2;
-- 18905/0 (Lio the Lioness 98725) and 18907/0 (Serr'ah 115287) are free. Unchanged. 133994 (7.3.5 DB2: effect 200
-- HEAL_BATTLEPET_PCT 100 + effect 64 trigger 127841, no hotfix) is the spell Legion's own rows use. The paid check runs before
-- the scripts (NPCHandler.cpp), and the money is taken after the cast, as at the NPCs that already worked.
-- AI: 54 creatures had no AIName and no ScriptName (generic AI) and become SmartAI. None has smart_scripts, -guid rows,
-- spell1-8, PassiveSpells or spellclicks; their creature_template_spell list (Heal Battle Pets 125801, and on Karin 44252,
-- Lonto 44788, Tassia 96507 some aura spells) was only cast in combat by the generic AI (out of combat it casts only self
-- spells with SPELL_ATTR0_CANT_USED_IN_COMBAT 0x10000000; none has it). Under SmartAI they lose those combat casts (cosmetic,
-- Leokk's Insight 221332 +3 % damage on Tassia 96507 the only real one) and the flee for help at 15 %; Risera 27948, Tassia
-- 28690/96507 and Boarmaster Bragh 29948 (CAN_ASSIST) now help players attacked near them, as on retail. No texts are lost:
-- Celidh Aletracker 27010's group-3 timer lines were never played (AddClientVisibility returns at once).
-- 6 were already SmartAI: the row is appended after their own (Anya Maulray 10053 id 0, no rows before;
-- Thomas Partridge 33854 id 8; Liza Galestride 97854, Lio 98725, Serr'ah 115287, Horsemen commander Jerec 126160 id 1).
-- Hadrius Harlowe 28047 (npc_jungle_punch_target, a C++ AI that would ignore SmartAI) is handled in its script.
-- Not changed: Marion Vosel 85965 (menu 66420, npcflag 0, no spawn); menus 17333 and 19102 have the option but no creature.
-- Removes and overwrites no Legion rows except creature_template.AIName '' -> 'SmartAI' on the 54 listed in the UPDATE.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (9977,9983,9984,9989,10045,10046,10056,10062,10085,11104,11117,16185,16764,17896,18244,18250,19368,19476,21517,21518,22468,22469,23392,24066,24905,26597,26721,27010,27065,27068,27150,27183,27194,27385,27948,28690,28790,29250,29658,29740,29906,29948,29959,29967,30039,30304,35291,35344,44252,44354,44788,96507,97862,97874) AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND (`entryorguid`,`id`) IN ((9977,0),(9983,0),(9984,0),(9989,0),(10045,0),(10046,0),(10053,0),(10056,0),(10062,0),(10085,0),(11104,0),(11117,0),(16185,0),(16764,0),(17896,0),(18244,0),(18250,0),(19368,0),(19476,0),(21517,0),(21518,0),(22468,0),(22469,0),(23392,0),(24066,0),(24905,0),(26597,0),(26721,0),(27010,0),(27065,0),(27068,0),(27150,0),(27183,0),(27194,0),(27385,0),(27948,0),(28690,0),(28790,0),(29250,0),(29658,0),(29740,0),(29906,0),(29948,0),(29959,0),(29967,0),(30039,0),(30304,0),(33854,8),(35291,0),(35344,0),(44252,0),(44354,0),(44788,0),(96507,0),(97854,1),(97862,0),(97874,0),(98725,1),(115287,1),(126160,1));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(9977,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Sylista - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(9983,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kelsuwa - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(9984,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ulbrek Firehand - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(9989,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lina Hearthstove - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(10045,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kirk Maxwell - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(10046,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Bethaine Flinthammer - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(10053,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Anya Maulray - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(10056,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Alassin - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(10062,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Steven Black - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(10085,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Jaelysia - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(11104,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Shelgrayn - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(11117,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Awenasa - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(16185,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Anathos - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(16764,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Arthaid - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(17896,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kameel Longstride - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(18244,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Khalan - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(18250,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Joraal - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(19368,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Crinn Pathfinder - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(19476,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lor - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(21517,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ilthuril - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(21518,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Oruhe - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(22468,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ogrin - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(22469,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Fiskal Shadowsong - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(23392,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Skyguard Stable Master - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(24066,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Artie Grizzlehand - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(24905,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Leassian - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(26597,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Toby "Mother Goose" Ironbolt - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(26721,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Halona Stormwhisper - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(27010,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Celidh Aletracker - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(27065,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Breka Wolfsister - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(27068,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Matthew Ackerman - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(27150,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Trapper Shesh - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(27183,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Trapper Tikaani - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(27194,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Trapper Saghani - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(27385,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Ronald Anderson - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(27948,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Risera - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(28690,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Tassia Whisperglen - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(28790,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Fala Softhoof - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(29250,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Tim Street - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(29658,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Chelsea Reese - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(29740,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Craga Ironsting - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(29906,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Heksi - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(29948,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Boarmaster Bragh - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(29959,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Andurg Slatechest - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(29967,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Udoho Icerunner - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(30039,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Asgari - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(30304,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Imhadria - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(33854,0,8,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Thomas Partridge - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(35291,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Moonbell - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(35344,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Bognar Ironfoot - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(44252,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Karin - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(44354,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Grantor - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(44788,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lonto - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(96507,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Tassia Whisperglen - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(97854,0,1,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Liza Galestride - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(97862,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Parek Splitfeather - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(97874,0,0,0,'',62,0,100,0,9821,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Haren Stonepath - On gossip 9821 option 2 - Invoker cast Revive Battle Pets'),
(98725,0,1,0,'',62,0,100,0,18905,0,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Lio the Lioness - On gossip 18905 option 0 - Invoker cast Revive Battle Pets'),
(115287,0,1,0,'',62,0,100,0,18907,0,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Serr''ah - On gossip 18907 option 0 - Invoker cast Revive Battle Pets'),
(126160,0,1,0,'',62,0,100,0,21580,2,0,0,0,85,133994,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Horsemen commander Jerec - On gossip 21580 option 2 - Invoker cast Revive Battle Pets');
