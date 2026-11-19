-- Eastern Plaguelands: the paladin followers of What I Do Best 27371, A Boyhood Dream 27463, The Trial of the Crypt 27464,
-- The Noxious Glade 27465 and Ix'lar the Underlord 27487. DATA HALF of spell_epl_follower_summon / spell_epl_follower_aura /
-- npc_epl_caravan_follower (zone_eastern_plaguelands_caravan.cpp).
--
--  * Before (Legion): nothing cast the summons (no spell_area, no SourceSpellID, no script) and the follower templates had no
--    AI: Tarenar and Gidwin never came along.
--  * Sourced: who comes when (the quests' texts and comments, the spells' 7.3.5 AreaGroups 2736 [5446], 2750 [2268, 2270],
--    2756 [2271, 5463], the pairs by their models: MoP caravan 6.0); the combat lines (broadcast 50399-50407, frFR from the
--    client data); "He doesn't regen health" (27371, Wowhead 2010-12-27).
--  * Ours (MoP's, user-tested): the windows (the quest in the log, incomplete or complete, in the spells' areas).
--  * Not ported: MoP's SPELL_ATTR0_CU_DONT_SAVE_AURA_TO_DB rows and its login clean-up (Legion never saves an aura of a spell
--    with spell_area rows, Aura::CanBeSaved).
--  * Kept from Legion: 45677 / 45678 template auras (8258 Devotion / 79976 Retribution, as the comments describe them).
--  * Removed Legion rows: creature_text 45445 group 4 (its one line, 50400, back in group 1 with its two siblings).

DELETE FROM `spell_area` WHERE `spell` IN (84902,85217,85218,85402,85404,85405) AND `area` IN (5446,2268,2270,2271,5463);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(84902,5446,27371,0,0,0,0,2,1,10,0),   -- Tarenar 45445, What I Do Best in the log, Death's Step / Marris Stead
(85218,2268,27463,0,0,0,0,2,1,10,0),   -- Gidwin 45677, A Boyhood Dream (Light's Hope)
(85217,2268,27463,0,0,0,0,2,1,10,0),   -- Tarenar 45678
(85218,2270,27463,0,0,0,0,2,1,10,0),
(85217,2270,27463,0,0,0,0,2,1,10,0),
(85218,2268,27464,0,0,0,0,2,1,10,0),   -- the same pair for The Trial of the Crypt (scope E)
(85217,2268,27464,0,0,0,0,2,1,10,0),
(85218,2270,27464,0,0,0,0,2,1,10,0),
(85217,2270,27464,0,0,0,0,2,1,10,0),
(85404,2268,27465,0,0,0,0,2,1,10,0),   -- Gidwin 45793 / Tarenar 45792 (tabard), The Noxious Glade (scope E)
(85402,2268,27465,0,0,0,0,2,1,10,0),
(85404,2270,27465,0,0,0,0,2,1,10,0),
(85402,2270,27465,0,0,0,0,2,1,10,0),
(85405,2271,27487,0,0,0,0,2,1,10,0),   -- Tarenar 45794, Ix'lar the Underlord (scope C), Eastwall / Ix'lar's Domain
(85405,5463,27487,0,0,0,0,2,1,10,0);

UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_epl_caravan_follower' WHERE `entry` IN (45445,45677,45678,45792,45793,45794);
UPDATE `creature_template` SET `RegenHealth`=0 WHERE `entry`=45445;

DELETE FROM `spell_script_names` WHERE `spell_id` IN (84902,85217,85218,85402,85404,85405) AND `ScriptName` IN ('spell_epl_follower_summon','spell_epl_follower_aura');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(84902,'spell_epl_follower_summon'),(84902,'spell_epl_follower_aura'),
(85217,'spell_epl_follower_summon'),(85217,'spell_epl_follower_aura'),
(85218,'spell_epl_follower_summon'),(85218,'spell_epl_follower_aura'),
(85402,'spell_epl_follower_summon'),(85402,'spell_epl_follower_aura'),
(85404,'spell_epl_follower_summon'),(85404,'spell_epl_follower_aura'),
(85405,'spell_epl_follower_summon'),(85405,'spell_epl_follower_aura');

DELETE FROM `creature_text` WHERE `CreatureID` IN (45445,45677,45793);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(45445,0,0,'Take that! Taste the Light!',12,0,100,0,0,0,50399,0,0,0,'Tarenar Sunstrike (27371 follower) - in combat'),
(45445,0,1,'Ahhhhh ha ha haa!',12,0,100,0,0,0,50401,0,0,0,'Tarenar Sunstrike (27371 follower) - in combat'),
(45445,1,0,'Wow. Is it just me, or did that one die really fast?',12,0,100,0,0,0,50400,0,0,0,'Tarenar Sunstrike (27371 follower) - on a kill'),
(45677,0,0,'Did you see that, Tarenar?',12,0,100,0,0,0,50403,0,0,0,'Gidwin Goldbraids (27463/27464 follower) - in combat'),
(45677,0,1,'Ka-boom!',12,0,100,0,0,0,50404,0,0,0,'Gidwin Goldbraids (27463/27464 follower) - in combat'),
(45677,0,2,'Can we slow down just a bit?',12,0,100,0,0,0,50406,0,0,0,'Gidwin Goldbraids (27463/27464 follower) - in combat'),
(45677,0,3,'I can''t believe we''re actually fighting for the Crusade!',12,0,100,0,0,0,50407,0,0,0,'Gidwin Goldbraids (27463/27464 follower) - in combat'),
(45793,0,0,'Did you see that, Tarenar?',12,0,100,0,0,0,50403,0,0,0,'Gidwin Goldbraids (27465 follower) - in combat'),
(45793,0,1,'Ka-boom!',12,0,100,0,0,0,50404,0,0,0,'Gidwin Goldbraids (27465 follower) - in combat'),
(45793,0,2,'Can we slow down just a bit?',12,0,100,0,0,0,50406,0,0,0,'Gidwin Goldbraids (27465 follower) - in combat'),
(45793,0,3,'I can''t believe we''re actually fighting for the Crusade!',12,0,100,0,0,0,50407,0,0,0,'Gidwin Goldbraids (27465 follower) - in combat');
