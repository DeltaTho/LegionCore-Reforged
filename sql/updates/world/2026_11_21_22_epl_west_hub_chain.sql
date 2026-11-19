-- Eastern Plaguelands, the order of the west hubs' quests (Thondroril River, Crown Guard Tower, Light's Shield Tower).
--
-- Legion's prerequisites follow TrinityCore: a quest's previous quests are its PrevQuestID and every quest naming it as
-- NextQuestID; any one rewarded is enough unless that one has a negative ExclusiveGroup, then all of the group are needed.
--
--  * Greasing the Wheel (27369): PrevQuestID was 0, so cocooned Gidwin (a starter of 27369 in Legion, as in both TDBs) offered it
--    beside Just Encased, before he was cut free. Now after Just Encased 27368 (quest texts; MoP's chain).
--  * Onward, to Light's Hope Chapel (27373) opened after EITHER Greasing the Wheel 27369 or A Gift For Fiona 27372 (both NextQuestID
--    27373, group 0); comments 2010-12-05 / 2012-06-02: Fiona offers it only when Gidwin's and Tarenar's errands are both done.
--    Now the each-from-all group -27369 (MoP's chain). 27373 itself is scope A's (caravan): its own PrevQuestID 27372 is untouched.
--  * Traveling Companions (27381) and Rough Roads (27382) had no prerequisite (MoP and both TDBs: Onward 27373), and The Trek
--    Continues (27448) was not tied to them (comments 2010-11-24 / 2010-11-26: Argus agrees to come once the roads are cleared).
--    Now: both after 27373; NextQuestID 27448 with group -27381, so 27448 needs both (MoP's chain). 27448's own row is scope A's.
--  * To Kill With Purpose (27451) and Dark Garb (27452): Catalysm (27453) opened after either one. Sourced: the wiki ("previous:
--    To Kill With Purpose, Dark Garb"), Wowhead's list of Betina's quests and the texts. Both TDBs have +27451, which contradicts
--    every source. Ours (MoP's fix): the each-from-all group -27451. Legion's PrevQuestID 27452 on 27453 stays.

UPDATE `quest_template_addon` SET `PrevQuestID` = 27368 WHERE `ID` = 27369;
UPDATE `quest_template_addon` SET `ExclusiveGroup` = -27369 WHERE `ID` IN (27369, 27372);
UPDATE `quest_template_addon` SET `PrevQuestID` = 27373, `NextQuestID` = 27448, `ExclusiveGroup` = -27381 WHERE `ID` IN (27381, 27382);
UPDATE `quest_template_addon` SET `ExclusiveGroup` = -27451 WHERE `ID` IN (27451, 27452);
