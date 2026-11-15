-- Hillsbrad Foothills, Ruins of Southshore and Purgation Isle: the quests come in story order, and Orkus and Cromush do
-- their turn-in emotes.
-- Green Living 28325, Helcular's Rod Giveth... 28331 and Helcular's Command 28332 follow Trouble at Southshore 28251
-- (warcraft.wiki.gg: Next of 28251 / Previous of each; both TDBs leave it 0, so Hinott and Helcular offered them to any
-- level 20 Horde player). Studies in Lethality 28324 already has it in Legion.
UPDATE `quest_template_addon` SET `PrevQuestID` = 28251 WHERE `ID` IN (28325, 28331, 28332);
-- Can You Smell What the Lok'tar is Cooking? 28344 needs both of Helcular's quests (wiki: one parallel step). Legion offered
-- it after either one (NextQuestID 28344 on both, ExclusiveGroup 0, Prev 28331). A negative group = every member rewarded
-- (TrinityCore semantics, Legion's quest loader). TDB 442/1210 have +28331, which would hide the second quest once the
-- first is taken.
UPDATE `quest_template_addon` SET `ExclusiveGroup` = -28331 WHERE `ID` IN (28331, 28332);
-- The Road to Purgation 28375 follows Kasha Will Fly Again 28354 (wiki order; both TDBs 0: Orkus offered it at once,
-- before Kasha could fly). Heroes of the Horde! 28400 follows They Will Never Expect This... 28397 (wiki Previous).
-- Ship together with the Purgation Isle scripts (2026_11_16_28 and its C++): 28375 and 28397 are completable only with them.
UPDATE `quest_template_addon` SET `PrevQuestID` = 28354 WHERE `ID` = 28375;
UPDATE `quest_template_addon` SET `PrevQuestID` = 28397 WHERE `ID` = 28400;
-- Heroes of the Horde! comes from the event Orkus 48503 only (retail TDB 1210; Wowhead MoP Classic: 48503 "runs to you and
-- gives Heroes of the Horde!"). Replaces Legion's creature_queststarter (48470, 28400): 48470 is the companion who runs off
-- at the 28397 turn-in (Wowhead comment on 48470).
DELETE FROM `creature_queststarter` WHERE `id` = 48470 AND `quest` = 28400;
-- Turn-in emotes as both TDBs have them (VerifiedBuild 15595/32305); Legion's were 0. The texts are already Legion's.
UPDATE `quest_offer_reward` SET `Emote1` = 1, `Emote2` = 273, `Emote3` = 0, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 28375;
UPDATE `quest_offer_reward` SET `Emote1` = 25, `Emote2` = 5, `Emote3` = 273, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 28397;
UPDATE `quest_offer_reward` SET `Emote1` = 66, `Emote2` = 1, `Emote3` = 1, `Emote4` = 0, `EmoteDelay1` = 0, `EmoteDelay2` = 0, `EmoteDelay3` = 0, `EmoteDelay4` = 0 WHERE `ID` = 28400;
