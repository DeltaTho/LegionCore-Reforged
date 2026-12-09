-- Azshara, Southern Rocketway Terminus: the Twilight Skies check-in (28849) and the pre-flight demonstration (26388).
--
-- world_legion had no spawn of Friz Groundspin 50367 (ends 28849, starts 26388), the Loudspeaker 47206, Assistant
-- Greely 47208, Hobart Grapplehammer 47209, the Air Defense Cannon 47210 or the demonstration parachute 47217: the
-- check-in could not be handed in and the flight could not be taken. Both TDBs spawn exactly these six on the roof in
-- PhaseId 236 "Twilight Highlands Horde Zeppelin Event"; positions and facings below are theirs (= mop_world's).
-- With npc_azshara_spear_loudspeaker (zone_azshara.cpp, S-Db block), after the flight (2026_12_30_38).

-- 1. Templates as TDB 12.1 / 4.4.2 (the fields world_legion left at defaults). Friz keeps Legion's npcflag 8195: in
--    7.3.5 he is also the terminus's Flight Master (creature_template_wdb title, build 22566).
UPDATE `creature_template` SET `unit_flags` = 768, `speed_run` = 1 WHERE `entry` = 47206; -- Loudspeaker
UPDATE `creature_template` SET `unit_flags2` = 133120 WHERE `entry` = 47208; -- Assistant Greely
UPDATE `creature_template` SET `unit_flags` = 16384, `VehicleId` = 888, `speed_run` = 0.857143, `unit_class` = 4, `spell1` = 87985 WHERE `entry` = 47210; -- Air Defense Cannon
UPDATE `creature_template` SET `unit_flags` = 768, `speed_run` = 0.992063 WHERE `entry` = 47217; -- Emergency Rampless Debarkation Device
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_spear_loudspeaker' WHERE `entry` = 47206;

-- UWOW's stand-in for the flight: accepting 26388 credited 42977 and teleported the player to Admiral Stonefist.
-- The flight replaces it (2026_12_30_38); Friz has no other row.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 50367 AND `source_type` = 0 AND `id` IN (0, 1);
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` = 50367;
-- Its other half: 26388's start script (quest_start_scripts 26388: kill credit 42977 10 s after accepting), which
-- completed the quest on the roof before the Spear docked, so the Parachute Fling credit never counted.
UPDATE `quest_template` SET `StartScript` = 0 WHERE `ID` = 26388;
DELETE FROM `quest_start_scripts` WHERE `id` = 26388;

-- 2. Template addons (none in world_legion): sheath, and Parachute Holder 79428 on the demonstration parachute.
DELETE FROM `creature_template_addon` WHERE `entry` IN (47206,47208,47209,47210,47217,50367);
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(47206,0,0,0,1,0,''),
(47208,0,0,0,1,0,''),
(47209,0,0,0,1,0,''),
(47210,0,0,0,1,0,''),
(47217,0,0,0,1,0,'79428'),
(50367,0,0,0,1,0,'');

-- 3. The six on the roof, phase 236.
DELETE FROM `creature` WHERE `guid` BETWEEN 147006520 AND 147006525;
INSERT INTO `creature` (`guid`,`id`,`map`,`zoneId`,`areaId`,`spawnMask`,`phaseMask`,`PhaseId`,`modelid`,`equipment_id`,
  `position_x`,`position_y`,`position_z`,`orientation`,`spawntimesecs`,`spawndist`,`MovementType`) VALUES
(147006520,50367,1,16,4828,1,1,'236',0,0, 2663.84,-6168.66,138.185,3.90954, 120,0,0),  -- Friz Groundspin
(147006521,47206,1,16,4828,1,1,'236',0,0, 2664.98,-6168.65,138.19,1.58825, 120,0,0),   -- Loudspeaker
(147006522,47208,1,16,4828,1,1,'236',0,0, 2664.54,-6177.08,138.011,3.07178, 120,0,0),  -- Assistant Greely
(147006523,47209,1,16,4828,1,1,'236',0,0, 2663.31,-6178.47,138.079,2.47837, 120,0,0),  -- Hobart Grapplehammer
(147006524,47210,1,16,4828,1,1,'236',0,0, 2667.1,-6175.61,138.925,6.19592, 120,0,0),   -- Air Defense Cannon
(147006525,47217,1,16,4828,1,1,'236',0,0, 2664.69,-6175.61,137.435,3.10669, 120,0,0);  -- Emergency Rampless Debarkation Device

-- 4. Phase 236 at the terminus (area 4828) from the check-in's acceptance until the flight is handed in, and for a
--    character that holds the flight quest (ours, as MoP: neither TDB says who gets 236). Area-bound:
--    a zone-wide phase id would hide the player's summons everywhere in Azshara from players in another state.
--    28849 has no objective and is complete on accept: taken (9) never holds for it, complete (28) does.
DELETE FROM `phase_definitions` WHERE `zoneId` = 16 AND `entry` = 50;
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(16,50,0,'236',0,0,0,16,'Azshara - Southern Rocketway Terminus: Twilight Highlands Horde Zeppelin Event (Twilight Skies 28849 / 26388)');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 16 AND `SourceEntry` = 50;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
  `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,16,50,0,0,23,0,4828,0,0,0,0,'','Zeppelin event - at the Southern Rocketway Terminus'),
