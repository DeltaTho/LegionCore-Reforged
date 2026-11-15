-- Hillsbrad Foothills, Brazie's Farmstead: Brazie the Botanist's "Plants vs. Ghouls" minigame (zone_hillsbrad_brazie.cpp).
-- Accepting one of Brazie's quests makes the player cast Create Botanist's Vehicle (91683, summons 49176 with SummonProperties
-- 3035) and ride Brazie, who plants on 40 lawn spots while zombies walk down five lanes. Legion before this file: no AI, script,
-- gossip, conditions, spellclicks or texts for any actor, Brazie's vehicle had VehicleId 0 (the summon was dropped), and Basic
-- Botany 28733, Flower Power 28617, Ghouls Hate My Grains 28744, Someone Setup the Pumpkin Bomb 28747, Lawn of the Dead 28748
-- and Tending the Garden 28751 could not be completed (credits 49189, 49542, 49553, 49561, 49627, 49626 given by nothing).
-- Ported from MoP 986_74 (b179e298) and the MoP actor rows it relies on (TCPP custom_2018_06_22_00_world.sql); every value
-- below is MoP's unless the comment says Legion.

-- Brazie the Botanist (49687): accepting any of his quests starts the game (script); ours (MoP): his gossip option restarts it
-- while one of his quests is in progress and no game runs. Legion: gossip_menu_id was 0. MoP's text for menu 12590 is a
-- "Missing npc_text" placeholder (17706, no row in Legion; the TDBs have no menu 12590): the menu shows the generic greeting
-- npc_text 68 ("Greetings, $n.", broadcast text 50429, frFR in hotfixes), already used by 20 Legion menus.
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_brazie_the_botanist', `gossip_menu_id`=12590 WHERE `entry`=49687;
DELETE FROM `gossip_menu` WHERE `MenuID`=12590 AND `TextID`=68;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (12590,68);
DELETE FROM `gossip_menu_option` WHERE `MenuID`=12590 AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(12590,0,0,'We need to give this another try.',50035,0,0,0,0,'',0,0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup`=12590 AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12590,0,0,0,9,0,28733,0,0,0,0,'','Brazie the Botanist - Show option while Basic Botany is in progress'),
(15,12590,0,0,0,1,0,91683,1,0,1,0,'','Brazie the Botanist - Show option while no game runs'),
(15,12590,0,0,1,9,0,28617,0,0,0,0,'','Brazie the Botanist - Show option while Flower Power is in progress'),
(15,12590,0,0,1,1,0,91683,1,0,1,0,'','Brazie the Botanist - Show option while no game runs'),
(15,12590,0,0,2,9,0,28744,0,0,0,0,'','Brazie the Botanist - Show option while Ghouls Hate My Grains is in progress'),
(15,12590,0,0,2,1,0,91683,1,0,1,0,'','Brazie the Botanist - Show option while no game runs'),
(15,12590,0,0,3,9,0,28747,0,0,0,0,'','Brazie the Botanist - Show option while Someone Setup the Pumpkin Bomb is in progress'),
(15,12590,0,0,3,1,0,91683,1,0,1,0,'','Brazie the Botanist - Show option while no game runs'),
(15,12590,0,0,4,9,0,28748,0,0,0,0,'','Brazie the Botanist - Show option while Lawn of the Dead is in progress'),
(15,12590,0,0,4,1,0,91683,1,0,1,0,'','Brazie the Botanist - Show option while no game runs'),
(15,12590,0,0,5,9,0,28751,0,0,0,0,'','Brazie the Botanist - Show option while Tending the Garden is in progress'),
(15,12590,0,0,5,1,0,91683,1,0,1,0,'','Brazie the Botanist - Show option while no game runs');

-- Spell scripts. Ours (MoP): only the game's own player picks up its suns and seed sacks. Legion: Plague Gas and Pumpkin
-- Explosion hit only the actors of the caster's game (creatures see other players' personal summons in Legion).
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_brazie_pick_up','spell_brazie_create_botanists_vehicle','spell_brazie_summon_plant','spell_brazie_spit','spell_brazie_game_area');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(91687,'spell_brazie_pick_up'),(92434,'spell_brazie_pick_up'),(92339,'spell_brazie_pick_up'),
(91683,'spell_brazie_create_botanists_vehicle'),
(91649,'spell_brazie_summon_plant'),(91646,'spell_brazie_summon_plant'),(92440,'spell_brazie_summon_plant'),
(91704,'spell_brazie_summon_plant'),(91710,'spell_brazie_summon_plant'),(92157,'spell_brazie_summon_plant'),
(91748,'spell_brazie_spit'),(92441,'spell_brazie_spit'),
(92084,'spell_brazie_game_area'),(92159,'spell_brazie_game_area');

-- Brazie the Botanist (49176, the vehicle): Vehicle 1382 (7.3.5 DB2: seat 9260, PowerDisplay 166 Sun Power, so no MoP unit_class
-- trick; the seat can control, so the core charms the vehicle to its rider and sends the bar); no client-side power
-- regeneration (MoP/TCPP unit_flags2 0): Solar Power only comes from the suns.
UPDATE `creature_template` SET `VehicleId`=1382, `unit_flags2`=0, `ScriptName`='npc_brazie_the_botanist_vehicle' WHERE `entry`=49176;
-- Fertilize-o-tron 2000 (TCPP level, flags; MoP speed)
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `unit_flags`=256, `speed_walk`=0.8, `ScriptName`='npc_brazie_fertilize_o_tron_2000' WHERE `entry`=49192;
-- Spitter Target, Goal Marker, Place it here!, Solar Power, Freezya Seeds, Strangler Vine Seeds
UPDATE `creature_template` SET `ScriptName`='npc_brazie_vehicle_notifier' WHERE `entry` IN (49385,49210,51098,49194,49604,49560);
-- Empty Spot: the spot turns into the plant by UpdateEntry (TCPP level, flags, attack time)
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `unit_flags`=256, `baseattacktime`=500, `RegenHealth`=0, `ScriptName`='npc_brazie_spot' WHERE `entry`=49190;
-- Spitter, Freezya (TCPP); Sunflower (TCPP), Rocknut, Strangler Vine, Pumpkin Bomb (ours). Level 20 also sets Venom Spit's and
-- Freezya Blast's level damage; the plants' health is set by the script (Legion balance).
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `unit_flags`=256, `faction`=2263, `baseattacktime`=500, `RegenHealth`=0 WHERE `entry` IN (49200,49618);
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `unit_flags`=256, `faction`=2263, `RegenHealth`=0 WHERE `entry` IN (49193,49205,49207,49474);
-- Zombie, Ghoul (TCPP: level 20, walk 0.4 and 0.8 = 1 and 2 yards a second); Abomination, Warden Stillwater (ours, MoP). Legion
-- balance: their swings come from dmg_multiplier (Legion applies no runtime weapon damage): MoP's swing after a level-20 plant's
-- armor (zombie 61, ghoul 115, abomination 151, Stillwater 187 on MoP) times 3 like every actor's health, against Legion's
-- level-20 swing after armor (25.3 per point of multiplier), times 0.8 because Legion lands more of their swings than MoP's
-- same-level creatures did (MoP: misses, dodges, parries): a summon's swing is rolled with its summoner's chances (the player:
-- no miss against a lower-level plant, the player's crit; Unit.cpp CalculateMeleeDamage/GetUnitMissChance) and a plant has no
-- dodge or parry of its own. The 0.8 is an estimate: play-test a zombie's and a ghoul's bites against a Rocknut.
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `unit_flags`=256, `speed_walk`=0.4, `dmg_multiplier`=5.8, `RegenHealth`=0, `ScriptName`='npc_brazie_zombie' WHERE `entry`=49209;
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `unit_flags`=256, `speed_walk`=0.8, `dmg_multiplier`=10.9, `RegenHealth`=0, `ScriptName`='npc_brazie_zombie' WHERE `entry`=49232;
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `unit_flags`=256, `speed_walk`=0.4, `dmg_multiplier`=14.4, `RegenHealth`=0, `ScriptName`='npc_brazie_zombie' WHERE `entry`=49694;
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `unit_flags`=256, `speed_walk`=0.4, `dmg_multiplier`=17.8, `RegenHealth`=0, `ScriptName`='npc_brazie_zombie' WHERE `entry`=49819;
-- Obelisk (ours)
UPDATE `creature_template` SET `minlevel`=20, `maxlevel`=20, `unit_flags`=256, `RegenHealth`=0, `ScriptName`='npc_brazie_obelisk' WHERE `entry`=49911;

DELETE FROM `creature_template_addon` WHERE `entry` IN (51098,49194,49604,49560);
INSERT INTO `creature_template_addon` (`entry`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`) VALUES
(51098,0,0,0,1,0,'94025'),        -- Place it here!: Highlight (DND)
(49194,0,0,0,1,0,'91707'),        -- Solar Power: Sun Sphere
(49604,0,0,0,1,0,'92373 92406'),  -- Freezya Seeds: Sack Visual, Cosmetic - Loot Sparkles
(49560,0,0,0,1,0,'92373 92406');  -- Strangler Vine Seeds (ours)

