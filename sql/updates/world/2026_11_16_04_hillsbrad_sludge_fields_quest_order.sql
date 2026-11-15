-- Hillsbrad Foothills, the Sludge Fields: three quests that Legion offered out of order now follow their previous quest.
-- - For Science! (28199) follows No One Here Gets Out Alive (28192): Flesh-Shaper Arnauld offered it on arrival. warcraft.wiki.gg:
--   Previous No One Here Gets Out Alive, chain step 3 with Discretion is Key (MoP 2026_11_03_14).
-- - The Battle for Hillsbrad (28196) follows No One Here Gets Out Alive, as in TDB 4.4.2 (quest_template_addon PrevQuestID 28192)
--   and MoP (986_68). Legion had no previous quest, so a player who looted Clerk Whitesteed's journal before the camp's first
--   quests could start it out of order. TDB's ExclusiveGroup 28196 (on 28196 and 28197) is not copied: Legion's prerequisite
--   rules would then bar the journal's quest while Discretion is Key is in the log.
-- - Protocol (28230) follows Freedom for Lydon (28209) (MoP 986_68; TDB 4.4.2). Its only giver is the companion Lydon, who comes
--   only after 28209 is turned in, so this changes nothing for a player on the chain; it keeps a GM-summoned Lydon from offering it.
-- Positive previous quests are alternatives in Legion (Player::SatisfyQuestPreviousQuest); each of these has one. No quest,
-- condition or script needs 28199, 28196 or 28230 rewarded earlier than this; a player already holding one keeps it.
UPDATE `quest_template_addon` SET `PrevQuestID`=28192 WHERE `ID`=28199;
UPDATE `quest_template_addon` SET `PrevQuestID`=28192 WHERE `ID`=28196;
UPDATE `quest_template_addon` SET `PrevQuestID`=28209 WHERE `ID`=28230;
