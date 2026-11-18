-- The Battle for Andorhal: only one of the breadcrumbs to Andorhal can be held or done, per faction.
-- Legion before: ExclusiveGroup 0 on all eight, so a Horde player could take Darkcleric Marnal's 28508 (The Hinterlands),
-- 26920, 28575 Warchief's Command and 28750 together and hand in each at Koltira (Alliance: 27158, 28505 from Gryphon Master
-- Talonaxe, 28576 Hero's Call and 28749 at Thassarian), collecting every breadcrumb reward.
-- Sourced: TDB 4.4.2 and 1210 ExclusiveGroup 26920 on 26920/28508/28575/28750 and 27158 on 27158/28505/28576/28749 (MoP 9da17236).
-- Legion's SatisfyQuestExclusiveGroup: a positive group blocks a member once another is taken or rewarded (other team skipped).
-- One file for both factions (scopes B and C agreed one decision). Thassarian 44453 does not start 28505 in Legion: no change.
-- Overwrites Legion's quest_template_addon ExclusiveGroup 0 of these eight quests.
UPDATE `quest_template_addon` SET `ExclusiveGroup`=26920 WHERE `ID` IN (26920,28508,28575,28750);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=27158 WHERE `ID` IN (27158,28505,28576,28749);