-- Reach of the plants and zombies (TCPP); ours: Strangler Vine, Pumpkin Bomb, Broken Rocknut; Abomination and Stillwater smaller.
-- 36870 (Strangler Vine) is also Displayid1 of 80872 Exposition Vine, which has no spawn in world_legion: no other unit changes.
-- 36407 (Spitter) is also Displayid2 of 129713 "Empty Spot" in creature_template_wdb only (no template row, no spawn).
-- 36401 (Solar Power, the seed sacks, Place it here!; also 50067 Fertilizer, unspawned): MoP's reach 200, so the suns and sacks can
-- be clicked from the vehicle anywhere on the lawn.
UPDATE `creature_model_info` SET `CombatReach`=3, `BoundingRadius`=1.05 WHERE `DisplayID` IN (36407,36888,36890,36557,36891,36889,36870,36494,36607);
UPDATE `creature_model_info` SET `CombatReach`=1.33, `BoundingRadius`=0.4655 WHERE `DisplayID`=37155;
UPDATE `creature_model_info` SET `CombatReach`=3, `BoundingRadius`=1.5 WHERE `DisplayID` IN (36886,36650);
UPDATE `creature_model_info` SET `CombatReach`=200, `BoundingRadius`=1 WHERE `DisplayID`=36401;

