-- Eastern Plaguelands, Villains of Darrowshire (27387): the spectral battles at Horgus' Skull and the Shattered Sword of Marduk.
--
-- Sourced (MoP 2026_11_14_63, final state):
--  * The ghosts at the skull fight one another, shouting (wiki Notes quote the lines): both TDBs' creature_text for 11288/11289
--    (broadcast 6827-6842) and their SmartAI row "in combat, 20 %, every 20-30 s, say".
--  * Looting the skull or the sword makes them vanish (wiki Notes; OLD comments 2008-05-22, 2008-10-05): both TDBs' conditions on
--    17678 Despawn Spectral Combatants (four entries) and their SmartAI "on spellhit 17678 cast 17680 Spirit Spawn-out".
--  * They leave players alone and cannot be attacked (OLD comments; both TDBs IMMUNE_TO_PC); TDB movement wander 5 at the skull.
-- Before (Legion): Betrayers 11288 (faction 43) and Defenders 11289 (1454) are hostile to each other but both carry IMMUNE_TO_PC,
-- which Legion refuses as an attack target for every attacker (Unit::isTargetableForAttack), so they stood still side by side; they
-- had AIName SmartAI and no rows (no shouts); nothing reacted to 17678 (no conditions, no rows). A second UWOW spawn layer (180 s)
-- doubled seven Betrayers and two Defenders over the TDB layout.
-- Not as retail, as on MoP (ours): neither carries 256; they are put on the FactionTemplate pair 1690 / 1691 (factions 963 / 964:
-- enemies of each other, FriendGroup 1 = friendly to both player teams; 7.3.5 DB2), so they fight each other while players cannot
-- attack them and they never attack a player. Legion has no creature_sparring_template: a SmartAI invincibility level of 85 % set on
-- aggro keeps the fight going (MoP used a sparring cap of 85 %). The vanish: 17680 then a despawn 1 s later (an evade would strip the
-- 60 s invisibility). They are back about 67 s after the loot: a forced despawn in Legion adds the corpse decay to the respawn time
-- (Creature::setDeathState: respawn delay + Corpse.Decay.NORMAL 60 s; SmartAI hides the creature 5 s before it despawns), so the
-- spawn time is 1 s to land near 17680's 60 s (MoP: a minute; TDB 30 s at the skull).
-- Needs scope H's port of "Core/GameObject: Look for a linked trap around its object" for the vanishing: 17678 has range 0, so the
-- chest finds its trap only for a looter standing on it.
-- Removes Legion rows: creature 344386, 344387, 344388, 344389, 344392, 344394, 344395, 344397, 344398 (the 180 s duplicate layer of
-- 11288/11289; the 120 s layer 126410-126419 is the TDB 12.1 layout to the yard). No creature_addon, formation or pool row names them.
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~256, `faction`=1690 WHERE `entry`=11288;
UPDATE `creature_template` SET `unit_flags`=`unit_flags`&~256, `faction`=1691 WHERE `entry`=11289;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (11288,11289,11620,11621);

DELETE FROM `creature_text` WHERE `CreatureID` IN (11288,11289) AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(11288,0,0,'Hail the Lich King!',12,0,100,0,0,0,6827,0,0,0,'Spectral Betrayer'),
(11288,0,1,'Your soul is doomed!',12,0,100,0,0,0,6828,0,0,0,'Spectral Betrayer'),
(11288,0,2,'Join us, or fall forever!',12,0,100,0,0,0,6829,0,0,0,'Spectral Betrayer'),
(11288,0,3,'There is no hope!',12,0,100,0,0,0,6830,0,0,0,'Spectral Betrayer'),
(11288,0,4,'Our master wants you!',12,0,100,0,0,0,6831,0,0,0,'Spectral Betrayer'),
(11288,0,5,'Darrowshire will fall!',12,0,100,0,0,0,6832,0,0,0,'Spectral Betrayer'),
(11288,0,6,'Scourge will prevail!',12,0,100,0,0,0,6833,0,0,0,'Spectral Betrayer'),
(11288,0,7,'All hope is lost!',12,0,100,0,0,0,6834,0,0,0,'Spectral Betrayer'),
(11289,0,0,'We must not give up!',12,0,100,0,0,0,6835,0,0,0,'Spectral Defender'),
(11289,0,1,'Fight!  Fight for Darrowshire!',12,0,100,0,0,0,6836,0,0,0,'Spectral Defender'),
(11289,0,2,'Our captain has fallen!',12,0,100,0,0,0,6837,0,0,0,'Spectral Defender'),
(11289,0,3,'The Alliance has abandoned us!',12,0,100,0,0,0,6838,0,0,0,'Spectral Defender'),
(11289,0,4,'Where is the Silver Hand?  We need their help!',12,0,100,0,0,0,6839,0,0,0,'Spectral Defender'),
(11289,0,5,'Fight for your families!  Don''t give up!',12,0,100,0,0,0,6840,0,0,0,'Spectral Defender'),
(11289,0,6,'If we fall, then Darrowshire is doomed!',12,0,100,0,0,0,6841,0,0,0,'Spectral Defender'),
(11289,0,7,'We must stop these villains!',12,0,100,0,0,0,6842,0,0,0,'Spectral Defender');

DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (11288,11289,11620,11621) AND `id` IN (0,1,2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(11288,0,0,0,'',4,0,100,0,0,0,0,0,0,42,0,85,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spectral Betrayer - On Aggro - Set Invincibility 85 % (endless fight, ours)'),
(11288,0,1,0,'',0,0,20,0,5000,30000,20000,30000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spectral Betrayer - In Combat - Say Line 0 (TDB)'),
(11288,0,2,3,'',8,0,100,0,17678,0,5000,5000,0,11,17680,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spectral Betrayer - On Spellhit Despawn Spectral Combatants - Cast Spirit Spawn-out (TDB)'),
(11288,0,3,0,'',61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spectral Betrayer - Linked - Despawn in 1 s (ours)'),
(11289,0,0,0,'',4,0,100,0,0,0,0,0,0,42,0,85,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spectral Defender - On Aggro - Set Invincibility 85 % (endless fight, ours)'),
(11289,0,1,0,'',0,0,20,0,5000,30000,20000,30000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spectral Defender - In Combat - Say Line 0 (TDB)'),
(11289,0,2,3,'',8,0,100,0,17678,0,5000,5000,0,11,17680,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spectral Defender - On Spellhit Despawn Spectral Combatants - Cast Spirit Spawn-out (TDB)'),
(11289,0,3,0,'',61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spectral Defender - Linked - Despawn in 1 s (ours)'),
(11620,0,0,1,'',8,0,100,0,17678,0,5000,5000,0,11,17680,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spectral Marauder - On Spellhit Despawn Spectral Combatants - Cast Spirit Spawn-out (TDB)'),
(11620,0,1,0,'',61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spectral Marauder - Linked - Despawn in 1 s (ours)'),
(11621,0,0,1,'',8,0,100,0,17678,0,5000,5000,0,11,17680,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spectral Corpse - On Spellhit Despawn Spectral Combatants - Cast Spirit Spawn-out (TDB)'),
(11621,0,1,0,'',61,0,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spectral Corpse - Linked - Despawn in 1 s (ours)');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=17678;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,17678,0,0,31,0,3,11288,0,0,0,'','Despawn Spectral Combatants hits Spectral Betrayer'),
(13,1,17678,0,1,31,0,3,11289,0,0,0,'','Despawn Spectral Combatants hits Spectral Defender'),
(13,1,17678,0,2,31,0,3,11620,0,0,0,'','Despawn Spectral Combatants hits Spectral Marauder'),
(13,1,17678,0,3,31,0,3,11621,0,0,0,'','Despawn Spectral Combatants hits Spectral Corpse');

-- the UWOW duplicate layer (180 s) over the TDB layout
DELETE FROM `creature` WHERE `guid` IN (344387,344388,344389,344392,344395,344397,344398) AND `id`=11288;
DELETE FROM `creature` WHERE `guid` IN (344386,344394) AND `id`=11289;
UPDATE `creature` SET `spawntimesecs`=1, `spawndist`=5, `MovementType`=1 WHERE `id` IN (11288,11289) AND `map`=0;
UPDATE `creature` SET `spawntimesecs`=1 WHERE `id` IN (11620,11621) AND `map`=0;
