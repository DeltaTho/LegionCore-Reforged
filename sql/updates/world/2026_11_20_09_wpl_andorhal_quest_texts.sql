-- Western Plaguelands, Andorhal (both battles, both factions): the quest givers animate when they offer and reward their quests,
-- nine progress pages are back, and the reward texts of Scholomancer 27162, Araj the Summoner 27164, Victory, For Now 27165 and
-- The Depravity of the Forsaken 27205 (and 27164's progress text) read as written instead of a garbled retranslation ("Andoral",
-- "The Arazh... This dwarf", "the Whip", "Lordereon", "Val'kira... Coltira... Silvana's handwriting").
--  * quest_details: 21 quests had no row (the giver stood still while offering): 26920-26926, 27117, 28576, 28750, 27083-27087,
--    27089, 27090, 27144, 27198, 27199, 27205.
--  * quest_request_items: 27159-27163, 27198, 27201, 27202 and 27204 had no row (a blank progress page); 27164's text was garbled.
--  * quest_offer_reward: 20 quests had every emote 0 (VerifiedBuild 0, not sniffed); 27162 / 27164 / 27165 / 27205 (VerifiedBuild
--    19342 / 23877 rows, but a machine retranslation, not a sniff) get the TDB's text, their emotes stay.
-- Sourced: TDB 4.4.2 quest_details / quest_request_items / quest_offer_reward, word for word (MoP cd059a7e set the same rows from the
-- same TDB). Kept: every Legion row whose wording only differs from the TDB in $b/$B, $n/$N or double spaces (Legion's French was
-- translated from those and is fine), every sniffed emote row (VerifiedBuild > 0, incl. 27161's and 27165's emote 0 and the
-- quest_details of 27158-27165, 28749, 27088, 27197, 27201-27204, 27206), the offer rows of 28505 / 28508 / 27158 (no TDB row).
-- Not Andorhal, left alone: 27088 (Silverpine), 27200 (Siren's Song), 27203 (The Maelstrom). The new progress texts have no French
-- source (Legion has frFR progress rows only for 26925 and 27164): a French client shows the English, as for the Horde twins.
-- VerifiedBuild 0 on what is new.
DELETE FROM `quest_details` WHERE `ID` IN (26920,26921,26922,26923,26924,26925,26926,27117,28576,28750,27083,27084,27085,27086,27087,27089,27090,27144,27198,27199,27205);
INSERT INTO `quest_details` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`VerifiedBuild`) VALUES
(26920,1,1,1,0,0,0,0,0,0),
(26921,1,1,1,0,0,0,0,0,0),
(26922,0,1,0,0,0,0,0,0,0),
(26923,1,1,397,0,0,0,0,0,0),
(26924,396,1,0,0,0,0,0,0,0),
(26925,1,1,0,0,0,0,0,0,0),
(26926,396,1,0,0,0,0,0,0,0),
(27117,396,1,0,0,0,0,0,0,0),
(28576,1,1,0,0,0,0,0,0,0),
(28750,1,1,1,0,0,0,0,0,0),
(27083,1,1,0,0,0,0,0,0,0),
(27084,396,1,396,0,0,0,0,0,0),
(27085,1,1,0,0,0,0,0,0,0),
(27086,397,1,0,0,0,0,0,0,0),
(27087,397,1,0,0,0,0,0,0,0),
(27089,1,1,1,0,0,0,0,0,0),
(27090,0,1,0,0,0,0,0,0,0),
(27144,1,1,0,0,0,0,0,0,0),
(27198,1,1,0,0,0,0,0,0,0),
(27199,397,1,0,0,0,0,0,0,0),
(27205,1,1,0,0,0,0,0,0,0);
DELETE FROM `quest_request_items` WHERE `ID` IN (27159,27160,27161,27162,27163,27198,27201,27202,27204);
INSERT INTO `quest_request_items` (`ID`,`EmoteOnComplete`,`EmoteOnIncomplete`,`EmoteOnCompleteDelay`,`EmoteOnIncompleteDelay`,`CompletionText`,`VerifiedBuild`) VALUES
(27159,0,0,0,0,'Thin out the Scourge forces, $N.  Our victory depends on keeping their numbers down.',0),
(27160,0,0,0,0,'Yes?',0),
(27161,0,0,0,0,'I know what those devices sound like when they''ve blown up... and I haven''t heard that sound yet.  Get back out there, $N.',0),
(27162,0,0,0,0,'I will not rest until the Lich King''s taint is lifted from Andorhal.',0),
(27163,0,0,0,0,'I will not rest until the Lich King''s taint is lifted from Andorhal.',0),
(27198,0,0,0,0,'For the Alliance!',0),
(27201,0,0,0,0,'Koltira, what have you done...',0),
(27202,0,0,0,0,'Try not to remember - while they used to be allies, these men are Forsaken now.',0),
(27204,0,0,0,0,'How did I let the battle slip between my fingers?',0);
UPDATE `quest_request_items` SET `CompletionText`='Araj is a formidable opponent.  Be prepared.' WHERE `ID`=27164;
UPDATE `quest_offer_reward` SET `Emote1`=396,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26920;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26921;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=1,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26922;
UPDATE `quest_offer_reward` SET `Emote1`=396,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26923;
UPDATE `quest_offer_reward` SET `Emote1`=396,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=26924;
UPDATE `quest_offer_reward` SET `Emote1`=396,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=27117;
UPDATE `quest_offer_reward` SET `Emote1`=66,`Emote2`=1,`Emote3`=5,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=28575;
UPDATE `quest_offer_reward` SET `Emote1`=396,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=28749;
UPDATE `quest_offer_reward` SET `Emote1`=396,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=28750;
UPDATE `quest_offer_reward` SET `Emote1`=396,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=27083;
UPDATE `quest_offer_reward` SET `Emote1`=396,`Emote2`=396,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=27084;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=27085;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=27086;
UPDATE `quest_offer_reward` SET `Emote1`=274,`Emote2`=1,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=27087;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=27090;
UPDATE `quest_offer_reward` SET `Emote1`=274,`Emote2`=1,`Emote3`=1,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=27144;
UPDATE `quest_offer_reward` SET `Emote1`=396,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=27197;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=27198;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=0,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=27199;
UPDATE `quest_offer_reward` SET `Emote1`=1,`Emote2`=1,`Emote3`=0,`Emote4`=0,`EmoteDelay1`=0,`EmoteDelay2`=0,`EmoteDelay3`=0,`EmoteDelay4`=0 WHERE `ID`=27206;
UPDATE `quest_offer_reward` SET `RewardText`='Excellently done, $N.  And now, with the leader of the Scourge forces eliminated from Andorhal, we bide our time.' WHERE `ID`=27162;
UPDATE `quest_offer_reward` SET `RewardText`='Araj dead... this is good.  That gnome has done his part in winning this war.  As have you, $N.' WHERE `ID`=27164;
UPDATE `quest_offer_reward` SET `RewardText`='Word arrived shortly before you did, $N.  With the Scourge ejected from Andorhal, we are one step closer to retaking Lordaeron.' WHERE `ID`=27165;
UPDATE `quest_offer_reward` SET `RewardText`='Val''kyr?  Koltira brought val''kyr to this fight?  Has he gone mad?$b$bNo, this is not Koltira''s work.  This was Sylvanas.' WHERE `ID`=27205;
-- frFR: 27162's reward text and 27164's progress text are the same English as the Horde 26924 / 26925, whose Legion French is taken
-- word for word; 27164's, 27165's and 27205's reward texts are ours, written from the English above (no French source).
UPDATE `quest_offer_reward_locale` SET `OfferRewardText`='Remarquablement exécuté, $n. Et maintenant que le chef des forces du Fléau a été éliminé d''Andorhal, nous attendons notre heure.' WHERE `ID`=27162 AND `Locale`='frFR';
UPDATE `quest_offer_reward_locale` SET `OfferRewardText`='Araj est mort... c''est bien. Ce gnome a fait sa part pour gagner cette guerre. Vous aussi, $n.' WHERE `ID`=27164 AND `Locale`='frFR';
UPDATE `quest_offer_reward_locale` SET `OfferRewardText`='La nouvelle est arrivée peu avant vous, $n. Avec le Fléau chassé d''Andorhal, nous sommes un pas plus près de reprendre Lordaeron.' WHERE `ID`=27165 AND `Locale`='frFR';
UPDATE `quest_offer_reward_locale` SET `OfferRewardText`='Des val''kyrs ? Koltira a amené des val''kyrs dans ce combat ? Il est devenu fou ?$b$bNon, ce n''est pas l''œuvre de Koltira. C''est Sylvanas.' WHERE `ID`=27205 AND `Locale`='frFR';
UPDATE `quest_request_items_locale` SET `CompletionText`='Araj est un adversaire redoutable. Soyez $gprêt:prête;.' WHERE `ID`=27164 AND `Locale`='frFR';
