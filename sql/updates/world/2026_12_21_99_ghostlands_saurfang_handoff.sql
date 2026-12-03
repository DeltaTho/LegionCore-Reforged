-- Legion already ends quest 9626 at High Overlord Saurfang. He also offers the follow-up.
-- Keep Garrosh's existing starter for mod-individual-progression to use with its future world state.
INSERT INTO `creature_queststarter` (`id`, `quest`)
SELECT 14720, 9627
WHERE NOT EXISTS (SELECT 1 FROM `creature_queststarter` WHERE `id` = 14720 AND `quest` = 9627);

-- The English quest title and directions are from an older version. Use the Legion-era title
-- and direct players to Grommash Hold so the same directions work when the active actor changes.
UPDATE `quest_template`
SET `LogTitle` = 'Meeting the Orcs',
    `LogDescription` = 'Deliver the Letter Sealed by Sylvanas to Grommash Hold in Orgrimmar.',
    `QuestDescription` = REPLACE(`QuestDescription`,
        'Take this letter to the Warchief in Orgrimmar.  As leader of the Horde he will have the final say on accepting your race''s pledge.',
        'Deliver this letter to the orc commander in Grommash Hold. He will hear your people''s pledge to the Horde.')
WHERE `ID` = 9626 AND `LogTitle` = 'Meeting the Warchief';

-- The same follow-up can be given by either actor. Remove the older Vol'jin dialect and Thrall references.
UPDATE `quest_template`
SET `QuestDescription` = 'Your people have repelled the Alliance''s attacks and defeated a Scourge commander on your doorstep. You have shown what Silvermoon can bring to the Horde.$B$BReturn to Lor''themar. Tell him I have heard his message and accept his pledge.$B$BWelcome to the Horde, blood elf.'
WHERE `ID` = 9627 AND `QuestDescription` LIKE 'Ya people suffered%';

UPDATE `quest_offer_reward`
SET `RewardText` = REPLACE(`RewardText`, '<Thrall begins to read the letter.>', '<He begins to read the letter.>')
WHERE `ID` = 9626 AND `RewardText` LIKE '<Thrall begins%';

UPDATE `quest_offer_reward`
SET `RewardText` = 'You have done much for our people, $N. With the Horde''s support, Silvermoon can face the threats on our borders.$B$BPrepare yourself for great changes. We are now officially part of the Horde.'
WHERE `ID` = 9627 AND `RewardText` LIKE '%Thrall%';

-- The French quest descriptions already name Saurfang. Remove Thrall from their older reward text.
UPDATE `quest_offer_reward_locale`
SET `OfferRewardText` = REPLACE(`OfferRewardText`, '<Thrall commence', '<Il commence')
WHERE `ID` = 9626 AND `Locale` = 'frFR' AND `OfferRewardText` LIKE '<Thrall commence%';

UPDATE `quest_offer_reward_locale`
SET `OfferRewardText` = 'Vous avez beaucoup fait pour notre peuple, $N. Avec le soutien de la Horde, Lune-d’Argent pourra faire face aux menaces qui pèsent sur nos frontières.$B$BPréparez-vous à de grands changements. Nous faisons maintenant officiellement partie de la Horde.'
WHERE `ID` = 9627 AND `Locale` = 'frFR' AND `OfferRewardText` LIKE '%Thrall%';
