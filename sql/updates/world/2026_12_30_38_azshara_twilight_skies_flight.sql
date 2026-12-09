-- Azshara: Twilight Skies (26388) - the flight of the Spear of Durotar from the Southern Rocketway Terminus to the
-- Twilight Highlands: the crew's lines, the fleet forming up over Baradin Bay, the drakes' attack, Deathwing, and the
-- parachute jump down beside Admiral Stonefist. Data half of go_azshara_spear_of_durotar and the rest of the S-Db block
-- in zone_azshara.cpp (ported from MoP's zone_azshara_d2.cpp).
--
-- world_legion had the transport template 203626 (path 2265, passenger map 741) but no transports row (the Spear
-- never flew), no creature on map 741, the fleet's templates at defaults (no VehicleId, flags, addons) and no texts.
-- Values are mop_world's final state, which is both TDBs' except where MoP's script needs otherwise (42314 / 48535
-- unit_flags, 42603 unit_flags, 50368 VehicleId 1439, 51137 flags_extra 128, NOT_SELECTABLE left off the Zeppelin
-- Eaters, and NOT_SELECTABLE left off the Twilight Drake Swarmer 42577: TDB 12.1 has 33554944, but the drakes that
-- land on the deck were fought and looted (Wowhead comment of 2011-10-24 on 42577), so 33280 as MoP).

-- 1. The Spear flies. The gameobject's AI runs the flight (a TransportScript under the same name would abort the
--    script registry at start-up, and this core gives a TransportScript no update hook).
DELETE FROM `transports` WHERE `entry` = 203626;
INSERT INTO `transports` (`guid`,`entry`,`name`,`ScriptName`) VALUES
(24,203626,'Southern Rocketway Terminus, Azshara and Dragonmaw Port, Twilight Highlands ("The Spear of Durotar")','');
UPDATE `gameobject_template` SET `ScriptName` = 'go_azshara_spear_of_durotar' WHERE `entry` = 203626;
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_rampless_debarkation_device' WHERE `entry` = 50368;
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_deck_parachute' WHERE `entry` = 42603;
DELETE FROM `spell_script_names` WHERE `spell_id` IN (79418,94154,85287);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(79418,'spell_azshara_parachute_fling'),
(94154,'spell_azshara_parachute_fling'),
(85287,'spell_azshara_transport_phase_aura_aboard');

