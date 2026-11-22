-- Burning Steppes, Grunt Work 28245 / 28433, Strategic Cuts 28246 / 28434, The Kodocaller's Horn 28252 / 28435, Taking the Horn For
-- Ourselves 28253 / 28436.
-- 1. Accepting Grunt Work puts Strategic Cuts in the log with Troteman's / Eitrigg's portrait ("Troteman radios in", wiki 28245;
--    28246 2010-11-30 [+3]), only if the player never had it (QUEST_NONE 14; MoP used QUESTSTATE 47, which is TERRAIN_SWAP in
--    Legion). MoP ADD_QUEST = Legion OFFER_QUEST 7 with directAdd 1 (adds it and shows its details, SmartScript.cpp:404-413).
--    Kaoshin 48085 had no AI (AggressorAI, melee only, no creature_template_spell rows): SmartAI now, melee the same.
-- 2. Strategic Cuts only once Grunt Work is taken or done (PrevQuestID -28245 / -28433; Legion: none, takeable at Chiselgrip from
--    the start); Strategic Cuts + Kodocaller as an each-of group (ExclusiveGroup -28246 / -28434) so Taking the Horn comes only
--    when both are handed in (28436 [+5]; Player::SatisfyQuestPreviousQuest each-of branch). Legion: after either one.
--    The log hand-in flags were already Legion's (28246 / 28434 589824; 28252 / 28435 with AUTOCOMPLETE 0x10000).
-- 3. The Kodocaller's Horn (Horde) completion text: Legion had the Alliance row only; the Horde text is the same (TDB 4.4.2 /
--    mop_world), frFR copied from the Alliance row's locale.
-- Ported-From: MoP 5.4.8 1eb904c6.

-- 1
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=48085 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `entryorguid`=48085 AND `source_type`=0 AND `id` IN (0,1);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48085,0,0,0,'',19,0,100,0,28245,0,0,0,0,7,28246,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Quartermaster Kaoshin - On Quest Grunt Work Accepted - Add Quest Strategic Cuts'),
(48085,0,1,0,'',19,0,100,0,28433,0,0,0,0,7,28434,1,0,0,0,0,7,0,0,0,0,0,0,0,0,'Quartermaster Kaoshin - On Quest Grunt Work Accepted - Add Quest Strategic Cuts');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry`=48085 AND `SourceId`=0 AND `SourceGroup` IN (1,2);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,48085,0,0,14,0,28246,0,0,0,0,'','Kaoshin - push Strategic Cuts only if the player never took it'),
(22,2,48085,0,0,14,0,28434,0,0,0,0,'','Kaoshin - push Strategic Cuts only if the player never took it');

-- 2
UPDATE `quest_template_addon` SET `PrevQuestID`=-28245, `ExclusiveGroup`=-28246 WHERE `ID`=28246;
UPDATE `quest_template_addon` SET `PrevQuestID`=-28433, `ExclusiveGroup`=-28434 WHERE `ID`=28434;
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28246 WHERE `ID`=28252;
UPDATE `quest_template_addon` SET `ExclusiveGroup`=-28434 WHERE `ID`=28435;

-- 3
DELETE FROM `quest_offer_reward` WHERE `ID`=28435;
INSERT INTO `quest_offer_reward` (`ID`,`Emote1`,`Emote2`,`Emote3`,`Emote4`,`EmoteDelay1`,`EmoteDelay2`,`EmoteDelay3`,`EmoteDelay4`,`RewardText`,`VerifiedBuild`) VALUES
(28435,0,0,0,0,0,0,0,0,'Your job is complete.  You take a look at the horn that they gave you, and decide to hang onto it for a while longer.',0);
DELETE FROM `quest_offer_reward_locale` WHERE `ID`=28435 AND `Locale`='frFR';
INSERT INTO `quest_offer_reward_locale` (`ID`,`Locale`,`OfferRewardText`,`VerifiedBuild`)
SELECT 28435, `Locale`, `OfferRewardText`, 0 FROM `quest_offer_reward_locale` WHERE `ID`=28252 AND `Locale`='frFR';
