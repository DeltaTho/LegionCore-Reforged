-- Hillsbrad Foothills: the Warchief's Command boards of Tarren Mill and Eastpoint offer Warchief's Command: Arathi Highlands!
-- Warchief's Command: Arathi Highlands! 28619: the Tarren Mill and Eastpoint boards (207279, both spawned in Legion) start it, and
-- it is one exclusive group with the capital board's 28572 (both lead to First Blood 26022). Sourced: TDB 4.4.2 and 12.1.0.
-- MoP's accept conditions (QUESTSTATE, not in Legion) are not needed: SatisfyQuestNextChain already refuses it once 26022 is taken.
DELETE FROM `gameobject_queststarter` WHERE `id`=207279 AND `quest`=28619;
INSERT INTO `gameobject_queststarter` (`id`,`quest`) VALUES (207279,28619);
UPDATE `quest_template_addon` SET `ExclusiveGroup`=28572 WHERE `ID` IN (28572,28619);
