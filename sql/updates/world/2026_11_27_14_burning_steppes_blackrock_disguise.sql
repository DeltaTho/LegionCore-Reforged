-- Burning Steppes: the Blackrock Disguise (item 63357 -> 89261) puts each race in its own costume, comes off whole, and can no
-- longer be put on after Locked and Loaded (28327 / 28453).
--
-- Before: 89261 cast only the orc pair 89253 / 89254 (gender-gated), so every race wore the orc mask; nothing linked the removal of
-- 89261 to the race aura, so Unmask Effect 89594 and Remove Blackrock Disguise 90365 (both REMOVE_AURA 89261) left the race aura and
-- its forced reaction to the Blackrock behind (the hovel stayed friendly after an unmask or the 28286 hand-in).
-- Now: 89261 casts all eight race auras; source-17 conditions keep the one for the player's race and sex (the seven others fail
-- CheckCast silently: triggered casts report SPELL_FAILED_DONT_REPORT, Spell.cpp:3887). Race groups follow Legion's own costume
-- quests (AllowableRaces of 28202-28205 / 28428-28431, = TDB 12.1): orc = Human, Orc, Dwarf, Undead, Void Elf; ogre = Tauren,
-- Draenei, Worgen, Pandaren, Highmountain, Lightforged; goblin = Gnome, Goblin; troll = Night Elf, Troll, Blood Elf, Nightborne.
-- The even spell id of each pair is the female costume (SpellVisualKit mask items, MoP dossier S2).
-- Removal both ways: race aura removed -> 89261 removed (Legion had it for 89253 / 89254 only) and 89261 removed -> race auras
-- removed (new). Loop-free: Unit::_UnapplyAura erases the aura before HandleAuraSpecificMods runs the -id links (Unit.cpp:4822, 4895).
-- After Locked and Loaded: CONDITION_QUESTREWARDED negated, both factions (Legion's QUESTREWARDED is a plain status check, so no
-- ConditionValue3 trick is needed); the client shows SPELL_FAILED_CASTER_AURASTATE ("You can't do that yet"; ours: Legion's
-- conditions have no ErrorType column, the sources say "You can't do that right now").
-- Replaces Legion's conditions 17/89253 and 17/89254 gender rows and spell_linked_spell 89261->89253, 89261->89254,
-- -89253->-89261, -89254->-89261: re-inserted below with the same values, as part of the full set.
-- Sourced: race groups, genders, removal on unmask / hand-in, no disguise after Locked and Loaded (MoP S2 D2, D12-D14).
-- Ported-From: MoP 5.4.8 58f1b690 (027bfea5 not needed in Legion).

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry` BETWEEN 89253 AND 89261;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,89253,0,0,16,0,268435479,0,0,0,0,'','Blackrock Orc Disguise (Male) - Human, Orc, Dwarf, Undead, Void Elf'),
(17,0,89253,0,0,20,0,0,0,0,0,0,'','Blackrock Orc Disguise (Male) - male'),
(17,0,89254,0,0,16,0,268435479,0,0,0,0,'','Blackrock Orc Disguise (Female) - Human, Orc, Dwarf, Undead, Void Elf'),
(17,0,89254,0,0,20,0,1,0,0,0,0,'','Blackrock Orc Disguise (Female) - female'),
(17,0,89255,0,0,16,0,731907104,0,0,0,0,'','Firegut Ogre Disguise (Male) - Tauren, Draenei, Worgen, Pandaren, Highmountain, Lightforged'),
(17,0,89255,0,0,20,0,0,0,0,0,0,'','Firegut Ogre Disguise (Male) - male'),
(17,0,89256,0,0,16,0,731907104,0,0,0,0,'','Firegut Ogre Disguise (Female) - Tauren, Draenei, Worgen, Pandaren, Highmountain, Lightforged'),
(17,0,89256,0,0,20,0,1,0,0,0,0,'','Firegut Ogre Disguise (Female) - female'),
(17,0,89257,0,0,16,0,320,0,0,0,0,'','Goblin Mercenary Disguise (Male) - Gnome, Goblin'),
(17,0,89257,0,0,20,0,0,0,0,0,0,'','Goblin Mercenary Disguise (Male) - male'),
(17,0,89258,0,0,16,0,320,0,0,0,0,'','Goblin Mercenary Disguise (Female) - Gnome, Goblin'),
(17,0,89258,0,0,20,0,1,0,0,0,0,'','Goblin Mercenary Disguise (Female) - female'),
(17,0,89259,0,0,16,0,67109512,0,0,0,0,'','Smolderthorn Troll Disguise (Male) - Night Elf, Troll, Blood Elf, Nightborne'),
(17,0,89259,0,0,20,0,0,0,0,0,0,'','Smolderthorn Troll Disguise (Male) - male'),
(17,0,89260,0,0,16,0,67109512,0,0,0,0,'','Smolderthorn Troll Disguise (Female) - Night Elf, Troll, Blood Elf, Nightborne'),
(17,0,89260,0,0,20,0,1,0,0,0,0,'','Smolderthorn Troll Disguise (Female) - female'),
(17,0,89261,0,0,8,0,28327,0,0,1,0,'','Blackrock Disguise - not after Locked and Loaded (Alliance)'),
(17,0,89261,0,0,8,0,28453,0,0,1,0,'','Blackrock Disguise - not after Locked and Loaded (Horde)');

DELETE FROM `spell_linked_spell` WHERE (`spell_trigger`=89261 AND `spell_effect` BETWEEN 89253 AND 89260 AND `type`=0)
  OR (`spell_trigger`=-89261 AND `spell_effect` BETWEEN -89260 AND -89253 AND `type`=0)
  OR (`spell_trigger` BETWEEN -89260 AND -89253 AND `spell_effect`=-89261 AND `type`=0);
INSERT INTO `spell_linked_spell` (`spell_trigger`,`spell_effect`,`type`,`comment`) VALUES
(89261,89253,0,'Blackrock Disguise - cast Blackrock Orc Disguise (Male)'),
(89261,89254,0,'Blackrock Disguise - cast Blackrock Orc Disguise (Female)'),
(89261,89255,0,'Blackrock Disguise - cast Firegut Ogre Disguise (Male)'),
(89261,89256,0,'Blackrock Disguise - cast Firegut Ogre Disguise (Female)'),
(89261,89257,0,'Blackrock Disguise - cast Goblin Mercenary Disguise (Male)'),
(89261,89258,0,'Blackrock Disguise - cast Goblin Mercenary Disguise (Female)'),
(89261,89259,0,'Blackrock Disguise - cast Smolderthorn Troll Disguise (Male)'),
(89261,89260,0,'Blackrock Disguise - cast Smolderthorn Troll Disguise (Female)'),
(-89261,-89253,0,'Blackrock Disguise removed - remove Blackrock Orc Disguise (Male)'),
(-89261,-89254,0,'Blackrock Disguise removed - remove Blackrock Orc Disguise (Female)'),
(-89261,-89255,0,'Blackrock Disguise removed - remove Firegut Ogre Disguise (Male)'),
(-89261,-89256,0,'Blackrock Disguise removed - remove Firegut Ogre Disguise (Female)'),
(-89261,-89257,0,'Blackrock Disguise removed - remove Goblin Mercenary Disguise (Male)'),
(-89261,-89258,0,'Blackrock Disguise removed - remove Goblin Mercenary Disguise (Female)'),
(-89261,-89259,0,'Blackrock Disguise removed - remove Smolderthorn Troll Disguise (Male)'),
(-89261,-89260,0,'Blackrock Disguise removed - remove Smolderthorn Troll Disguise (Female)'),
(-89253,-89261,0,'Blackrock Orc Disguise (Male) removed - remove Blackrock Disguise'),
(-89254,-89261,0,'Blackrock Orc Disguise (Female) removed - remove Blackrock Disguise'),
(-89255,-89261,0,'Firegut Ogre Disguise (Male) removed - remove Blackrock Disguise'),
(-89256,-89261,0,'Firegut Ogre Disguise (Female) removed - remove Blackrock Disguise'),
(-89257,-89261,0,'Goblin Mercenary Disguise (Male) removed - remove Blackrock Disguise'),
(-89258,-89261,0,'Goblin Mercenary Disguise (Female) removed - remove Blackrock Disguise'),
(-89259,-89261,0,'Smolderthorn Troll Disguise (Male) removed - remove Blackrock Disguise'),
(-89260,-89261,0,'Smolderthorn Troll Disguise (Female) removed - remove Blackrock Disguise');
