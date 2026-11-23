-- Badlands, Fuselight: every Dustbelcher Instructor drops the Instructor's Rod; Gina Gotgoods sells the Billy Goat Blaster DX only
-- after It's Goat Time, Baby.
--
-- When the Going Gets Tough, Cheat 27775: Legion's Instructor's Rod 62396 dropped from 72.7 % of the six Dustbelcher Instructors
--   46693 (quest-only). Both TDBs: 100 %. Wowhead's 77 % is flagged "progressive loot" (a chance that rises with failures), so no
--   fixed rate is certain; by the user's rule the less grindy value. QuestRequired stays 1.
-- It's Goat Time, Baby 27776: Gina Gotgoods 48067 sold the Billy Goat Blaster DX 65898 from the start. Sourced: Wowhead comment
--   2010-11-25 [+11] with a rated reply [+2] (sold "after you complete It's Goat Time, Baby"). Legion's vendor conditions are
--   source 25 (NPC_VENDOR; MoP's 23), SourceGroup the vendor, SourceEntry the item (ConditionMgr NpcVendorConditionContainerStore,
--   read by GetConditionsForNpcVendorEvent in the list and at purchase); 8 = QUESTREWARDED in both cores.
-- (Easily Swayed 27774's progress text, the third part of the MoP commit, is already in Legion: quest_request_items 27774.)
-- Ported-From: MoP 5.4.8 e1379a21 "DB/Quest: Fuselight progress text, rod drops and the Billy Goat Blaster DX"
-- Legion rows overwritten: creature_loot_template (46693, 62396).Chance 72.6924 -> 100 (reason above). No row removed.
-- Idempotent: absolute UPDATE, DELETE + INSERT.

UPDATE `creature_loot_template` SET `Chance` = 100 WHERE `Entry` = 46693 AND `Item` = 62396 AND `Reference` = 0;

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 25 AND `SourceGroup` = 48067 AND `SourceEntry` = 65898;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(25, 48067, 65898, 0, 0, 8, 0, 27776, 0, 0, 0, 0, '', 'Gina Gotgoods sells the Billy Goat Blaster DX once It''s Goat Time, Baby is rewarded');
