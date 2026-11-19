-- Eastern Plaguelands: the zone's undead, cultists, gargoyles, plaguehounds, rares and the east's trolls, Wretched, nerubians
-- and swine fight with their abilities on the sniffed timers.
-- East (scope C's hand-off H1, same state): Scourge Guard 8527, Gangled Golem 8544, Mossflayer Scout 8560 / Shadowhunter 8561 /
-- Cannibal 8562, Wretched Woodsman 8563 / Ranger 8564 / Pathstrider 8565, Borelgore 11896, Plagued Swine 16117 (SmartAI, no rows),
-- Duskwing 11897 (only Legion's flare row id 0, kept: the kit is appended from id 1), Nerubian Sycophant 45743 (generic AI).
-- Zone-wide (verified, tmp\H\h_hostile.tsv; 25 entries besides the east's 12 above): 17 have AIName SmartAI and no
-- smart_scripts row, so they cast nothing (Scourge Warder 8525, Dark Caster 8526, Scourge Champion 8529, Putrid Shrieker 8535, Torn Screamer 8540, Hate
-- Shrieker 8541, Stitched Horror 8543, Dark Adept 8546, Death Cultist 8547, Shadowmage 8550, Necromancer 8553, Plaguehound
-- 8597, the rares Hed'mush 10821, Zul'Brin 10823, Gish 10825, Darkscythe 10826, Unliving Mossflayer 11291); Putrid Gargoyle
-- 8534's one row casts Putrid Bile with target NONE in combat (no invoker: never cast); the other seven have no AIName and run
-- the generic AI, which casts their creature_template_spell list from the pull at any health (Foremen 1843 / 1844, Interloper
-- 8537, Unseen Servant 8538, Baron Bloodbane 10819, Mossflayer Zombie 11290, Death's Step Putrifier 45443).
-- Sourced: TDB 12.1.0 smart_scripts (identical in 4.4.2) for every entry but Baron Bloodbane 10819, ids renumbered from 0. MoP's
-- kits (mop_world) differ for most entries (its PR imports used other timers and sets); where the play-tested MoP kit and
-- Legion's own spell list agree, MoP's rows are taken instead: 10819 (MoP 6d8f6c15: Demon Armor, Pummel, Shadow Shock, Strike
-- = Legion's list 13787 / 16583 / 12057 + Pummel 12555), 8538's Stealth on reset and call for help at 40% (mop_world ids 0 / 2;
-- its "calls for help" emote is not ported: no Legion creature_text for 8538, BroadcastText 2481 not in 7.3.5), 8553's
-- Shadowform out of combat (mop_world id 0). The Wretched's MoP aggro / evade stand-state rows are not ported (they lift aura
-- 96007, which Legion's Wretched do not wear). Enums checked against
-- Legion's SmartScriptMgr.h (events 0/1/2/4/6/7/9/11/13/25, actions 11/25/39, targets 0/1/2/4/5/7, cast flags 2/32/64 mean the
-- same; RESPAWN params 0 = no condition). Every spell exists in 7.3.5 (tmp\H\spell-diff-48.md: 21 differ, 19 in base points only;
-- Wither Touch 4974's second effect lowers a rating instead of a stat, Hex 17172's transform has a misc B: both still work); every self-targeted spell is an aura or an area spell around the caster.
-- Kept from Legion's spell lists, which the TDB rows don't cast: 8541 Deafening Screech 3589 (MoP's timer), 10825 Petrifying
-- Gaze 86581 (timer ours), 45443 Taste of Blood 213738 / The Maw Must Feed 215377 as death casts on the
-- killer (the Mossflayers' 215377 death casts were dropped: no source mentions them) (port-traps 5,
-- Arathi: event 6, target 7, flags 34).
-- Not here: 45744 Ix'lar (scope C 2026_11_21_40), 12261 (no spawn in the zone), Borelgore's Animate Bones 90769 (Legion's list;
-- no timer source; his Virulent Poison Proc 16428 is on his guid addon in scope C's 2026_11_21_41), 8519-8522 (scope B, Lake Mereldar), 8530-8532 (scope G and 2026_11_22_49), 11288 / 11620 (scope D, Darrowshire),
-- 31095 / 31096 / 31098 (2026_11_22_44), Garginox 45681 (2026_11_22_46), Blighthound 45453 (scope D, 2026_11_21_64),
-- Overstuffed Golem 45851 and Plaguewood Reanimator 45897 (scope G: 2026_11_22_21 keeps 45851's generic AI, 2026_11_22_24 gives 45897
-- its row).
-- Ours: Shadowmage 8550 and Hed'mush 10821 recast Shadowform / Disease Cloud on evade (an evade strips their auras and RESPAWN
-- does not run again; the TDB's own pattern for 8551 / 45443's Shadow Aura). Not fixed: Foreman Marcrid's call for help shows
-- no emote (Legion's CALL_FOR_HELP has no emote parameter); Death Cultist 8547 keeps its Blackfathom Channeling in combat (as the
-- TDB row; no source for stopping it).
-- Legion rows replaced: smart_scripts 8534 id 0 (never fires, reason above). Overwritten: creature_template.AIName '' ->
-- SmartAI on 1843, 1844, 8537, 8538, 10819, 11290, 45443, 45743 (replaces the generic AI, see above); the other 29 entries are
-- already SmartAI (no-op).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `ScriptName`='' AND `entry` IN (1843,1844,8525,8526,8529,8534,8535,8537,8538,8540,8541,8543,8546,8547,8550,8553,8597,10819,10821,10823,10825,10826,11290,11291,45443,8527,8544,8560,8561,8562,8563,8564,8565,11896,11897,16117,45743);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND ((`entryorguid`=1843 AND `id` IN (0,1,2)) OR (`entryorguid`=1844 AND `id` IN (0,1,2,3)) OR (`entryorguid`=8525 AND `id` IN (0,1)) OR (`entryorguid`=8526 AND `id` IN (0,1)) OR (`entryorguid`=8529 AND `id` IN (0)) OR (`entryorguid`=8534 AND `id` IN (0)) OR (`entryorguid`=8535 AND `id` IN (0,1)) OR (`entryorguid`=8537 AND `id` IN (0)) OR (`entryorguid`=8538 AND `id` IN (0,1,2,3)) OR (`entryorguid`=8540 AND `id` IN (0)) OR (`entryorguid`=8541 AND `id` IN (0,1,2)) OR (`entryorguid`=8543 AND `id` IN (0)) OR (`entryorguid`=8546 AND `id` IN (0,1,2)) OR (`entryorguid`=8547 AND `id` IN (0,1)) OR (`entryorguid`=8550 AND `id` IN (0,1,2,3)) OR (`entryorguid`=8553 AND `id` IN (0,1,2)) OR (`entryorguid`=8597 AND `id` IN (0)) OR (`entryorguid`=10819 AND `id` IN (0,1,2,3)) OR (`entryorguid`=10821 AND `id` IN (0,1,2,3)) OR (`entryorguid`=10823 AND `id` IN (0,1,2,3)) OR (`entryorguid`=10825 AND `id` IN (0,1,2,3)) OR (`entryorguid`=10826 AND `id` IN (0,1,2,3,4)) OR (`entryorguid`=11290 AND `id` IN (0)) OR (`entryorguid`=11291 AND `id` IN (0,1)) OR (`entryorguid`=45443 AND `id` IN (0,1,2,3,4)) OR (`entryorguid`=8527 AND `id` IN (0,1)) OR (`entryorguid`=8544 AND `id` IN (0)) OR (`entryorguid`=8560 AND `id` IN (0)) OR (`entryorguid`=8561 AND `id` IN (0,1)) OR (`entryorguid`=8562 AND `id` IN (0,1)) OR (`entryorguid`=8563 AND `id` IN (0,1)) OR (`entryorguid`=8564 AND `id` IN (0,1,2)) OR (`entryorguid`=8565 AND `id` IN (0)) OR (`entryorguid`=11896 AND `id` IN (0,1)) OR (`entryorguid`=11897 AND `id` IN (1,2)) OR (`entryorguid`=16117 AND `id` IN (0)) OR (`entryorguid`=45743 AND `id` IN (0)));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1843,0,0,0,'',9,0,100,0,0,5,9000,14000,0,11,15618,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Foreman Jerris - Within 0-5 Range - Cast Snap Kick'),
(1843,0,1,0,'',0,0,100,0,8000,12000,15000,20000,0,11,3391,2,0,0,0,0,2,0,0,0,0,0,0,0,0,'Foreman Jerris - In Combat - Cast Thrash'),
(1843,0,2,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Foreman Jerris - Between 0-15% Health - Flee For Assist (No Repeat)'),
(1844,0,0,0,'',9,0,100,0,0,5,5000,8000,0,11,11976,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Foreman Marcrid - Within 0-5 Range - Cast Strike'),
(1844,0,1,0,'',9,0,100,0,0,5,9000,12000,0,11,15284,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Foreman Marcrid - Within 0-5 Range - Cast Cleave'),
(1844,0,2,0,'',2,0,100,1,0,20,0,0,0,39,40,1,0,0,0,0,0,0,0,0,0,0,0,0,0,'Foreman Marcrid - Between 0-20% Health - Call For Help (No Repeat)'),
(1844,0,3,0,'',0,0,100,0,4000,10000,17000,20000,0,11,16583,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Foreman Marcrid - Cast Shadow Shock'),
(8525,0,0,0,'',0,0,100,0,5000,8000,30000,35000,0,11,12040,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Scourge Warder - Cast Shadow Shield'),
(8525,0,1,0,'',2,0,100,0,0,40,8000,12000,0,11,12169,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Scourge Warder - Cast Shield Block at 40% HP'),
(8526,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,20825,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Caster - Cast Shadow Bolt'),
(8526,0,1,0,'',0,0,100,0,8000,8000,17000,19000,0,11,11639,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Caster - Cast Shadow Word: Pain'),
(8529,0,0,0,'',9,0,100,0,0,5,12000,17000,0,11,13737,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scourge Champion - Cast Mortal Strike on Close'),
(8534,0,0,0,'',25,0,100,0,0,0,0,0,0,11,16574,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Putrid Gargoyle - On Reset - Cast ''Putrid Bile'''),
(8535,0,0,0,'',0,0,100,0,7000,9000,14000,19000,0,11,16573,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Putrid Shrieker - Cast Putrid Bile'),
(8535,0,1,0,'',13,0,100,0,5000,8000,0,0,0,11,8281,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Putrid Shrieker - Cast Sonic Burst on Player Spell Cast'),
(8537,0,0,0,'',9,0,100,0,0,8,15000,25000,0,11,11975,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Interloper - Cast Arcane Explosion on Close'),
(8538,0,0,0,'',0,0,100,0,8000,8000,12000,14000,0,11,38240,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Unseen Servant - Cast Chilling Touch'),
(8538,0,1,0,'',0,0,100,0,3000,5000,20000,27000,0,11,18267,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Unseen Servant - Cast Curse of Weakness'),
(8538,0,2,0,'',2,0,100,1,0,40,0,0,0,39,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Unseen Servant - Between 0-40% Health - Call For Help (No Repeat) (MoP)'),
(8538,0,3,0,'',25,0,100,0,0,0,0,0,0,11,30831,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Unseen Servant - On Reset - Cast ''Stealth'' (MoP)'),
(8540,0,0,0,'',0,0,100,0,5000,8000,18000,20000,0,11,5884,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Torn Screamer - Cast Banshee Curse'),
(8541,0,0,0,'',0,0,100,0,5000,8000,18000,20000,0,11,5884,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Hate Shrieker - Cast Banshee Curse'),
(8541,0,1,0,'',9,0,100,0,0,5,25000,25000,0,11,6605,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hate Shrieker - Cast Terrifying Screech on Close'),
(8541,0,2,0,'',0,0,100,0,7000,9000,12000,15000,0,11,3589,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Hate Shrieker - In Combat - Cast ''Deafening Screech'' (Legion''s spell list; MoP''s timer)'),
(8543,0,0,0,'',9,0,100,0,0,10,17000,25000,0,11,14099,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Stitched Horror - Cast Mighty Blow on Close'),
(8546,0,0,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Dark Adept - Flee at 15% HP'),
(8546,0,1,0,'',13,0,100,0,5000,8000,0,0,0,11,8646,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dark Adept - Cast Snap Kick on Player Spell Cast'),
(8546,0,2,0,'',25,0,100,0,0,0,0,0,0,11,3417,32,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dark Adept - On Reset - Cast ''Thrash'''),
(8547,0,0,0,'',0,0,100,0,5000,8000,12000,14000,0,11,16583,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Death Cultist - Cast Shadow Shock'),
(8547,0,1,0,'',25,0,100,0,0,0,0,0,0,11,8734,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Death Cultist - On reset - Cast Blackfathom Channeling'),
(8550,0,0,0,'',11,0,100,0,0,0,0,0,0,11,16592,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Shadowmage - Cast Shadowform on Spawn'),
(8550,0,1,0,'',0,0,100,0,0,0,3400,4700,0,11,20825,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Shadowmage - Cast Shadow Bolt'),
(8550,0,2,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Shadowmage - Flee at 15% HP'),
(8550,0,3,0,'',7,0,100,0,0,0,0,0,0,11,16592,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Shadowmage - On Evade - Cast ''Shadowform'''),
(8553,0,0,0,'',4,0,100,0,0,0,0,0,0,11,12420,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Necromancer - Cast Summon Skeletal Servant on Aggro'),
(8553,0,1,0,'',0,0,100,0,4000,6000,12000,13000,0,11,11443,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Necromancer - Cast Cripple'),
(8553,0,2,0,'',1,0,100,1,1000,1000,0,0,0,11,16592,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Necromancer - Out of Combat - Cast ''Shadowform'' (No Repeat) (MoP)'),
(8597,0,0,0,'',0,0,100,0,5000,8000,14000,17000,0,11,3427,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Plaguehound - Cast Infected Wound'),
(10819,0,0,0,'',1,0,100,0,500,1000,600000,600000,0,11,13787,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Baron Bloodbane - Out of Combat - Cast ''Demon Armor'''),
(10819,0,1,0,'',9,0,100,0,0,5,15000,25000,0,11,12555,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Baron Bloodbane - Within 0-5 Range - Cast ''Pummel'''),
(10819,0,2,0,'',0,0,100,0,5000,8000,12000,15000,0,11,16583,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Baron Bloodbane - In Combat - Cast ''Shadow Shock'''),
(10819,0,3,0,'',0,0,100,0,9000,10000,18000,22000,0,11,12057,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Baron Bloodbane - In Combat - Cast ''Strike'''),
(10821,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,14099,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Hed''mush the Rotting - Cast Mighty Blow'),
(10821,0,1,0,'',11,0,100,0,0,0,0,0,0,11,16577,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hed''mush the Rotting - Cast Disease Cloud on Spawn'),
(10821,0,2,0,'',2,0,100,1,0,30,0,0,0,11,8599,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hed''mush the Rotting - Cast Enrage at 30% HP'),
(10821,0,3,0,'',7,0,100,0,0,0,0,0,0,11,16577,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hed''mush the Rotting - On Evade - Cast ''Disease Cloud'''),
(10823,0,0,0,'',9,0,100,0,0,20,17000,25000,0,11,15039,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Zul''Brin Warpbranch - Cast Flame Shock on Close'),
(10823,0,1,0,'',0,0,100,0,8000,8000,17000,18000,0,11,20831,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Zul''Brin Warpbranch - Cast Chain Lightning'),
(10823,0,2,0,'',2,0,100,0,0,60,27000,28000,0,11,17172,2,0,0,0,0,4,0,0,0,0,0,0,0,0,'Zul''Brin Warpbranch - Cast Hex at 60% HP'),
(10823,0,3,0,'',2,0,100,0,0,40,22000,23000,0,11,12491,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Zul''Brin Warpbranch - Cast Healing Wave at 40% HP'),
(10825,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,16564,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Gish the Unmoving - Cast Gargoyle Strike'),
(10825,0,1,0,'',0,0,100,0,5000,8000,18000,22000,0,11,13445,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Gish the Unmoving - Cast Rend'),
(10825,0,2,0,'',2,0,100,1,0,40,0,0,0,11,7020,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Gish the Unmoving - Cast Stoneform at 40% HP'),
(10825,0,3,0,'',0,0,100,0,8000,12000,20000,25000,0,11,86581,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Gish the Unmoving - In Combat - Cast ''Petrifying Gaze'' (Legion''s spell list; timer ours)'),
(10826,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,79901,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lord Darkscythe - Cast Blood Plague'),
(10826,0,1,0,'',0,0,100,0,4000,4000,17000,18000,0,11,15284,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lord Darkscythe - Cast Cleave'),
(10826,0,2,0,'',1,0,100,0,500,1000,600000,600000,0,11,79934,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lord Darkscythe - Cast Demon Armor on Spawn'),
(10826,0,3,0,'',0,0,100,0,10000,11000,14000,16500,0,11,79902,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lord Darkscythe - Cast Plague Strike'),
(10826,0,4,0,'',0,0,100,0,15000,16000,10000,22000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lord Darkscythe - Cast Sunder Armor'),
(11290,0,0,0,'',9,0,100,0,0,5,9000,15000,0,11,3234,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mossflayer Zombie - Within 0-5 Range - Cast Disease Touch'),
(11291,0,0,0,'',9,0,100,0,0,5,15000,18000,0,11,11428,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Unliving Mossflayer - Cast Knockdown on Close'),
(11291,0,1,0,'',0,0,100,0,5000,5000,20000,22000,0,11,4974,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Unliving Mossflayer - Cast Wither Touch'),
(45443,0,0,0,'',1,0,100,1,1000,1000,1000,1000,0,11,51733,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Death''s Step Putrifier - Cast Shadow Aura on Spawn'),
(45443,0,1,0,'',7,0,100,0,0,0,0,0,0,11,51733,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Death''s Step Putrifier - Cast Shadow Aura on Evade'),
(45443,0,2,0,'',0,0,100,0,0,0,3400,4700,0,11,79938,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Death''s Step Putrifier - Cast Incinerate'),
(45443,0,3,0,'',6,0,100,0,0,0,0,0,0,11,213738,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Death''s Step Putrifier - On Death - Killer Gets ''Taste of Blood'' (Legion''s spell list: a death cast on the killer)'),
(45443,0,4,0,'',6,0,100,0,0,0,0,0,0,11,215377,34,0,0,0,0,7,0,0,0,0,0,0,0,0,'Death''s Step Putrifier - On Death - Killer Gets ''The Maw Must Feed'' (Legion''s spell list: a death cast on the killer)'),
(8527,0,0,0,'',9,0,100,0,0,5,20000,25000,0,11,6713,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scourge Guard - Cast Disarm on Close'),
(8527,0,1,0,'',13,0,100,0,5000,8000,0,0,0,11,8242,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scourge Guard - Cast Shield Slam on Player Spell Cast'),
(8544,0,0,0,'',0,0,100,0,4000,8000,17000,22000,0,11,11428,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Gangled Golem - Cast Knockdown'),
(8560,0,0,0,'',0,0,100,0,5000,5000,17000,22000,0,11,9080,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mossflayer Scout - Cast Hamstring'),
(8561,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mossflayer Shadowhunter - Cast Shoot'),
(8561,0,1,0,'',9,0,100,0,5,30,19000,25000,0,11,17171,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mossflayer Shadowhunter - Cast Shadow Shot on Close'),
(8562,0,0,0,'',0,0,100,0,5000,8000,20000,25000,0,11,17172,0,0,0,0,0,5,0,0,0,0,0,0,0,0,'Mossflayer Cannibal - Cast Hex'),
(8562,0,1,0,'',2,0,100,0,0,60,22000,25000,0,11,17173,2,0,0,0,0,2,0,0,0,0,0,0,0,0,'Mossflayer Cannibal - Cast Drain Life at 60% HP'),
(8563,0,0,0,'',0,0,100,0,6000,8000,17000,18000,0,11,43410,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Wretched Woodsman - Cast Chop'),
(8563,0,1,0,'',0,0,100,0,4000,4000,10000,12000,0,11,11971,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Wretched Woodsman - Cast Sunder Armor'),
(8564,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Wretched Ranger - Cast Shoot'),
(8564,0,1,0,'',9,0,100,0,5,30,18000,25000,0,11,14443,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Wretched Ranger - Cast Multi-Shot on Close'),
(8564,0,2,0,'',0,0,100,0,8000,8000,17000,22000,0,11,17174,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Wretched Ranger - Cast Concussive Shot'),
(8565,0,0,0,'',0,0,100,0,5000,8000,18000,19000,0,11,16498,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Wretched Pathstrider - Cast Faerie Fire'),
(11896,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,6917,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Borelgore - Cast Venom Spit'),
(11896,0,1,0,'',9,0,100,0,0,8,15000,25000,0,11,5568,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Borelgore - Cast Trample on Close'),
(11897,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,77522,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Duskwing - Cast Swoop'),
(11897,0,2,0,'',0,0,100,0,6000,9000,14000,17000,0,11,8281,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Duskwing - In Combat - Cast ''Sonic Burst'''),
(16117,0,0,0,'',4,0,100,0,0,0,0,0,0,11,3385,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Plagued Swine - Cast Boar Charge on Aggro'),
(45743,0,0,0,'',2,0,100,0,0,40,22000,25000,0,11,17169,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Nerubian Sycophant - Between 0-40% Health - Cast ''Summon Carrion Scarab''');