-- 2. Templates of the fleet.
UPDATE `creature_template` SET `speed_run` = 1.35714 WHERE `entry` = 42195; -- Captain Krazz
UPDATE `creature_template` SET `unit_flags` = 256, `VehicleId` = 902, `speed_run` = 1.35714 WHERE `entry` = 42204; -- The Indomitable
UPDATE `creature_template` SET `unit_flags` = 256, `VehicleId` = 889, `speed_run` = 1.35714 WHERE `entry` = 42205; -- The Impervious
UPDATE `creature_template` SET `faction` = 714, `unit_flags` = 256, `speed_run` = 1.35714 WHERE `entry` = 42206; -- The Skyshredder
UPDATE `creature_template` SET `unit_flags` = 256, `speed_run` = 1.35714 WHERE `entry` = 42207; -- Heart of Orgrimmar
UPDATE `creature_template` SET `unit_flags` = 33555200, `VehicleId` = 878 WHERE `entry` = 42245; -- Zeppelin Formation Bunny 02
UPDATE `creature_template` SET `unit_flags` = 33555200, `VehicleId` = 879 WHERE `entry` = 42246; -- Zeppelin Formation Bunny 03
UPDATE `creature_template` SET `unit_flags` = 33555200, `VehicleId` = 880 WHERE `entry` = 42247; -- Zeppelin Formation Bunny 04
UPDATE `creature_template` SET `unit_flags` = 256, `speed_run` = 1.35714 WHERE `entry` = 42254; -- Main Air Support Fleet
UPDATE `creature_template` SET `unit_flags` = 33555200, `VehicleId` = 881 WHERE `entry` = 42255; -- Air Support Formation Bunny
UPDATE `creature_template` SET `unit_flags` = 256, `speed_run` = 1.35714 WHERE `entry` = 42257; -- Air Support Fleet
UPDATE `creature_template` SET `unit_flags` = 256, `speed_run` = 1.35714 WHERE `entry` = 42258; -- Air Support Fleet
UPDATE `creature_template` SET `unit_flags` = 33555200, `VehicleId` = 883 WHERE `entry` = 42267; -- Garrosh Formation Bunny
UPDATE `creature_template` SET `unit_flags` = 256, `VehicleId` = 884, `speed_run` = 1.35714 WHERE `entry` = 42268; -- Garrosh's Airship
UPDATE `creature_template` SET `unit_flags` = 768, `speed_run` = 0.992063 WHERE `entry` = 42277; -- Garrosh Hellscream
UPDATE `creature_template` SET `speed_run` = 1.35714 WHERE `entry` = 42300; -- Kor'kron Air Marine
UPDATE `creature_template` SET `unit_flags` = 33570816, `VehicleId` = 1431, `speed_run` = 0.857143, `unit_class` = 4 WHERE `entry` = 42314; -- Air Defense Cannon
UPDATE `creature_template` SET `unit_flags` = 33280, `speed_run` = 1.35714 WHERE `entry` = 42320; -- Twilight Zeppelin Eater
UPDATE `creature_template` SET `unit_flags` = 33280, `speed_run` = 1.35714 WHERE `entry` = 42519; -- Twilight Zeppelin Eater 2
UPDATE `creature_template` SET `unit_flags` = 33280, `speed_run` = 1.35714 WHERE `entry` = 42561; -- Twilight Zeppelin Eater 3a
UPDATE `creature_template` SET `unit_flags` = 33280, `speed_run` = 1.35714 WHERE `entry` = 42566; -- Twilight Zeppelin Eater 3b
UPDATE `creature_template` SET `unit_flags` = 33280, `speed_run` = 1.35714 WHERE `entry` = 42567; -- Twilight Zeppelin Eater 3c
UPDATE `creature_template` SET `unit_flags` = 33280, `speed_run` = 1.35714 WHERE `entry` = 42568; -- Twilight Zeppelin Eater 3d
UPDATE `creature_template` SET `unit_flags` = 33555200, `VehicleId` = 905 WHERE `entry` = 42576; -- Drake Rigging Bunny
UPDATE `creature_template` SET `unit_flags` = 33280, `speed_run` = 1.35714, `spell1` = 78143 WHERE `entry` = 42577; -- Twilight Drake Swarmer
UPDATE `creature_template` SET `npcflag` = 16777216, `unit_flags` = 33536, `speed_run` = 0.992063 WHERE `entry` = 42603; -- Emergency Rampless Debarkation Device
UPDATE `creature_template` SET `unit_flags` = 33555200 WHERE `entry` = 43868; -- Zeppelin Explosion Bunny
UPDATE `creature_template` SET `unit_flags` = 33555200 WHERE `entry` = 43869; -- Zeppelin Explosion Bunny (Large)
UPDATE `creature_template` SET `unit_flags` = 33555200 WHERE `entry` = 45749; -- Aura Generator Bunny
UPDATE `creature_template` SET `unit_flags` = 32768, `spell1` = 83014, `spell2` = 6660 WHERE `entry` = 48535; -- Krazzworks Sky Marshall
UPDATE `creature_template` SET `VehicleId` = 1439 WHERE `entry` = 50368; -- Emergency Rampless Debarkation Device
UPDATE `creature_template` SET `unit_flags` = 33587968, `speed_walk` = 1.66667, `speed_run` = 1, `unit_class` = 2 WHERE `entry` = 50369; -- Deathwing
UPDATE `creature_template` SET `unit_flags` = 33587712, `VehicleId` = 1435, `speed_run` = 1.35714 WHERE `entry` = 51033; -- Deathwing Zeppelin Ride Vehicle
UPDATE `creature_template` SET `unit_flags` = 33555200, `flags_extra` = 128 WHERE `entry` = 51137; -- <Internal> Horde Zeppelin Sound Bunny

