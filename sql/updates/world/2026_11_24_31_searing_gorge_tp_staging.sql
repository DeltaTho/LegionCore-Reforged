-- Searing Gorge: Oilfist, Hansel and Evonice leave Thorium Point, and Rendan the Iron Summit, from accepting Operation: Stir
-- the Cauldron 28052 until From Whence He Came 28062 is rewarded; their Slag Pit copies stand in for them
-- (2026_11_24_40, shipped in the same commit). Scrange stays at Thorium Point (his spawn addon, 2026_11_24_40).
-- Legion before: template addons 14625 auras '', 14627 / 14628 / 47393 auras NULL (bytes kept); no type-12 detection in zone 51.
-- Sourced: 82343 on the five templates (both TDBs); 88516 See Quest Invis 4 (type 12, AreaGroup 2804 = zone 51, 7.3.5 DB2); the
-- window (Wowhead 28052 2010-12-02 [+7]; 28064 2014-07-09). Ours (MoP): the spell_area rows, cross-keyed for Legion's
-- SetQuestUpdate (each row's quest_end = the other quest, any status 107), so a change of either quest re-checks both rows.
-- Replaces: creature_template_addon auras of 14625 / 14627 / 14628 / 47393.
UPDATE `creature_template_addon` SET `auras`='82343' WHERE `entry` IN (14625,14627,14628,47393);
DELETE FROM `spell_area` WHERE `spell`=88516 AND `area`=51;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(88516,51,28052,28062,0,0,0,0,2,1,1,107),
(88516,51,28062,28052,0,0,0,0,2,1,64,107);
