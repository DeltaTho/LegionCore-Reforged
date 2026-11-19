-- Eastern Plaguelands, Light's Hope Chapel quests: the gender switches and the turn-in emotes, as both TDBs (VerifiedBuild 32722).
--  * Argent Call: The Trial of the Crypt 27464 called every player "brother" ($g brother: sister;; the frFR text has its switch
--    already); Smokey and the Bandage 27458 every player "chief" ($g chief: sweetie;; comment 2011-02-17 "chief/sweety").
--  * Completion emotes: 27456 bow (2), 27458 talk (1), 27464 salute (66), 27466 wave then question (3, 6), 27467 talk (1);
--    Legion had none.
--  * Legion already has the progress texts of 27464, 27465, 27467 and the paragraph breaks (nothing to do there).
-- Legion rows overwritten: quest_offer_reward 27456, 27458, 27464, 27466, 27467 (Emote1/Emote2; RewardText of 27458 and 27464,
-- one word each: only the switch changes, the rest of Legion's text stays).
-- Ported-from: MoP 5.4.8 4040d3fd.
UPDATE `quest_offer_reward` SET `RewardText`=REPLACE(`RewardText`,'As a brother of the Argent Crusade','As a $g brother: sister; of the Argent Crusade') WHERE `ID`=27464;
UPDATE `quest_offer_reward` SET `RewardText`=REPLACE(`RewardText`,'Here''s your cut, chief.','Here''s your cut, $g chief: sweetie;.') WHERE `ID`=27458;
UPDATE `quest_offer_reward` SET `Emote1`=2,  `Emote2`=0 WHERE `ID`=27456;
UPDATE `quest_offer_reward` SET `Emote1`=1,  `Emote2`=0 WHERE `ID`=27458;
UPDATE `quest_offer_reward` SET `Emote1`=66, `Emote2`=0 WHERE `ID`=27464;
UPDATE `quest_offer_reward` SET `Emote1`=3,  `Emote2`=6 WHERE `ID`=27466;
UPDATE `quest_offer_reward` SET `Emote1`=1,  `Emote2`=0 WHERE `ID`=27467;