-- The Twilight Drake Swarmers that board the deck fight the passengers, characters of 84-90 (QuestMaxScalingLevel 90):
-- the Twilight Highlands range of the quest line (ours, as the harbor's fought NPCs; no sniff of this entry).
DELETE FROM `creature_template_scaling` WHERE `Entry` = 42577;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(42577,84,90,0,0,0,0);

-- 3. Template addons (none in world_legion): flying anim tier (bytes1 byte 3) on the ships and bunnies, auras.
DELETE FROM `creature_template_addon` WHERE `entry` IN (42195,42204,42205,42206,42207,42243,42245,42246,42247,42254,42255,42257,42258,42267,42268,42277,42300,42314,42320,42519,42561,42566,42567,42568,42576,42577,42603,43868,43869,45749,48535,50369,51033,51137);
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(42195,0,0,0,1,0,''),
(42204,0,0,50331648,1,0,''),
(42205,0,0,50331648,1,0,''),
(42206,0,0,50331648,1,0,''),
(42207,0,0,50331648,1,0,''),
(42243,0,0,0,1,0,''),
(42245,0,0,50331648,1,0,''),
(42246,0,0,50331648,1,0,''),
(42247,0,0,50331648,1,0,''),
(42254,0,0,50331648,1,0,''),
(42255,0,0,50331648,1,0,''),
(42257,0,0,50331648,1,0,''),
(42258,0,0,50331648,1,0,''),
(42267,0,0,50331648,1,0,''),
(42268,0,0,50331648,1,0,''),
(42277,0,0,0,1,0,''),
(42300,0,0,0,1,0,''),
(42314,0,0,0,1,0,''),
(42320,0,0,50331648,1,0,'16245'),
(42519,0,0,50331648,1,0,'16245'),
(42561,0,0,50331648,1,0,''),
(42566,0,0,50331648,1,0,''),
(42567,0,0,50331648,1,0,''),
(42568,0,0,50331648,1,0,''),
(42576,0,0,50331648,1,0,''),
(42577,0,0,50331648,1,0,'16245'),
(42603,0,0,0,1,0,'79428 63048'),
(43868,0,0,0,1,0,''),
(43869,0,0,0,1,0,''),
(45749,0,0,0,1,0,'85358'),
(48535,0,0,0,1,0,''),
(50369,0,0,50331648,1,0,''),
(51033,0,0,0,1,0,''),
(51137,0,0,50331648,1,0,'');

-- 4. The crew: static passengers of the Spear (map 741, deck offsets), phase 236, as both TDBs. The ten bunnies with
--    display 328 beside an invisible one show the invisible one (this core picks a display at random).
DELETE FROM `creature` WHERE `guid` BETWEEN 147006500 AND 147006517;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,
  `position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`MovementType`) VALUES
(147006500,42195,741,0,0,1,1,'236',0,1, -13.1321, -8.03381,-16.4631,6.19592, 120,0,0),  -- Captain Krazz
(147006501,42243,741,0,0,1,1,'236',0,0, -17.4878, -4.66261,-15.8017,2.33874, 120,0,0),  -- Fergus Gearchum
(147006502,42300,741,0,0,1,1,'236',0,0,  11.7952, -5.00109,-16.6006,3.735,   120,0,0),  -- Kor'kron Air Marine (fore)
(147006503,42300,741,0,0,1,1,'236',0,0, -13.9199, -9.79252,-16.3422,0.767945,120,0,0),  -- Kor'kron Air Marine (aft)
(147006504,42314,741,0,0,1,1,'236',0,0, -16.1747, -2.35016,-14.9169,2.26893, 120,0,0),  -- Air Defense Cannon (aft)
(147006505,42314,741,0,0,1,1,'236',0,0,  11.8796, -0.492997,-16.2609,0.837758,120,0,0), -- Air Defense Cannon (fore)
(147006506,42245,741,0,0,1,1,'236',27896,0, -17.8297,-10.5894, -15.7706,3.00197, 120,0,0),  -- Zeppelin Formation Bunny 02
(147006507,42246,741,0,0,1,1,'236',27896,0, -17.8816,-10.278,  -15.7247,3.03687, 120,0,0),  -- Zeppelin Formation Bunny 03
(147006508,42247,741,0,0,1,1,'236',27896,0, -17.7612, -9.97555,-15.6936,2.98451, 120,0,0),  -- Zeppelin Formation Bunny 04
(147006509,42255,741,0,0,1,1,'236',27896,0, -17.8506, -9.56128,-15.7458,3.00197, 120,0,0),  -- Air Support Formation Bunny
(147006510,42267,741,0,0,1,1,'236',27896,0, -17.8958, -8.12408,-15.7388,3.12414, 120,0,0),  -- Garrosh Formation Bunny
(147006511,42576,741,0,0,1,1,'236',27896,0,   3.78204,-1.01867,-17.7696,4.7822,  120,0,0),  -- Drake Rigging Bunny
(147006512,43869,741,0,0,1,1,'236',14501,0,  -2.96676,-3.70849,-17.668, 3.7001,  120,0,0),  -- Zeppelin Explosion Bunny (Large)
(147006513,43868,741,0,0,1,1,'236',27823,0,   9.27824,-12.2987,-16.6006,2.46091, 120,0,0),  -- Zeppelin Explosion Bunny
(147006514,51137,741,0,0,1,1,'236',11686,0,  -2.59354,-7.09101,-17.7034,0,       120,0,0),  -- Horde Zeppelin Sound Bunny (deck)
(147006515,51137,741,0,0,1,1,'236',11686,0,  15.7431, -7.89209, -9.89781,0,      120,0,0),  -- Horde Zeppelin Sound Bunny (bow)
(147006516,45749,741,0,0,1,1,'236',21636,0,   4.40083,-7.27264,-17.765, 3.08923, 120,0,0),  -- Aura Generator Bunny
(147006517,51033,741,0,0,1,1,'236',32832,0,  -9.42649,-1.02529,-15.9907,3.29867, 120,0,0);  -- Deathwing Zeppelin Ride Vehicle

-- The Debarkation Device flies its glide: without a Flight row Creature::UpdateMovementFlags clears the script's
-- SetCanFly / SetDisableGravity on its first update (no player moves it: seat 9426 gives no control). Ground stays on
-- for its one world spawn, which stands on the ground (Legion had no row for 50368).
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 50368;
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`,`Random`,`InteractionPauseTimer`) VALUES
(50368,1,0,1,NULL,0,NULL);

