-- Western Plaguelands: the zone's mobs, rares and guards cast their abilities on the sniffed timers.
-- Legion: 9 spawned entries here had AIName SmartAI and no row (they cast nothing), 8 had only quest rows, Skeletal
-- Flayer's own Thrash row has target NONE in combat (no invoker: never cast), and 21 had no AIName (generic AggressorAI: the
-- creature_template_spell list from the pull at any health, 2 s casts chain-cast): 39 entries.
-- Sourced: TDB 12.1.0 smart_scripts row by row (identical in TDB 4.4.2 for every entry here), timers and targets included;
-- texts: TDB creature_text with their BroadcastTextIDs, frFR from hotfixes_legion broadcast_text_locale.
-- Ours: Wailing Death's TDB row has its timers in event 9's distance fields (never fires on TC either): cast in combat on those
-- timers; Skeletal Flayer keeps Legion's own Thrash row (once per fight), cast on itself; Survival Instincts 85842 (all effects
-- enemy-targeted: +50% size, +100% haste, a joke buff the bear puts on the player) on the victim, not TDB's self (Legion
-- accepts a self-cast enemy spell, so the bears would buff themselves); Hungering Wraith's Soul Corruptor also on reset (TDB:
-- spawn only, lost after an evade); Scarlet Interrogator's Immolate on
-- aggro (TDB spell list, MoP's row); Venom Mist Lurker's Blinding Webs and Plague Lurker's Intoxicating Venom from Legion's
-- spell lists with MoP's timers. Rows of entries that keep Legion's quest rows start after those ids (1815 at 2: its row 0
-- links to id 1). Not here: Moldfang 45155 (scope C, 2026_11_20_50), Diseased Hawk 44481 (scope D, C++), the Andorhal
-- Scourge, soldiers, Behemoths and Araj (scope A).
-- Legion rows removed: smart_scripts 1783 id 0 (the target-NONE Thrash, replaced by the same row on self).
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `ScriptName`='' AND `entry` IN (1783,1784,1802,1804,1815,1817,1822,1824,1838,1839,1847,1848,1849,1854,1885,4472,11078,11194,12425,44284,44432,44433,44440,44442,44443,44444,44445,44473,44474,44478,44479,44482,44484,44485,44486,44551,45153,45154,45166);
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND (`entryorguid`=1783 OR `entryorguid`=1784 OR `entryorguid`=1802 OR `entryorguid`=1804 OR (`entryorguid`=1815 AND `id`>=2) OR (`entryorguid`=1817 AND `id`>=1) OR (`entryorguid`=1822 AND `id`>=1) OR (`entryorguid`=1824 AND `id`>=1) OR `entryorguid`=1838 OR `entryorguid`=1839 OR `entryorguid`=1847 OR `entryorguid`=1848 OR `entryorguid`=1849 OR `entryorguid`=1854 OR `entryorguid`=1885 OR `entryorguid`=4472 OR `entryorguid`=11078 OR `entryorguid`=11194 OR `entryorguid`=12425 OR (`entryorguid`=44284 AND `id`>=5) OR `entryorguid`=44432 OR (`entryorguid`=44433 AND `id`>=2) OR `entryorguid`=44440 OR `entryorguid`=44442 OR `entryorguid`=44443 OR `entryorguid`=44444 OR `entryorguid`=44445 OR `entryorguid`=44473 OR `entryorguid`=44474 OR `entryorguid`=44478 OR `entryorguid`=44479 OR (`entryorguid`=44482 AND `id`>=1) OR `entryorguid`=44484 OR `entryorguid`=44485 OR `entryorguid`=44486 OR `entryorguid`=44551 OR `entryorguid`=45153 OR `entryorguid`=45154 OR (`entryorguid`=45166 AND `id`>=3));
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(1783,0,0,0,'',0,0,100,1,3000,5000,4000,6000,0,11,3391,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Skeletal Flayer - In Combat - Cast ''Thrash'' (Legion''s row: once per fight, now on self)'),
(1783,0,1,0,'',2,0,100,0,0,60,22000,25000,0,11,85521,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Vile Aegis at 60% HP'),
(1784,0,0,0,'',0,0,100,0,0,0,3000,5000,0,11,9672,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Frostbolt'),
(1784,0,1,0,'',0,0,100,0,5000,8000,12000,15000,0,11,85434,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Tombkeeper''s Curse'),
(1802,0,0,0,'',2,0,100,1,0,30,0,0,0,11,8269,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Frenzy at 30% HP'),
(1802,0,1,0,'',11,0,100,0,0,0,0,0,0,11,85788,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Soul Corruptor on Spawn'),
(1802,0,2,0,'',25,0,100,0,0,0,0,0,0,11,85788,32,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hungering Wraith - On Reset - Cast Soul Corruptor (if missing, after an evade)'),
(1804,0,0,0,'',0,0,100,0,8000,12000,16000,25000,0,11,7713,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Wailing Death - In Combat - Cast ''Wailing Dead'' (TDB''s timers; TDB puts them in event 9''s distance fields, so its row never fires)'),
(1815,0,2,0,'',0,0,100,0,6000,9000,11000,14000,0,11,3427,32,0,0,0,0,2,0,0,0,0,0,0,0,0,'Diseased Black Bear - In Combat - Cast ''Infected Wound'''),
(1815,0,3,0,'',2,0,100,1,0,30,0,0,0,11,85842,2,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Survival Instincts on the victim at 30% HP (Blizzard''s joke buff for the player)'),
(1817,0,1,0,'',0,0,100,0,4000,9000,10000,15000,0,11,3427,32,0,0,0,0,2,0,0,0,0,0,0,0,0,'Diseased Wolf - In Combat - Cast ''Infected Wound'''),
(1822,0,1,0,'',25,0,100,0,0,0,0,0,0,11,10022,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Venom Mist Lurker - On Reset - Cast ''Deadly Poison'''),
(1822,0,2,0,'',0,0,100,0,8000,10000,10000,25000,0,11,85826,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Venom Mist Lurker - In Combat - Cast ''Blinding Webs'' (Legion spell list; MoP''s timer)'),
(1824,0,1,0,'',0,0,100,0,7000,9000,17000,19000,0,11,85713,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Plague Lurker - In Combat - Cast ''Intoxicating Venom'' (Legion spell list; MoP''s timer)'),
(1838,0,0,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Scarlet Interrogator - Between 0-15% Health - Flee For Assist (No Repeat)'),
(1838,0,1,0,'',4,0,100,0,0,0,0,0,0,11,20294,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scarlet Interrogator - On Aggro - Cast ''Immolate'' (TDB spell list; MoP''s row)'),
(1839,0,0,0,'',2,0,100,0,0,55,45000,50000,0,11,17139,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Power Word: Shield at 55% HP'),
(1847,0,0,0,'',11,0,100,0,0,0,0,0,0,11,26047,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Foulmane - On Respawn - Cast Birth'),
(1847,0,1,0,'',0,0,100,0,8000,12000,15000,20000,0,11,3391,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Foulmane - In Combat - Cast Thrash'),
(1847,0,2,0,'',9,0,100,0,0,5,19000,23000,0,11,13445,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Foulmane - In Combat - Cast Rend'),
(1847,0,3,0,'',0,0,100,0,8000,9000,20000,22000,0,11,3427,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Foulmane - Cast Infected Wound'),
(1848,0,0,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Lord Maldazzar - Between 0-15% Health - Flee For Assist (No Repeat)'),
(1848,0,1,0,'',0,0,100,0,6000,9000,15000,20000,0,11,17204,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Lord Maldazzar - In Combat - Cast Summon Skeleton'),
(1848,0,2,0,'',0,0,100,0,12000,16000,15000,19000,0,11,17173,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lord Maldazzar - In Combat - Cast Drain Life'),
(1848,0,3,0,'',0,0,100,0,0,0,3400,4800,0,11,12471,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Lord Maldazzar - In Combat - Cast Shadow Bolt'),
(1849,0,0,0,'',0,0,100,0,1000,2000,18000,21000,0,11,11443,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dreadwhisper - In Combat - Cast ''Criple'''),
(1849,0,1,0,'',0,0,100,0,6000,7000,11000,13000,0,11,17228,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Dreadwhisper - In Combat - Cast ''Shadow Bolt Volley'''),
(1849,0,2,0,'',0,0,100,0,10000,12000,18000,21000,0,11,7068,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Dreadwhisper - In Combat - Cast ''Veil of Shadow'''),
(1854,0,0,0,'',4,0,100,0,0,0,0,0,0,1,1,10000,1,0,0,0,7,0,0,0,0,0,0,0,0,'High Priest Thel''danis - On Aggro - Say Line 1 (No Repeat)'),
(1854,0,1,0,'',2,0,100,0,0,50,15000,15000,0,11,30155,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'High Priest Thel''danis - Between 0-50% Health - Cast ''Heal'' (No Repeat)'),
(1854,0,2,0,'',0,0,100,0,0,0,2500,3000,0,11,15498,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'High Priest Thel''danis - In Combat - Cast ''Holy Smite'' (No Repeat)'),
(1885,0,0,0,'',0,0,100,0,5000,7000,5000,7000,0,11,12057,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scarlet Smith - In Combat - Cast ''Strike'''),
(1885,0,1,0,'',0,0,100,0,8000,11000,11000,14000,0,11,11428,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Scarlet Smith - In Combat - Cast ''Knockdown'''),
(1885,0,2,0,'',2,0,100,1,0,15,0,0,0,25,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Scarlet Smith - Between 0-15% Health - Flee For Assist (No Repeat)'),
(4472,0,0,0,'',9,0,100,0,0,20,15000,19000,0,11,81193,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Unrelenting Anguish on Close'),
(11078,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,80132,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cauldron Lord Soulwrath - Cast Unbound Darkness'),
(11078,0,1,0,'',0,0,100,0,10000,12000,10000,25000,0,11,85800,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cauldron Lord Soulwrath - Cast Shadowflame'),
(11078,0,2,0,'',4,0,100,0,0,0,0,0,0,1,0,0,1,0,0,0,7,0,0,0,0,0,0,0,0,'Cauldron Lord Soulwrath - On Aggro - Say Line 0'),
(11194,0,0,0,'',0,0,100,0,1000,1000,10000,10000,0,11,12024,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'11194 - IC - CAST'),
(11194,0,1,0,'',0,0,100,0,5000,5000,6000,6000,0,11,6660,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'11194 - IC - CAST'),
(12425,0,0,0,'',0,0,100,0,3900,6900,6000,9000,0,11,15582,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Casts Backstab'),
(12425,0,1,0,'',2,0,100,0,0,40,22000,25000,0,11,6434,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Slice and Dice at 40% HP'),
(12425,0,2,0,'',0,0,100,0,10000,12000,16000,18000,0,11,12540,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Cast Gouge'),
(44284,0,5,0,'',0,0,100,0,5000,8000,15000,18000,0,11,3583,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Deadly Poison'),
(44432,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,85710,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Shoot'),
(44432,0,1,0,'',0,0,100,0,7000,8000,14000,15000,0,11,79721,0,0,0,0,0,4,0,0,0,0,0,0,0,0,'Cast Explosive Shot'),
(44433,0,2,0,'',0,0,100,0,5000,8000,12000,15000,0,11,85681,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Boot Toss'),
(44440,0,0,0,'',0,0,100,0,0,0,2300,3900,0,11,6660,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Shoot'),
(44440,0,1,0,'',9,0,100,0,0,20,15000,15000,0,11,12024,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Net on Close'),
(44442,0,0,0,'',9,0,100,0,0,30,15000,19000,0,11,13747,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Slow on Close'),
(44442,0,1,0,'',0,0,100,0,5000,8000,12000,13000,0,11,85850,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Void Soul'),
(44443,0,0,0,'',0,0,100,0,0,0,3400,4700,0,11,79938,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Incinerate'),
(44443,0,1,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Flee at 15% HP'),
(44443,0,2,0,'',0,0,100,0,5000,8000,12000,15000,0,11,77722,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Void Whip'),
(44444,0,0,0,'',0,0,100,0,7000,8000,12000,14000,0,11,14873,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Sinister Strike'),
(44444,0,1,0,'',6,0,100,0,0,0,0,0,0,11,86180,2,0,0,0,0,0,1,0,0,0,0,0,0,0,'Cast Dark Plague on Death'),
(44445,0,0,0,'',0,0,100,0,0,0,3500,4100,0,11,38556,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Throw'),
(44445,0,1,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Flee at 15% HP'),
(44473,0,0,0,'',9,0,100,0,0,5,14000,16000,0,11,85415,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Mangle on Close'),
(44473,0,1,0,'',2,0,100,1,0,30,0,0,0,11,85842,2,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Survival Instincts on the victim at 30% HP (Blizzard''s joke buff for the player)'),
(44474,0,0,0,'',2,0,100,0,0,60,22000,25000,0,11,85690,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Fox''s Cunning at 60% HP'),
(44474,0,1,0,'',0,0,100,0,5000,7000,12000,13000,0,11,85691,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Piercing Howl'),
(44478,0,0,0,'',4,0,25,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Say on Aggro'),
(44478,0,1,0,'',0,0,100,0,5000,8000,17000,22000,0,11,9080,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Hamstring'),
(44479,0,0,0,'',4,0,25,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Say on Aggro'),
(44479,0,1,0,'',0,0,100,0,0,0,3400,4700,0,11,75068,64,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Lava Burst'),
(44479,0,2,0,'',2,0,100,1,0,15,0,0,0,25,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'Flee at 15% HP'),
(44479,0,3,0,'',0,0,100,0,8000,8000,14000,16000,0,11,86042,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Unleash Earth'),
(44482,0,1,0,'',9,0,100,0,0,5,15000,18000,0,11,85419,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Bellowing Roar on Close'),
(44482,0,2,0,'',2,0,100,1,0,30,0,0,0,11,85842,2,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Survival Instincts on the victim at 30% HP (Blizzard''s joke buff for the player)'),
(44484,0,0,0,'',0,0,100,0,5000,8000,12000,15000,0,11,91335,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Slam'),
(44484,0,1,0,'',0,0,100,0,10000,10000,17000,22000,0,11,10966,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Uppercut'),
(44485,0,0,0,'',0,0,100,0,7000,8000,17000,18000,0,11,13443,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Rend'),
(44486,0,0,0,'',0,0,100,0,5000,8000,18000,22000,0,11,86002,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Fetid Absorption'),
(44551,0,0,0,'',2,0,100,0,0,60,22000,25000,0,11,85690,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Fox''s Cunning at 60% HP'),
(44551,0,1,0,'',0,0,100,0,5000,7000,12000,13000,0,11,85691,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Piercing Howl'),
(45153,0,0,0,'',4,0,25,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Say on Aggro'),
(45153,0,1,0,'',0,0,100,0,5000,9000,13000,16000,0,11,14873,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Sinister Strike'),
(45154,0,0,0,'',4,0,25,0,0,0,0,0,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Cast Say on Aggro'),
(45154,0,1,0,'',0,0,100,0,6000,8000,14000,18000,0,11,86064,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Wandering Shadows'),
(45166,0,3,0,'',0,0,100,0,5000,8000,12000,15000,0,11,85424,0,0,0,0,0,2,0,0,0,0,0,0,0,0,'Cast Spirit Burst');
DELETE FROM `creature_text` WHERE (`CreatureID`=1854 AND `GroupID`=1) OR (`CreatureID`=11078 AND `GroupID`=0) OR (`CreatureID`=44478 AND `GroupID`=0) OR (`CreatureID`=44479 AND `GroupID`=0) OR (`CreatureID`=45153 AND `GroupID`=0) OR (`CreatureID`=45154 AND `GroupID`=0);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(11078,0,0,'$C - I will consume your light!',14,0,100,0,0,0,6497,0,0,0,'Cauldron Lord Soulwrath - aggro'),
(1854,1,0,'By the Light you will leave this tomb!',12,0,100,0,0,0,13611,0,0,0,'High Priest Thel''danis - aggro'),
(44478,0,0,'Grrrr... fresh meat!',12,0,50,0,0,0,1870,0,0,0,'Redpine Gnoll - aggro'),
(44478,0,1,'More bones to gnaw on...',12,0,50,0,0,0,1871,0,0,0,'Redpine Gnoll - aggro'),
(44479,0,0,'Grrrr... fresh meat!',12,0,50,0,0,0,1870,0,0,0,'Redpine Shaman - aggro'),
(44479,0,1,'More bones to gnaw on...',12,0,50,0,0,0,1871,0,0,0,'Redpine Shaman - aggro'),
(45153,0,0,'Grrrr... fresh meat!',12,0,50,0,0,0,1870,0,0,0,'Redpine Looter - aggro'),
(45153,0,1,'More bones to gnaw on...',12,0,50,0,0,0,1871,0,0,0,'Redpine Looter - aggro'),
(45154,0,0,'Grrrr... fresh meat!',12,0,50,0,0,0,1870,0,0,0,'Redpine Necromancer - aggro'),
(45154,0,1,'More bones to gnaw on...',12,0,50,0,0,0,1871,0,0,0,'Redpine Necromancer - aggro');
DELETE FROM `creature_text_locale` WHERE `Locale`='frFR' AND ((`CreatureID`=1854 AND `GroupID`=1) OR (`CreatureID` IN (11078,44478,44479,45153,45154) AND `GroupID`=0));
INSERT INTO `creature_text_locale` (`CreatureID`,`GroupID`,`ID`,`Locale`,`Text`) VALUES
(11078,0,0,'frFR','$C - je consumerai votre lumière !'),
(1854,1,0,'frFR','Par la Lumière, quittez cette tombe !'),
(44478,0,0,'frFR','Grrrr... de la viande fraîche !'),
(44478,0,1,'frFR','Plus d’os à ronger...'),
(44479,0,0,'frFR','Grrrr... de la viande fraîche !'),
(44479,0,1,'frFR','Plus d’os à ronger...'),
(45153,0,0,'frFR','Grrrr... de la viande fraîche !'),
(45153,0,1,'frFR','Plus d’os à ronger...'),
(45154,0,0,'frFR','Grrrr... de la viande fraîche !'),
(45154,0,1,'frFR','Plus d’os à ronger...');
