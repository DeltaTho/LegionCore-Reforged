-- Western Plaguelands, Araj the Summoner (26925 Horde / 27164 Alliance): Araj casts his Frostbolts and Frost Nova, raises Stickbone
-- Berserkers every 50-65 s, and leaves Araj's Phylactery (the shard) only when he dies.
-- Legion before: Araj 1852 had AIName SmartAI and no smart_scripts rows, so he cast nothing (a SmartAI creature ignores its
-- creature_template_spell list 9672/75062/83701/18661); a static Araj's Phylactery 177241 (guid 40266, 120 s) stood by his spot, so
-- its shard (questItem2 17114, loot 14285 97.75 %) could be looted without killing him.
-- Sourced: the TDBs' SmartAI (4.4.2 / 12.1.0: Frostbolt 9672 3.4-4.7 s with combat move, Frost Nova 75062 within 8 yd every 15-25 s,
-- Summon Berserkers 83701 after 18-23 s and every 50-65 s, Araj's Phylactery 18661 on death); 18661 SUMMON_OBJECT 177241 for 300 s
-- (7.3.5 DB2, unchanged); 83701 is a bare dummy (Wowhead: "server-side script"); Wowhead 27164 "After you kill him, wait for 5-10
-- seconds for the phylactery to spawn", "killing him three times ... I had 3 phylacteries to choose from", "When you fight Araj he/she
-- will summon skeletons periodically"; a retail video (MoP user). MoP bf635982 + c609e95f.
-- Ours (as MoP): 83701 firing 82875 three times (no source gives the batch size), a cap of 6 standing berserkers, the berserkers
-- joining his fight, outliving him and despawning when he evades: npc_wpl_araj_the_summoner (C++, dossier event brief).
-- Overwrites creature_template 1852 AIName 'SmartAI' -> '' and ScriptName '' -> 'npc_wpl_araj_the_summoner'. Removes gameobject 40266
-- (177241; no event or pool rows). Legion's respawn (120 s) is already the TDBs'.
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_wpl_araj_the_summoner' WHERE `entry` = 1852;
DELETE FROM `gameobject` WHERE `guid` = 40266 AND `id` = 177241;