-- The frozen copies of this flight, retired as MoP did: Legion world spawns of the fleet's entries in the Twilight
-- Highlands, in phase 0 and standing still, that neither TDB 12.1 nor TDB 4.4.2 has (both spawn 48535 only aboard
-- the transports of maps 762 / 763, and 42254 only once, at -3912 -6773 z 232 in phase 169; 42257 / 42258 nowhere).
-- No creature_addon, formation, event, pool or guid SmartAI row refers to them.
-- 42254 Main Air Support Fleet, 42257 / 42258 Air Support Fleet Left / Right: all three stacked on one point at
-- Dragonmaw Port (-3968.26 -6498.3 26.4), the squadrons of the flight frozen on the ground.
DELETE FROM `creature` WHERE `guid` = 152663 AND `id` = 42254 AND `map` = 0;
DELETE FROM `creature` WHERE `guid` IN (152572,152573) AND `id` IN (42257,42258) AND `map` = 0;
-- 48535 Krazzworks Sky Marshall x6 (152748, 153761 area 5136; 153762-153765 area 5479): the deck cannons' gunners,
-- an accessory of 42314 in both TDBs, stood about the port.
DELETE FROM `creature` WHERE `guid` IN (152748,153761,153762,153763,153764,153765) AND `id` = 48535 AND `map` = 0;

-- 5. The deck parachute's click: Parachute Fling 79418, cast by the clicker (both TDBs; their second spell 90102 is
--    left out as on MoP). add_npc_flag 1: the loader gives the template its spellclick flag.
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 42603;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`,`add_npc_flag`) VALUES (42603,79418,1,0,1);

-- 6. Parachute Fling 79418 / 94154 credit 42977 (effect 1, an area kill credit of 40 yd) only to players with the
--    flight quest in the log (ours). No spell_target_position row: the sniffed one names the point beside node 119,
--    where retail's ship held 50 s; this core's Spear changes continent on arriving there, so the jump is made up to
--    800 yd earlier, and a spell script cannot move a TARGET_DEST_DB destination here. Without a row the device is
--    summoned at the spell's explicit target (Spell::SelectImplicitCasterDestTargets): the clicked parachute on a
--    click, the jumper on a self cast.
DELETE FROM `spell_target_position` WHERE `id` IN (79418,94154);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (79418,94154);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
  `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,79418,0,0,9,0,26388,0,0,0,0,'','Parachute Fling - credit only players with Twilight Skies (26388) in progress'),