-- Spell targets. TCPP: Plant Spitter, Sunflower and Freezya hit an Empty Spot; Plague Gas (the lawnmower) hits zombies, ghouls,
-- sunflowers, spitters and freezyas in its lane. Ours (MoP): the other plant spells on Empty Spots, Plague Gas also on abominations,
-- obelisks, rocknuts, vines and pumpkins (not Warden Stillwater), the drops and Warden Stillwater at the nearest lane end (Spitter
-- Target; TCPP's Freezya sack targeted Brazie 49176), Pumpkin Explosion on the undead and obelisks. Source 13 SourceGroup is the effect mask; condition 31 OBJECT_ENTRY_GUID (TypeID 3 unit).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry` IN (91649,91646,92440,91704,91710,92157,92084,92340,92435,92767,92159);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,2,91649,0,0,31,0,3,49190,0,0,0,'','Plant Spitter - Target Empty Spot'),
(13,2,91646,0,0,31,0,3,49190,0,0,0,'','Plant Sunflower - Target Empty Spot'),
(13,2,92440,0,0,31,0,3,49190,0,0,0,'','Plant Freezya - Target Empty Spot'),
(13,2,91704,0,0,31,0,3,49190,0,0,0,'','Plant Rocknut - Target Empty Spot'),
(13,2,91710,0,0,31,0,3,49190,0,0,0,'','Plant Strangler Vine - Target Empty Spot'),
(13,2,92157,0,0,31,0,3,49190,0,0,0,'','Plant Pumpkin Bomb - Target Empty Spot'),
(13,1,92084,0,0,31,0,3,49209,0,0,0,'','Plague Gas - Target Zombie'),
(13,1,92084,0,1,31,0,3,49232,0,0,0,'','Plague Gas - Target Ghoul'),
(13,1,92084,0,2,31,0,3,49694,0,0,0,'','Plague Gas - Target Abomination'),
(13,1,92084,0,3,31,0,3,49911,0,0,0,'','Plague Gas - Target Obelisk'),
(13,2,92084,0,0,31,0,3,49193,0,0,0,'','Plague Gas - Target Sunflower'),
(13,2,92084,0,1,31,0,3,49200,0,0,0,'','Plague Gas - Target Spitter'),
(13,2,92084,0,2,31,0,3,49618,0,0,0,'','Plague Gas - Target Freezya'),
(13,2,92084,0,3,31,0,3,49205,0,0,0,'','Plague Gas - Target Rocknut'),
(13,2,92084,0,4,31,0,3,49207,0,0,0,'','Plague Gas - Target Strangler Vine'),
(13,2,92084,0,5,31,0,3,49474,0,0,0,'','Plague Gas - Target Pumpkin Bomb'),
(13,1,92340,0,0,31,0,3,49385,0,0,0,'','Create Random Strangler Vine - Target Spitter Target'),
(13,1,92435,0,0,31,0,3,49385,0,0,0,'','Create Random Freezya Sack - Target Spitter Target'),
(13,1,92767,0,0,31,0,3,49385,0,0,0,'','Create Warden Stillwater - Target Spitter Target'),
(13,1,92159,0,0,31,0,3,49209,0,0,0,'','Pumpkin Explosion - Target Zombie'),
(13,1,92159,0,1,31,0,3,49232,0,0,0,'','Pumpkin Explosion - Target Ghoul'),
(13,1,92159,0,2,31,0,3,49694,0,0,0,'','Pumpkin Explosion - Target Abomination'),
(13,1,92159,0,3,31,0,3,49819,0,0,0,'','Pumpkin Explosion - Target Warden Stillwater'),
(13,1,92159,0,4,31,0,3,49911,0,0,0,'','Pumpkin Explosion - Target Obelisk'),
(13,2,92159,0,0,31,0,3,49209,0,0,0,'','Pumpkin Explosion - Target Zombie'),
(13,2,92159,0,1,31,0,3,49232,0,0,0,'','Pumpkin Explosion - Target Ghoul'),
(13,2,92159,0,2,31,0,3,49694,0,0,0,'','Pumpkin Explosion - Target Abomination'),
(13,2,92159,0,3,31,0,3,49819,0,0,0,'','Pumpkin Explosion - Target Warden Stillwater'),
(13,2,92159,0,4,31,0,3,49911,0,0,0,'','Pumpkin Explosion - Target Obelisk');

-- Solar Power and the seed sacks are picked up by clicking them from the vehicle (cast flags 1: the clicker casts, untriggered, so
-- spell_brazie_pick_up's CheckCast gates it; the three spells are castable while mounted, which a passenger needs on this seat).
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` IN (49194,49604,49560);
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`,`add_npc_flag`) VALUES
(49194,91687,1,0,1),
(49604,92434,1,0,1),
(49560,92339,1,0,1);

-- TCPP's texts of the vehicle, whispered to the player alone (raid boss whisper, 42). Legion has no personal text range: the lost
-- game emote (TCPP 41, raid boss emote, heard by everyone near) becomes a raid boss whisper too, still shown in the middle of the
-- screen with its sound. Warden Stillwater's lines (49986, 49987) are said to the player alone by the script, without rows.
-- frFR: every row has a BroadcastTextID with a frFR text in hotfixes.
DELETE FROM `creature_text` WHERE `CreatureID`=49176 AND `GroupID` IN (0,1,2);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(49176,0,0,'You gained Freeza seeds!',42,0,100,0,0,0,49686,0,0,0,'Brazie the Botanist to Player'),
(49176,1,0,'You gained Strangler Vine seeds!',42,0,100,0,0,0,49630,0,0,0,'Brazie the Botanist to Player'),
(49176,2,0,'Zombies ate your brains!',42,0,100,0,0,14560,49692,0,0,0,'Brazie the Botanist to Player');
