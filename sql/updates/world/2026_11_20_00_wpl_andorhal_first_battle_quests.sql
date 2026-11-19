-- Western Plaguelands, the first battle for Andorhal: Scholomancer, Araj the Summoner and Brute Strength are offered only after The
-- Endless Flow, all three can be held together, and Victory, For Now needs all three handed in (both factions). Koltira Deathweaver is
-- flagged for PvP like the other faction quest NPCs of the town.
-- Legion before: Horde Scholomancer 26924 and Brute Strength 27117, Alliance Scholomancer 27162 and Brute Strength 27163 had
-- PrevQuestID 0 (offered at once, before The Endless Flow); the three quests before each Victory, For Now had ExclusiveGroup 0, so
-- Victory, For Now 26926 / 27165 opened after any one of them (Player::SatisfyQuestPreviousQuest: a positive prev quest rewarded with
-- ExclusiveGroup >= 0 is enough). Koltira 44452's template addon had bytes2 1 (no PvP byte) where Thassarian, Jearl Donald, Lindsay
-- Ravensun, Lang Loosegrip and Lurid have 257.
-- Sourced: both TDBs (4.4.2, 12.1.0) give 26924/26925 and 27162/27163 PrevQuestID 26922 / 27161 and the three quests NextQuestID
-- 26926 / 27165 with one exclusive group each (26924 / 27162); warcraft.wiki.gg Western Plaguelands storyline "All of the following"
-- before Victory, For Now; Wowhead (MoP Classic) series "1. The Endless Flow 2. Scholomancer, Araj the Summoner, Brute Strength
-- 3. Victory, For Now" (Brute Strength 27117 has PrevQuestID 0 in both TDBs; MoP 72d863ae put it after The Endless Flow from the
-- series). Koltira: TDB 4.4.2 and 12.1.0 creature_template_addon 44452 PvPFlags 1, sheath 1. MoP 72d863ae, 449453c6, b214b765.
-- Ours (as MoP): the negative sign of the groups. In Legion (as in TrinityCore) a positive group lets a player take only one quest of
-- the group (SatisfyQuestExclusiveGroup); a negative one lets him hold all three and makes the quest after them need every member
-- rewarded (SatisfyQuestPreviousQuest, "each-from-all exclusive group"). The Alliance Araj 27164 already had PrevQuestID 27161 in
-- Legion and the Horde Araj 26925 PrevQuestID 26922; both keep them.
-- Overwrites quest_template_addon: 26924/27117 PrevQuestID 0 -> 26922, 27162/27163 PrevQuestID 0 -> 27161; ExclusiveGroup 0 -> -26924
-- on 26924/26925/27117 and 0 -> -27162 on 27162/27163/27164; creature_template_addon 44452 bytes2 1 -> 257. Removes none.
UPDATE `quest_template_addon` SET `PrevQuestID` = 26922 WHERE `ID` IN (26924,27117);
UPDATE `quest_template_addon` SET `PrevQuestID` = 27161 WHERE `ID` IN (27162,27163);
UPDATE `quest_template_addon` SET `ExclusiveGroup` = -26924 WHERE `ID` IN (26924,26925,27117);
UPDATE `quest_template_addon` SET `ExclusiveGroup` = -27162 WHERE `ID` IN (27162,27163,27164);
UPDATE `creature_template_addon` SET `bytes2` = 257 WHERE `entry` = 44452;
-- Jearl Donald 44462 greets with his own text again (gossip menu 12507, npc_text 17593, both in Legion): Legion's template had
-- gossip_menu_id 0 (UWOW left 0 on many quest givers whose menus exist); TDB 12.1.0 creature_template_gossip (44462, 12507).
-- Koltira 44452 stays at 0: no TDB names a menu for him (MoP's 11895 is Thassarian's). Overwrites gossip_menu_id 0 -> 12507.
UPDATE `creature_template` SET `gossip_menu_id` = 12507 WHERE `entry` = 44462;
