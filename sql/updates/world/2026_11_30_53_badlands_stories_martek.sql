-- Badlands, The Day that Deathwing Came: What Really Happened (27715): Martek's story. Accepting it puts the player on Martek's
-- Hog 46501 (vehicle 1191) at the camp in a blood rain, with Martek the Awesome and four admirers; the player picks one ("Hop in,
-- baby."), rides down the canyon under falling rocks, flies to the pillar where Deathwing stands, and Theldurin and a giant
-- Lucien interrupt (zone_badlands_stories.cpp, npc_badlands_martek_story).
--
-- Sourced: Vehicle 1191 (7.3.5 DB2; Legion's template had VehicleId 0), the button 87851 (wiki, comments), the summon points of
--   86675 (the hog at the camp), 87823-87826 (the admirers beside it), 87857 / 87858 (Theldurin on the pillar, Lucien at its foot)
--   as MoP and both TDBs (Legion had none, so every summon landed on the caster), the admirers' menu 12204 with "Hop in, baby."
--   (BroadcastText 47188, both TDBs) and their gossip flag (MoP's templates: npcflag 1; Legion had npcflag 0 and menu 0, and
--   Legion shows an option of type None only on a creature with UNIT_NPC_FLAG_GOSSIP), Punch Deathwing's target (its DB2 effect
--   is a nearby-entry target: 46471), the narration (BroadcastText 47198-47216, 47222-47230, 46595; the wiki gives the order).
--   Legion's sniffed groups stay: 47157 group 3 (47192, Theldurin's yell, used), 47123-47126 group 3 and 46501 group 4 (unused).
-- Ours (MoP's, user-tested there): the ScriptNames, the level-47 default of the hog, the text types, who says which goodbye.
-- Replaces Legion's creature_template 46501 VehicleId 0, level 1, spell1 0, empty ScriptName (no vehicle at all); the empty
--   ScriptName of 46497 / 47157 / 47163 / 47128 / 47129; 47123-47126 empty ScriptName, gossip_menu_id 0, npcflag 0. No Legion row
--   is deleted.

UPDATE `creature_template` SET `VehicleId` = 1191, `minlevel` = 47, `maxlevel` = 47, `spell1` = 87851, `AIName` = '', `ScriptName` = 'npc_badlands_martek_story' WHERE `entry` = 46501;
-- Martek the Awesome on the hog, Theldurin and the giant Lucien who interrupt: passive actors
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_badlands_tddc_actor' WHERE `entry` IN (46497, 47157, 47163);
-- the admirers: "Hop in, baby."
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_badlands_tddc_admirer', `gossip_menu_id` = 12204, `npcflag` = 1 WHERE `entry` IN (47123, 47124, 47125, 47126);
-- the falling rocks along the trench
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_badlands_tddc_cave_in_trigger' WHERE `entry` = 47128;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_badlands_tddc_cave_in_stalker' WHERE `entry` = 47129;

DELETE FROM `gossip_menu_option` WHERE `MenuID` = 12204 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`,
  `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12204, 0, 0, 'Hop in, baby.', 47188, 0, 0, 0, 0, '', 0, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 87912;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`,
  `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 87912, 0, 0, 31, 0, 3, 46471, 0, 0, 0, '', 'TDDC 3: Punch Deathwing hits Deathwing');

DELETE FROM `spell_target_position` WHERE `id` IN (86675, 87823, 87824, 87825, 87826, 87857, 87858);
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(86675, 0, -7130.3, -2710.17, 250.099, 5.41073),
(87823, 0, -7126.52, -2711.87, 249.745, 2.43473),
(87824, 0, -7129.13, -2713.53, 249.66, 2.03183),
(87825, 0, -7125.64, -2708.69, 250.138, 2.91761),
(87826, 0, -7133.02, -2713.64, 249.411, 1.13647),
(87857, 0, -6667.97, -3109.76, 341.231, 6.2502),
(87858, 0, -6653.37, -3209.68, 255.278, 6.2502);

