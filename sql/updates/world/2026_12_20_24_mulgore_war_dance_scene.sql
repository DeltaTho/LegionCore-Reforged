-- Mulgore, 24540 War Dance: Orno Grimtotem gives up below 80 %, Baine Bloodhoof comes in, two Grimtotem Ambushers spring up,
-- Baine war-stomps them dead, charges Orno, kills him and leaves (C++ in zone_mulgore.cpp: npc_orno_grimtotem,
-- npc_war_dance_baine, npc_grimtotem_ambusher; event brief A-EB1 in internal notes A-...md). Before: Legion played the
-- quest as a plain kill of a 5x-health elite (Orno's only row is Bloody Strike, TDB's), with no Baine and no scene.
-- Sourced: Wowhead 24540 comment 2010-11-24 [+40] (threshold below 800 of 990, line order, ambushers, War Stomp killing them,
-- charge to 1 hp, final blow), Orno comments 2010-11-26 [+8] and 2011-02-11 [+16] (Baine red but unattackable for the Alliance),
-- wiki "War Dance"; broadcast texts 36893-36917 / 42893-42894 with Baine's sounds 21166/21161/21162/21163 (hotfixes_legion);
-- spells 69847 War Stomp (SRC_AREA_ENTRY, needs a condition), 69827/69834 Grimtotem Ambush! (on Baine's template spell list).
-- Ours (as MoP 6d5c9de2): timings, Baine's entry point, credit at the give-up, 120 s failsafe, 60 s respawn, the War Stomp
-- condition's entry, Baine's template unit_flags 768 (IMMUNE_TO_PC | IMMUNE_TO_NPC: Legion's Unit::ClearInCombat restores
-- IMMUNE_TO_PC from the template, Unit.cpp ~15053).
-- Legion rows kept: Orno's SmartAI row 36931/0 (Bloody Strike) and AIName SmartAI stay (the ScriptName wins; the script casts
-- Bloody Strike itself); Baine 37058's inert SmartAI row (AIName empty) stays. Legion rows replaced: creature_template ScriptName ''
-- on 36931/37058/37062 and unit_flags 0 on 37058 (37058 has no spawn and nothing else summons it). Faction 104 stays on Baine
-- (both TDBs; hostile to the Alliance, so red). Idempotent. Lands together with the C++ (an unknown ScriptName logs an error).
UPDATE `creature_template` SET `ScriptName` = 'npc_orno_grimtotem' WHERE `entry` = 36931;
UPDATE `creature_template` SET `ScriptName` = 'npc_war_dance_baine', `unit_flags` = 768 WHERE `entry` = 37058;
UPDATE `creature_template` SET `ScriptName` = 'npc_grimtotem_ambusher' WHERE `entry` = 37062;

DELETE FROM `creature_text` WHERE `CreatureID` IN (36931, 37058);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(36931, 0, 0, 'I''ve had enough of this!', 12, 0, 100, 0, 0, 0, 36893, 0, 0, 0, 'Orno Grimtotem - War Dance - gives up'),
(36931, 1, 0, 'Baine! You''ve shown yourself! GET HIM!', 12, 0, 100, 22, 0, 0, 36896, 0, 0, 0, 'Orno Grimtotem - War Dance - calls the ambushers'),
(36931, 2, 0, 'You will die in shame like your pathetic father.', 12, 0, 100, 11, 0, 0, 36899, 0, 0, 0, 'Orno Grimtotem - War Dance - taunts Baine'),
(36931, 3, 0, 'This isn''t over, Baine...', 12, 0, 100, 0, 0, 0, 36917, 0, 0, 0, 'Orno Grimtotem - War Dance - at 1 health'),
(37058, 0, 0, 'So have I, Grimtotem.', 12, 0, 100, 0, 0, 21166, 36894, 0, 0, 0, 'Baine Bloodhoof - War Dance - arrives'),
(37058, 1, 0, 'It took a coward''s poison and the fury of Hellscream to bring my father down.', 12, 0, 100, 0, 0, 21161, 36900, 0, 0, 0, 'Baine Bloodhoof - War Dance - answers'),
(37058, 2, 0, 'WHAT CHANCE HAVE YOU?', 12, 0, 100, 0, 0, 21162, 36901, 0, 0, 0, 'Baine Bloodhoof - War Dance - War Stomp'),
(37058, 3, 0, 'It is for you.', 12, 0, 100, 0, 0, 21163, 36916, 0, 0, 0, 'Baine Bloodhoof - War Dance - final blow'),
(37058, 4, 0, 'We''re done here. Mulgore will no longer suffer the hatred of the Grimtotem.', 12, 0, 100, 0, 0, 0, 42893, 0, 0, 0, 'Baine Bloodhoof - War Dance - after Orno''s death'),
(37058, 5, 0, 'I will meet you again in Thunder Bluff.', 12, 0, 100, 0, 0, 0, 42894, 0, 0, 0, 'Baine Bloodhoof - War Dance - leaves');

-- War Stomp (Baine) hits only the Grimtotem Ambushers: with a condition list Legion's WorldObjectSpellTargetCheck decides by the
-- conditions alone (Spell.cpp ~10817-10825); without one, SRC_AREA_ENTRY hits every unit in range, the watching player included
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69847;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 69847, 0, 0, 31, 0, 3, 37062, 0, 0, 0, '', 'War Stomp (Baine, War Dance) hits only Grimtotem Ambusher');

-- The ambushers fight players who attack them: they scale with the zone like Orno and the zone's mobs (4-20)
DELETE FROM `creature_template_scaling` WHERE `Entry` = 37062;
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`, `VerifiedBuild`) VALUES
(37062, 4, 20, 0, 0, 0, NULL);