(23,16,50,0,0,28,0,28849,0,0,0,0,'','Zeppelin event - Twilight Skies (check-in) complete'),
(23,16,50,0,0,8,0,26388,0,0,1,0,'','Zeppelin event - and Twilight Skies (flight) not rewarded'),
(23,16,50,0,1,23,0,4828,0,0,0,0,'','Zeppelin event - at the Southern Rocketway Terminus'),
(23,16,50,0,1,8,0,28849,0,0,0,0,'','Zeppelin event - Twilight Skies (check-in) rewarded'),
(23,16,50,0,1,8,0,26388,0,0,1,0,'','Zeppelin event - and Twilight Skies (flight) not rewarded'),
(23,16,50,0,2,23,0,4828,0,0,0,0,'','Zeppelin event - at the Southern Rocketway Terminus'),
(23,16,50,0,2,9,0,26388,0,0,0,0,'','Zeppelin event - or Twilight Skies (flight) in the log'),
(23,16,50,0,3,23,0,4828,0,0,0,0,'','Zeppelin event - at the Southern Rocketway Terminus'),
(23,16,50,0,3,28,0,26388,0,0,0,0,'','Zeppelin event - or Twilight Skies (flight) complete, not handed in');

-- 5. The pre-flight script: one text group per line (Loudspeaker = broadcast id - 47302, Hobart - 47308, Greely - 47336).
DELETE FROM `creature_text` WHERE `CreatureID` IN (47206,47208,47209);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(47206,0,0,'Zeppelin arrival in six minutes.',12,0,100,0,0,22491,47302,0,0,0,'Loudspeaker - pre-flight demonstration'),
(47206,1,0,'Zeppelin arrival in five minutes.',12,0,100,0,0,22491,47303,0,0,0,'Loudspeaker - pre-flight demonstration'),
(47206,2,0,'Zeppelin arrival in four minutes.',12,0,100,0,0,22491,47304,0,0,0,'Loudspeaker - pre-flight demonstration'),
(47206,3,0,'Zeppelin arrival in three minutes.',12,0,100,0,0,22491,47305,0,0,0,'Loudspeaker - pre-flight demonstration'),
(47206,4,0,'Zeppelin arrival in two minutes.',12,0,100,0,0,22491,47306,0,0,0,'Loudspeaker - pre-flight demonstration'),
(47206,5,0,'Zeppelin arrival in one minute. One minute.',12,0,100,0,0,22491,47307,0,0,0,'Loudspeaker - pre-flight demonstration'),
(47208,0,0,'Not a penny was wasted on comfort or personal safety! ',12,0,100,4,0,0,47336,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,1,0,'We bent the crap outta them!',12,0,100,5,0,0,47337,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,2,0,'We passed the savings on to us.',12,0,100,273,0,0,47338,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,3,0,'Ask yourself: what good is a "safety" valve if it keeps going off? That doesn''t sound very safe to me.',12,0,100,6,0,0,47339,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,4,0,'Tell ''em about the engines, boss.',12,0,100,273,0,0,47340,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,5,0,'We call it "Doom Juice."',12,0,100,1,0,0,47341,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,6,0,'Even verbal.',12,0,100,273,0,0,47342,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,7,0,'To ensure a rapid crew response in the event of a fire, fuel storage has been moved away from the crew quarters and placed beneath the passenger compartment.',12,0,100,1,0,0,47343,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,8,0,'In the unlikely event of a water "landing," please reach under your seat cushion where a cyanide capsule has been located for your convenience.',12,0,100,1,0,0,47344,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,9,0,'For those of you allergic to almonds, our cyanide capsules come in an assortment of flavors.',12,0,100,273,0,0,47345,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,10,0,'You''ll also find a complementary bag of peanuts.',12,0,100,1,0,0,47346,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,11,0,'Nothing keeps a fleet of combustible dirigibles safer than randomly flinging molten metal in every conceivable direction!',12,0,100,4,0,0,47347,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,12,0,'With Pleasure!',12,0,100,273,0,0,47348,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,13,0,'I can hit my house from here!',12,0,100,5,0,0,47349,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,14,0,'No.',12,0,100,6,0,0,47350,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,15,0,'Maybe.',12,0,100,0,0,0,47351,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,16,0,'A little.',12,0,100,0,0,0,47352,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,17,0,'We call them "Emergency Rampless Debarkation Devices."',12,0,100,1,0,0,47353,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,18,0,'Oh hells no! Those things are death-traps!',12,0,100,5,0,0,47354,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,19,0,'From all of us at Bilgewater Harbor...',12,0,100,1,0,0,47355,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47208,20,0,'Have fun storming the Highlands!',12,0,100,3,0,0,47356,0,0,0,'Assistant Greely - pre-flight demonstration'),
(47209,0,0,'Boarding the Spear of Durotar, are we? You are to be envied, Horde marine!',12,0,100,1,0,0,47308,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,1,0,'You are about to rip the horizon a new sky-hole aboard a sensational new era in aeronautical innovation. ',12,0,100,273,0,0,47309,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,2,0,'It''s been recklessly engineered with a merciless disregard for both budgetary concerns and those cumbersome, inefficient "laws of physics."',12,0,100,5,0,0,47310,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,3,0,'While you wait for its arrival, my assistant and I will momentarily demonstrate some of the features of this remarkable aircraft.',12,0,100,1,0,0,47311,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,4,0,'As you know, air weighs nothing. So to create a lighter-than-air vessel, we had to bend a few rules.',12,0,100,1,0,0,47312,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,5,0,'The Spear of Durotar is filled to the bursting point with combustible, super-heated gas.',12,0,100,273,0,0,47313,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,6,0,'Bilgewater engineers have taken advantage of its inherent high-altitude instability and resultant low-cost.',12,0,100,1,0,0,47314,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,7,0,'We''ve mitigated the explosive instability of the gas by putting it under IMMENSE pressure.',12,0,100,1,0,0,47315,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,8,0,'Doing so required the removal of a number of safety valves that kept erupting. ',12,0,100,274,0,0,47316,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,9,0,'Oh my, yes. In order to maximize both range and payload, we''ve concocted an unorthodox blend of rocket fuels for the state-of-the-art engines.',12,0,100,25,0,0,47317,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,10,0,'It is so energy-dense as to combust at the slightest provocation.',12,0,100,273,0,0,47318,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,11,0,'This stuff is so volatile, it probably shouldn''t be moved. Much less... flown.',12,0,100,274,0,0,47319,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,12,0,'Your course today will take you directly across the great sea.',12,0,100,1,0,0,47320,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,13,0,'An enormous, unforgiving expanse of pounding grey waves, freezing temperatures, and ravenous sea life.',12,0,100,274,0,0,47321,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,14,0,'Trust me, friend, a rapid pill-induced death is far preferable to the long, agonizing process of hypothermia and subsequent dismemberment by sharks.',12,0,100,1,0,0,47322,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,15,0,'Don''t ask how we know what they taste like.',12,0,100,6,0,0,47323,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,16,0,'Should your zeppelin be attacked en-route, panic is inadvisable.',12,0,100,274,0,0,47324,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,17,0,'Instead, look for a number of deck-mounted flak cannons positioned for just such an emergency.',12,0,100,1,0,0,47325,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,18,0,'Greely, show them how the guns work.',12,0,100,25,0,0,47326,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,19,0,'Simply aim and pull the trigger. Or don''t aim. I wash my hands of the whole thing.',12,0,100,1,0,0,47327,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,20,0,'Greely, you''re not randomly firing that thing into Bilgewater Port, are you?',12,0,100,6,0,0,47328,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,21,0,'In the unlikely event that a catastrophic failure does not instantly kill everyone aboard...',12,0,100,1,0,0,47329,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,22,0,'...a number of parachutes will appear along the railings.',12,0,100,273,0,0,47330,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,23,0,'Simply grab a nearby parachute to be vaulted clear of the burning zeppelin. Hopefully onto dry land.',12,0,100,1,0,0,47331,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,24,0,'Greely, would you like to demonstrate how our parachutes work?',12,0,100,6,0,0,47332,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,25,0,'Very well then. I see that the Spear of Durotar has almost arrived.',12,0,100,1,0,0,47333,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,26,0,'Your safety and well-being are no longer any concern of mine.',12,0,100,274,0,0,47334,0,0,0,'Hobart Grapplehammer - pre-flight demonstration'),
(47209,27,0,'Have fun storming the Highlands!',12,0,100,3,0,0,47335,0,0,0,'Hobart Grapplehammer - pre-flight demonstration');