(13,2,94154,0,0,9,0,26388,0,0,0,0,'','Parachute Fling (automatic) - credit only players with Twilight Skies (26388) in progress');

-- 7. The flight's lines: Captain Krazz 42195 (0-18), Fergus Gearchum 42243 (0-6), Garrosh 42277 (0-13), Kor'kron Air
--    Marine 42300 (0-4), the explosion bunny's raid emote 43869.
DELETE FROM `creature_text` WHERE `CreatureID` IN (42195,42243,42277,42300,43869);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(42195,0,0,'Take us out, Mister Gearchum.',12,0,100,1,0,19660,42113,0,0,0,'Captain Krazz'),
(42195,1,0,'Chart a course east with all possible speed. We''ll rendezvous with the main fleet.',12,0,100,5,0,19661,42114,0,0,0,'Captain Krazz'),
(42195,2,0,'Signal the fleet to fall into formation.',12,0,100,1,0,19663,42141,0,0,0,'Captain Krazz'),
(42195,3,0,'Order the fleet into close formation. Keep it tight, everyone!',12,0,100,25,0,19664,42164,0,0,0,'Captain Krazz'),
(42195,4,0,'Heart of Orgrimmar, you''re coming in too low. Too low!',12,0,100,1,0,19665,42178,0,0,0,'Captain Krazz'),
(42195,5,0,'Pull up! Pull down! PULL SOMETHING!',14,0,100,5,0,0,42179,0,0,0,'Captain Krazz'),
(42195,6,0,'The valley should mask our movements. Stay low. Stay close.',12,0,100,1,0,19666,42192,0,0,0,'Captain Krazz'),
(42195,7,0,'I don''t want to see any more mistakes!',12,0,100,5,0,0,42193,0,0,0,'Captain Krazz'),
(42195,8,0,'What - WHAT!? What does he think he''s DOING? The carriers are unprotected.',12,0,100,5,0,19667,42207,0,0,0,'Captain Krazz'),
(42195,9,0,'What kind of madman orders away his close air support?',12,0,100,6,0,19668,42208,0,0,0,'Captain Krazz'),
(42195,10,0,'Mister Gearchum, signal the fleet. Defensive formations!',12,0,100,1,0,19669,42209,0,0,0,'Captain Krazz'),
(42195,11,0,'We''re without our escort. I want to see interlocking fields of fire. Now, now!',12,0,100,5,0,19670,42210,0,0,0,'Captain Krazz'),
(42195,12,0,'What the WHAT!?',12,0,100,0,0,19671,42221,0,0,0,'Captain Krazz'),
(42195,13,0,'The guns, man the guns! Fire everything we''ve got!',14,0,100,5,0,19672,42222,0,0,0,'Captain Krazz'),
(42195,14,0,'Egah - all hands aft. One''s aboard. Shoot it! Kill it!',12,0,100,5,0,19673,42462,0,0,0,'Captain Krazz'),
(42195,15,0,'Somebody, DO SOMETHING! That''s an order!',12,0,100,15,0,19674,42463,0,0,0,'Captain Krazz'),
(42195,16,0,'Tamp down the inflammants. Batten up the gear carriage. Rudder for the shore.',12,0,100,1,0,19675,42478,0,0,0,'Captain Krazz'),
(42195,17,0,'Everyone, to the parachutes!',14,0,100,15,0,19677,42479,0,0,0,'Captain Krazz'),
(42195,18,0,'Mayday! Mayday! Mayday! Bail out everyone. BAIL!',14,0,100,5,0,19676,42480,0,0,0,'Captain Krazz'),
(42243,0,0,'Aye aye, sir.',12,0,100,66,0,19597,46927,0,0,0,'Fergus Gearchum'),
(42243,1,0,'Approaching the Thandol Span, sir.',12,0,100,25,0,19599,42167,0,0,0,'Fergus Gearchum'),
(42243,2,0,'Oh, the Goblinity!',14,0,100,15,0,19600,42191,0,0,0,'Fergus Gearchum'),
(42243,3,0,'Coming up on the Twilight Highlands, Captain. ',12,0,100,25,0,19601,42202,0,0,0,'Fergus Gearchum'),
(42243,4,0,'Captain, sir! Alliance naval fleet sighted off the port bow.',12,0,100,25,0,19602,42204,0,0,0,'Fergus Gearchum'),
(42243,5,0,'It''s tangled up in the rigging.',12,0,100,1,0,19603,42464,0,0,0,'Fergus Gearchum'),
(42243,6,0,'She''s breaking up, sir!',12,0,100,5,0,19604,42477,0,0,0,'Fergus Gearchum'),
(42277,0,0,'Fellow warriors of the Horde. Hear me now!',14,0,100,15,0,20542,42194,0,0,0,'Garrosh Hellscream to Garrosh Formation Bunny'),
(42277,1,0,'Ahead hides our foe. Worshippers of chaos who seek to remake the world.',14,0,100,1,0,20564,42195,0,0,0,'Garrosh Hellscream to Garrosh Formation Bunny'),
(42277,2,0,'A new world is coming, friends. But it is not the world of their design.',14,0,100,273,0,0,42196,0,0,0,'Garrosh Hellscream to Garrosh Formation Bunny'),
(42277,3,0,'Together, we will crush the Twilight''s Hammer, raze their stronghold,',14,0,100,25,0,0,42197,0,0,0,'Garrosh Hellscream to Garrosh Formation Bunny'),
(42277,4,0,'salt the earth, and burn the bodies. All will tremble at our might. ',14,0,100,5,0,0,42198,0,0,0,'Garrosh Hellscream to Garrosh Formation Bunny'),
(42277,5,0,'Then we will stand astride this world as its masters -',14,0,100,1,0,0,42199,0,0,0,'Garrosh Hellscream to Garrosh Formation Bunny'),
(42277,6,0,'united in our conviction, unrivaled in strength, beholden to no one. ',14,0,100,5,0,0,42200,0,0,0,'Garrosh Hellscream to Garrosh Formation Bunny'),
(42277,7,0,'Today, WE will remake the world. OUR world. FOR THE HORDE!',14,0,100,15,0,0,42201,0,0,0,'Garrosh Hellscream to Garrosh Formation Bunny'),
(42277,8,0,'The Alliance steams in close formation without escort.',14,0,100,1,0,20543,42205,0,0,0,'Garrosh Hellscream to Garrosh Formation Bunny'),
(42277,9,0,'Air guard, attack!! Strafe them now, while they cannot maneuver!',14,0,100,5,0,0,42206,0,0,0,'Garrosh Hellscream to Garrosh Formation Bunny'),
(42277,10,0,'GET!',14,0,100,5,0,20544,42430,0,0,0,'Garrosh Hellscream to Garrosh''s Airship'),
(42277,11,0,'OFF!',14,0,100,5,0,0,42431,0,0,0,'Garrosh Hellscream to Garrosh''s Airship'),
(42277,12,0,'MY!',14,0,100,5,0,0,42432,0,0,0,'Garrosh Hellscream to Garrosh''s Airship'),
(42277,13,0,'SHIP!',14,0,100,5,0,21505,42433,0,0,0,'Garrosh Hellscream to Garrosh''s Airship'),
(42300,0,0,'Look - dwarves. Hah! They sulk like prairie dogs in holes in the ground.',12,0,100,25,0,21501,42203,0,0,0,'Kor''kron Air Marine'),
(42300,1,0,'A winner.',12,0,100,1,0,21502,42212,0,0,0,'Kor''kron Air Marine'),
(42300,2,0,'It''s an attack!',14,0,100,5,0,21503,42223,0,0,0,'Kor''kron Air Marine'),
(42300,3,0,'They''re after the Warchief -',12,0,100,5,0,21504,42437,0,0,0,'Kor''kron Air Marine'),
(42300,4,0,'The Warchief''s zeppelin is in flames! It''s going down!',12,0,100,25,0,21505,42438,0,0,0,'Kor''kron Air Marine'),
(43869,0,0,'She''s going to blow! Get a parachute and jump!',41,0,100,0,0,0,42471,0,0,0,'Zeppelin Explosion Bunny (Large)');
