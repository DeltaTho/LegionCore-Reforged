-- Western Plaguelands, the Bulwark, Felstone, Northridge, Hearthglen and Chillwind quests: the givers animate, the progress pages
-- of four Chillwind quests are back, and six reward texts read as written instead of a garbled retranslation.
--  * quest_details: 26930, 26931, 26933, 26934, 26937, 26938, 26978 and 26979 had no row (the giver stood still while offering).
--  * quest_request_items: 27168, 27169, 27173 and 27174 had no row (a blank progress page).
--  * quest_offer_reward: the nine Horde Bulwark/Felstone quests had every emote 0 (VerifiedBuild 0, not sniffed); 26935, 27001, 27002,
--    27151 and 27152 (VerifiedBuild 19342) and 27170 carried a machine retranslation ("Hnolls and necromancy", "a completely different
--    knee", "|3-6($c)" Russian case tokens).
-- Sourced: TDB 4.4.2 quest_details / quest_request_items / quest_offer_reward (TDB 12.1.0 has the same reward wording for all six
-- texts). Legion's own sniffed rows (VerifiedBuild 15595 / 19342 / 23877 / 32xxx) are kept where they are not garbled: the
-- quest_details of 27154, 27155, 27171, 27172 and every existing progress row are untouched. VerifiedBuild 0 on what is ours.
-- frFR: Legion's French reward texts of the six quests were translated from the garbled English ("un tout autre genou", "le Foyer
-- de Dolnoe" for Hearthglen, "l'Avant-garde d'argent", the "|3-6($c)" token): they are rewritten from the English text (ours: no
-- French source; TDB 12.1.0 carries no frFR rows for them), with Legion's own names (la Crete du Nord, Atreval, les Maleterres de
-- l'Ouest). The four new progress texts get frFR rows (ours). No other locale row is touched.
DELETE FROM `quest_details` WHERE `ID` IN (26930,26931,26933,26934,26937,26938,26978,26979);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(26930,1,1,1,0,0,0,0,0,0),
(26931,1,1,1,0,0,0,0,0,0),
(26933,1,1,0,0,0,0,0,0,0),
(26934,1,1,0,0,0,0,0,0,0),
(26937,1,1,22,0,0,0,0,0,0),
(26938,1,1,1,0,0,0,0,0,0),
(26978,6,1,1,0,0,0,0,0,0),
(26979,1,1,1,0,0,0,0,0,0);
DELETE FROM `quest_request_items` WHERE `ID` IN (27168,27169,27173,27174);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`EmoteOnCompleteDelay`,`EmoteOnIncompleteDelay`,`CompletionText`,`VerifiedBuild`) VALUES
(27168,0,0,0,0,'Thank you in advance for your assistance, $c.',0),
(27169,0,0,0,0,'Uther was a great hero.  It is my honor to serve him, even after he has passed.',0),
(27173,0,0,0,0,'My men need your help, $N.',0),
(27174,0,0,0,0,'If we''re going to help out in this battle for Andorhal, we need to learn how to fight.',0);
UPDATE `quest_offer_reward` SET `Emote1`=6,`Emote2`=1,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26930;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26931;
UPDATE `quest_offer_reward` SET `Emote1`=4,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26933;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26934;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=22,`Emote3`=22,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26936;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26937;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=1,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26938;
UPDATE `quest_offer_reward` SET `Emote1`=4,`Emote2`=6,`Emote3`=22,`Emote4`=22,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26978;
UPDATE `quest_offer_reward` SET `Emote1`=2,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26979;
UPDATE `quest_offer_reward` SET `RewardText`='Welcome to Northridge, $c.' WHERE `ID`=26935;
UPDATE `quest_offer_reward` SET `RewardText`='That''s much more like it!  Now my lumberjacks can get to work again.$b$bNice riding out there, $N.  You cut a pretty impressive silhouette on that mustang.' WHERE `ID`=27001;
UPDATE `quest_offer_reward` SET `RewardText`='$N.  It is truly a pleasure.$b$bI know you are young, and still training, but I''ve had my eye on you.  We among the Argent Crusade are always looking for promising new recruits, and you have indeed shown great promise.  I have no immediate tasks for you, but merely wished to meet you in person, and see for myself what type of $r you really were.$b$bFor the time being, the amenities of Hearthglen are yours to enjoy.  I look forward to our next meeting, $N.  You are dismissed.' WHERE `ID`=27002;
UPDATE `quest_offer_reward` SET `RewardText`='I must admit, $N... I have been using my mind vision spell to keep tabs on you.  And I must say... the number of gnolls you found on the trail is truly staggering!' WHERE `ID`=27151;
UPDATE `quest_offer_reward` SET `RewardText`='Gnolls and necromancy... what a surprise!  And I thought that, here in the Western Plaguelands, we had put these dark days behind us.$b$b<You sense Daria''s eyes focusing on something on the ground.>$b$bWait... what is THAT?' WHERE `ID`=27152;
UPDATE `quest_offer_reward` SET `RewardText`='Scattered all over the bottom level of the crypt, you find shattered crates that once held weapons and armor.$b$bIt appears that somebody got here before you did.' WHERE `ID`=27170;
DELETE FROM `quest_offer_reward_locale` WHERE `ID` IN (26935,27001,27002,27151,27152,27170) AND `Locale`='frFR';
INSERT INTO `quest_offer_reward_locale` (`ID`,`Locale`,`OfferRewardText`,`VerifiedBuild`) VALUES
(26935,'frFR','Bienvenue à la Crête du Nord, $c.',0),
(27001,'frFR','Voilà qui est bien mieux ! Mes bûcherons vont pouvoir se remettre au travail.$B$BBelle chevauchée, $n. Vous aviez fière allure sur ce mustang.',0),
(27002,'frFR','$n. C''est un véritable plaisir.$B$BJe sais que vous êtes encore $gjeune:jeune; et en formation, mais je vous observe depuis un moment. La Croisade d''argent est toujours à la recherche de recrues prometteuses, et vous vous êtes $gmontré:montrée; très $gprometteur:prometteuse;. Je n''ai pas de tâche immédiate pour vous, je souhaitais seulement vous rencontrer en personne et voir par moi-même quel genre de $r vous étiez vraiment.$B$BPour le moment, profitez des commodités d''Âtreval. J''ai hâte de vous revoir, $n. Vous pouvez disposer.',0),
(27151,'frFR','Je dois l''avouer, $n... j''ai utilisé mon sort de vision mentale pour garder un œil sur vous. Et je dois dire... le nombre de gnolls que vous avez trouvés sur la piste est vraiment stupéfiant !',0),
(27152,'frFR','Des gnolls et de la nécromancie... quelle surprise ! Et moi qui pensais qu''ici, dans les Maleterres de l''Ouest, nous avions laissé ces jours sombres derrière nous.$B$B<Vous sentez le regard de Daria se fixer sur quelque chose au sol.>$B$BAttendez... qu''est-ce que C''EST ?',0),
(27170,'frFR','Éparpillées sur tout le niveau inférieur de la crypte, vous trouvez des caisses brisées qui contenaient autrefois des armes et des armures.$B$BIl semble que quelqu''un soit passé avant vous.',0);
DELETE FROM `quest_request_items_locale` WHERE `ID` IN (27168,27169,27173,27174) AND `Locale`='frFR';
INSERT INTO `quest_request_items_locale` (`ID`,`Locale`,`CompletionText`,`VerifiedBuild`) VALUES
(27168,'frFR','Merci d''avance pour votre aide, $c.',0),
(27169,'frFR','Uther était un grand héros. C''est un honneur pour moi de le servir, même après sa mort.',0),
(27173,'frFR','Mes hommes ont besoin de votre aide, $n.',0),
(27174,'frFR','Si nous voulons prêter main-forte dans cette bataille pour Andorhal, nous devons apprendre à nous battre.',0);
