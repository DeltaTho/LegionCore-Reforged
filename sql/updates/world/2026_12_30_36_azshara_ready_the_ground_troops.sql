-- Azshara, Ready the Ground Troops (26374): AWOL Grunt 42646 answers a yell (data half of npc_azshara_awol_grunt /
-- spell_azshara_chewing_out, zone_azshara.cpp).
-- world_legion: the grunts were clickable (spellclick 80017, add_npc_flag 1) but 80017 had no script and nothing gave
-- credit 42893: the quest could not be completed. No texts.

UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_awol_grunt' WHERE `entry` = 42646;
DELETE FROM `spell_script_names` WHERE `spell_id` = 80017 AND `ScriptName` = 'spell_azshara_chewing_out';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (80017,'spell_azshara_chewing_out');

-- Chewing Out only with the quest in the log (ours, as MoP: neither TDB has a condition; Bilgewater Harbor is also a
-- hub of lower-level quests, and without it anybody could turn a level 82-83 grunt on himself).
-- Player::canSeeSpellClickOn hides the click and Unit::HandleSpellClick skips the cast for everybody else.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 42646 AND `SourceEntry` = 80017;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,
  `ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,42646,80017,0,0,9,0,26374,0,0,0,0,'','AWOL Grunt: Chewing Out only with Ready the Ground Troops in the log');

-- A grunt who turns on the player is fought by a level 84-90 character (QuestMaxScalingLevel 90): the Twilight
-- Highlands range of the quest line (ours: no sniff of this entry).
DELETE FROM `creature_template_scaling` WHERE `Entry` = 42646;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(42646,84,90,0,0,0,0);

-- Texts by what the script says when: 0 turning on the player, 1 beaten, 2 apologizing (broadcast texts 42803-42824;
-- 42818 repeats 42817 and is left out). world_legion had none for 42646.
DELETE FROM `creature_text` WHERE `CreatureID` = 42646;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(42646,0,0,'You''re no superior of mine!',12,0,100,5,0,0,42815,0,0,0,'AWOL Grunt to Player - turns on the player'),
(42646,0,1,'I think this $c is spoiling for a fight.',12,0,100,23,0,0,42816,0,0,0,'AWOL Grunt to Player - turns on the player'),
(42646,0,2,'You want some of this!?',12,0,100,15,0,0,42817,0,0,0,'AWOL Grunt to Player - turns on the player'),
(42646,0,3,'Stupid $r think $ghe''s:she''s; the boss of me.',12,0,100,15,0,0,42819,0,0,0,'AWOL Grunt to Player - turns on the player'),
(42646,0,4,'$C, you just earned yourself a beating.',12,0,100,11,0,0,42820,0,0,0,'AWOL Grunt to Player - turns on the player'),
(42646,1,0,'I''m sorry - I''ll return to my post!',12,0,100,1,0,0,42821,0,0,0,'AWOL Grunt to Player - beaten, reports for duty'),
(42646,1,1,'Enough! I shouldn''t have questioned your orders...',12,0,100,5,0,0,42822,0,0,0,'AWOL Grunt to Player - beaten, reports for duty'),
(42646,1,2,'That''s the best brawl I''ve had in weeks! I''ll save the rest for our enemies.',12,0,100,1,0,0,42823,0,0,0,'AWOL Grunt to Player - beaten, reports for duty'),
(42646,1,3,'You fight well! I hope to have you by my side in the highlands.',12,0,100,25,0,0,42824,0,0,0,'AWOL Grunt to Player - beaten, reports for duty'),
(42646,2,0,'$gSir:Ma''am;!',12,0,100,0,0,0,42803,0,0,0,'AWOL Grunt to Player - apologizes'),
(42646,2,1,'$gSir, yes sir:Ma''am, yes ma''am;!',12,0,100,0,0,0,42804,0,0,0,'AWOL Grunt to Player - apologizes'),
(42646,2,2,'$gRight away, sir:Right away ma''am;!',12,0,100,0,0,0,42806,0,0,0,'AWOL Grunt to Player - apologizes'),
(42646,2,3,'I''m sorry, $gsir:ma''am;!',12,0,100,0,0,0,42808,0,0,0,'AWOL Grunt to Player - apologizes'),
(42646,2,4,'It won''t happen again, $gsir:ma''am;.',12,0,100,0,0,0,42810,0,0,0,'AWOL Grunt to Player - apologizes'),
(42646,2,5,'Please don''t tell the Warlord...',12,0,100,0,0,0,42811,0,0,0,'AWOL Grunt to Player - apologizes');