DELETE FROM `creature_text` WHERE `CreatureID` = 46497 AND `GroupID` IN (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19);
DELETE FROM `creature_text` WHERE `CreatureID` IN (47123, 47124, 47125, 47126) AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`,
  `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(46497, 0, 0, 'The day that Deathwing came, blood rained from the skies.', 42, 0, 100, 0, 0, 0, 47198, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 1, 0, 'I believe I was showing my motorcycle to some hot babes at the time.', 42, 0, 100, 0, 0, 0, 47199, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 2, 0, 'After Deathwing appeared, they became quite frightened, but I only had room to rescue one of them.', 42, 0, 100, 0, 0, 0, 47200, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 3, 0, 'Obviously, I picked the orc.', 42, 0, 100, 0, 0, 0, 47201, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 4, 0, 'Obviously, I picked the human.', 42, 0, 100, 0, 0, 0, 47202, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 5, 0, 'Obviously, I picked the night elf.', 42, 0, 100, 0, 0, 0, 47203, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 6, 0, 'Obviously, I picked the blood elf.', 42, 0, 100, 0, 0, 0, 47204, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 7, 0, 'We rode off down the canyon, careful to avoid falling rocks.', 42, 0, 100, 0, 0, 0, 47205, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 8, 0, 'When I reached the end of the canyon, I remembered that my motorcycle could fly.', 42, 0, 100, 0, 0, 0, 47206, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 9, 0, 'That would have been helpful to know earlier.', 42, 0, 100, 0, 0, 0, 47207, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 10, 0, 'I flew to the top of the pillar located just north of the canyon.', 42, 0, 100, 0, 0, 0, 47208, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 11, 0, 'During the flight, I shared a tender moment with the lovely orc.', 42, 0, 100, 0, 0, 0, 47213, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 12, 0, 'During the flight, I shared a tender moment with the attractive human.', 42, 0, 100, 0, 0, 0, 47214, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 13, 0, 'During the flight, I shared a tender moment with the grateful young night elf.', 42, 0, 100, 0, 0, 0, 47215, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 14, 0, 'During the flight, I shared a tender moment with the strapping blood elf.', 42, 0, 100, 0, 0, 0, 47216, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 15, 0, 'Atop the pillar, I saw him: Deathwing.  The time for the ultimate confrontation had arrived.', 42, 0, 100, 0, 0, 0, 47209, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 16, 0, 'Hey, stop it Theldurin!  This is my story!', 42, 0, 100, 0, 0, 0, 47210, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 17, 0, 'Cut it out guys!  Quit interrupting!', 42, 0, 100, 0, 0, 0, 47211, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 18, 0, 'Fine.  You don''t get to hear about how I beat Deathwing in a knife fight.  Your loss.', 42, 0, 100, 0, 0, 0, 47212, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(46497, 19, 0, 'Hmm... I didn''t go this direction.  I think I''m telling the story wrong.', 42, 0, 100, 0, 0, 0, 46595, 0, 0, 0, 'Martek the Awesome (TDDC 3) - story'),
(47123, 0, 0, 'Woo hoo!  Martek picked me!', 12, 0, 100, 0, 0, 0, 47230, 0, 0, 0, 'Night Elf Admirer - picked'),
(47123, 1, 0, 'No!  I love you, Martek!', 12, 0, 100, 0, 0, 0, 47222, 0, 0, 0, 'Night Elf Admirer - left behind'),
(47123, 1, 1, 'Why?  Why are you leaving me?', 12, 0, 100, 0, 0, 0, 47223, 0, 0, 0, 'Night Elf Admirer - left behind'),
(47123, 1, 2, 'I loved you, Martek!', 12, 0, 100, 0, 0, 0, 47224, 0, 0, 0, 'Night Elf Admirer - left behind'),
(47123, 1, 3, 'I''m just happy to have known you while I lived, Martek.', 12, 0, 100, 0, 0, 0, 47225, 0, 0, 0, 'Night Elf Admirer - left behind'),
(47123, 1, 4, 'Goodbye, Martek.', 12, 0, 100, 0, 0, 0, 47226, 0, 0, 0, 'Night Elf Admirer - left behind'),
(47123, 1, 5, 'I can die in peace, knowing that my last few moments were with Martek.', 12, 0, 100, 0, 0, 0, 47228, 0, 0, 0, 'Night Elf Admirer - left behind'),
(47124, 0, 0, 'Woo hoo!  Martek picked me!', 12, 0, 100, 0, 0, 0, 47230, 0, 0, 0, 'Human Admirer - picked'),
(47124, 1, 0, 'No!  I love you, Martek!', 12, 0, 100, 0, 0, 0, 47222, 0, 0, 0, 'Human Admirer - left behind'),
(47124, 1, 1, 'Why?  Why are you leaving me?', 12, 0, 100, 0, 0, 0, 47223, 0, 0, 0, 'Human Admirer - left behind'),
(47124, 1, 2, 'I loved you, Martek!', 12, 0, 100, 0, 0, 0, 47224, 0, 0, 0, 'Human Admirer - left behind'),
(47124, 1, 3, 'I''m just happy to have known you while I lived, Martek.', 12, 0, 100, 0, 0, 0, 47225, 0, 0, 0, 'Human Admirer - left behind'),
(47124, 1, 4, 'Goodbye, Martek.', 12, 0, 100, 0, 0, 0, 47226, 0, 0, 0, 'Human Admirer - left behind'),
(47124, 1, 5, 'I can die in peace, knowing that my last few moments were with Martek.', 12, 0, 100, 0, 0, 0, 47228, 0, 0, 0, 'Human Admirer - left behind'),
(47125, 0, 0, 'Woo hoo!  Martek picked me!', 12, 0, 100, 0, 0, 0, 47230, 0, 0, 0, 'Orc Admirer - picked'),
(47125, 1, 0, 'No!  I love you, Martek!', 12, 0, 100, 0, 0, 0, 47222, 0, 0, 0, 'Orc Admirer - left behind'),
(47125, 1, 1, 'Why?  Why are you leaving me?', 12, 0, 100, 0, 0, 0, 47223, 0, 0, 0, 'Orc Admirer - left behind'),
(47125, 1, 2, 'I loved you, Martek!', 12, 0, 100, 0, 0, 0, 47224, 0, 0, 0, 'Orc Admirer - left behind'),
(47125, 1, 3, 'I''m just happy to have known you while I lived, Martek.', 12, 0, 100, 0, 0, 0, 47225, 0, 0, 0, 'Orc Admirer - left behind'),
(47125, 1, 4, 'Goodbye, Martek.', 12, 0, 100, 0, 0, 0, 47226, 0, 0, 0, 'Orc Admirer - left behind'),
(47125, 1, 5, 'I can die in peace, knowing that my last few moments were with Martek.', 12, 0, 100, 0, 0, 0, 47228, 0, 0, 0, 'Orc Admirer - left behind'),
(47126, 0, 0, 'Woo hoo!  Martek picked me!', 12, 0, 100, 0, 0, 0, 47230, 0, 0, 0, 'Blood Elf Admirer - picked'),
(47126, 1, 0, 'I''ll never forget that magical summer we shared, Martek.', 12, 0, 100, 0, 0, 0, 47229, 0, 0, 0, 'Blood Elf Admirer - left behind'),
(47126, 1, 1, 'No!  I love you, Martek!', 12, 0, 100, 0, 0, 0, 47222, 0, 0, 0, 'Blood Elf Admirer - left behind (Legion sniff: 47126 says 47225)'),
(47126, 1, 2, 'Why?  Why are you leaving me?', 12, 0, 100, 0, 0, 0, 47223, 0, 0, 0, 'Blood Elf Admirer - left behind (Legion sniff: 47126 says 47225)'),
(47126, 1, 3, 'I loved you, Martek!', 12, 0, 100, 0, 0, 0, 47224, 0, 0, 0, 'Blood Elf Admirer - left behind (Legion sniff: 47126 says 47225)'),
(47126, 1, 4, 'I''m just happy to have known you while I lived, Martek.', 12, 0, 100, 0, 0, 0, 47225, 0, 0, 0, 'Blood Elf Admirer - left behind (Legion sniff: 47126 says 47225)'),
(47126, 1, 5, 'Goodbye, Martek.', 12, 0, 100, 0, 0, 0, 47226, 0, 0, 0, 'Blood Elf Admirer - left behind (Legion sniff: 47126 says 47225)'),
(47126, 1, 6, 'I can die in peace, knowing that my last few moments were with Martek.', 12, 0, 100, 0, 0, 0, 47228, 0, 0, 0, 'Blood Elf Admirer - left behind (Legion sniff: 47126 says 47225)');
