-- Azshara, Profitability Scouting (24452) and In The Face! (14472): accepting 24452 puts the scout in stealth, and the
-- SFG fires only at an Enslaved Son of Arkkoroc.
-- Port of MoP (2026_12_16_25), adapted. The progress texts are already in Legion (sniffed, VerifiedBuild
-- 32305) and are not touched.

-- 1. Accepting 24452 puts the player in stealth (warcraft.wiki.gg Profitability Scouting, Notes). Legion's quest had
--    SourceSpellID 0 and a spell_area row (69744, quest_start 24452 incomplete, autocast) keyed on area 0, which
--    Player::SetQuestUpdate never evaluates (it only visits rows whose area equals the player's zone or area id).
--    Now: the quest handler casts SourceSpellID 69744 at accept (QuestHandler.cpp:223, 640; castable only in areas
--    1221 / 1233, group 2063, and Molotov stands in 1233); and Legion's own row is moved to zone 16 so that it works
--    as written: 69744 is a permanent aura (duration -1) and nothing else removes it, but with the row it ends when
--    24452 stops being incomplete (objective done at the statue, abandoned, rewarded) and comes back in the zone after
--    a relog while the quest is incomplete (spell_area auras are never saved).
UPDATE `quest_template_addon` SET `SourceSpellID` = 69744 WHERE `ID` = 24452;
UPDATE `spell_area` SET `area` = 16 WHERE `spell` = 69744 AND `area` = 0 AND `quest_start` = 24452 AND `quest_end` = 24452;

-- 2. The SFG 69743 (one shot) fires only at an Enslaved Son of Arkkoroc (item 49700 tooltip; Wowhead 14472
--    2011-05-28 [+4] "Invalid Target").
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 69743;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,69743,0,0,31,1,3,36868,0,0,0,'','SFG - the target must be an Enslaved Son of Arkkoroc');
