-- Western Plaguelands, The Endless Flow (26922 Horde / 27161 Alliance): the burning bone pile on the ground floor of each Andorhal
-- tower (Scourge Bone Animus Bunny 44360) keeps raising Stickbone Berserkers while a player is near, up to 15, and a Hand Grenade on
-- it destroys it: the players around get the credit, the berserkers near it die with it, and it is back after 15 seconds.
-- Legion before: 10 static Stickbone Berserkers 44329 (guids 239970-239979, 300 s respawn, 7 wandering 3 yd) at the two towers, so
-- each player's five berserker kills competed for ten mobs on five-minute respawns; the pile's SmartAI (rows 0-1: on Hand Grenade
-- 83108 hit, kill credit 44360 to the thrower and Shadowflame State 82880 on itself) gave the thrower his credit, but raised nothing
-- and killed nothing; the pile stood for good with a 120 s respawn time.
-- Sourced: 7.3.5 DB2 82875 Summon Stickbone Berserker: Missile (triggers 82861: summon 44329, SummonProperties 64, 40 s), 83109 The
-- Endless Flow: Kill Credit (effect 0 KILL_CREDIT2 44360, effect 1 INSTAKILL, both TARGET_UNIT_DEST_AREA_ENTRY: with no conditions
-- Legion selects every unit in range, players included, so the conditions below are required); neither TDB spawns a static
-- Stickbone Berserker (Legion's ten are the summons caught by a sniff); Wowhead 26922/27161: "they respawn immediately after you
-- kill them", "about 1 every second until there are 15 or 20 there", "Any skellies hitting you when you do that die with it", "The
-- respawn on the bone pile is about 15 seconds". MoP 55436d5f.
-- Ours (as MoP): the cap of 15, the 40 yd player range, the 40 s timer counting only out of combat, idle berserkers going with
-- their pile, the 83109 conditions. Kept from Legion: the pile's two SmartAI rows (the C++ AI derives from SmartAI and calls them).
-- Overwrites creature_template 44360 ScriptName '' -> 'npc_wpl_scourge_bone_animus' (AIName stays SmartAI), creature 137546/137652
-- spawntimesecs 120 -> 15. Removes creature 239970-239979 (44329; no addon, formation, pool or event rows). Inserts the two 83109
-- conditions (none existed).
UPDATE `creature_template` SET `ScriptName` = 'npc_wpl_scourge_bone_animus' WHERE `entry` = 44360;
UPDATE `creature` SET `spawntimesecs` = 15 WHERE `id` = 44360 AND `guid` IN (137546,137652);
DELETE FROM `creature` WHERE `id` = 44329 AND `guid` BETWEEN 239970 AND 239979;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 83109 AND `SourceGroup` IN (1,2);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,83109,0,0,32,0,16,0,0,0,0,'','The Endless Flow: Kill Credit - credit only players'),
(13,2,83109,0,0,31,0,3,44329,0,0,0,'','The Endless Flow: Kill Credit - kill only Stickbone Berserkers');
