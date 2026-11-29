-- Durotar, Sen'jin Village: Bom'bay's voodoo menu (frog/snake/chicken hex, grow, launch, brew, ghost) opens after Never Trust a Big
-- Barb and a Smile (25165).
-- Legion before: creature_template 10578 had gossip_menu_id 0 (no menu at all) and AIName '' (his 8 SmartAI rows never ran), the
-- seven options and the "I help ya for free" text were gated on the retired Zalazane (826, no starter), and the voodoo action list
-- 1057800 had target NONE on close gossip / sound / cast (none of them acts without a target).
-- Sourced: MoP menu 3062 on Bom'bay; both TDBs gate options 0-6 on 25165 rewarded; Wowhead 25165 2010-11-24 [+9], 2010-12-04 [+14];
-- reward text "Bom'bay got the spells to fix ya!". Ours (as MoP 0128e276): text 3795 on 25165 too, and 3794 only while 25165 is not
-- rewarded (Legion had 3794 on QUEST_NONE 826, always true; Player::GetGossipTextId shows the last passing text).
-- Replaces Legion's condition 14/3062/3794 (type 14, 826) and the target NONE of 1057800 ids 0-2.
UPDATE `creature_template` SET `gossip_menu_id` = 3062, `AIName` = 'SmartAI' WHERE `entry` = 10578;
UPDATE `conditions` SET `ConditionValue1` = 25165, `Comment` = 'Bom''bay - show gossip option if Never Trust a Big Barb and a Smile rewarded'
 WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 3062 AND `SourceEntry` BETWEEN 0 AND 6 AND `ConditionTypeOrReference` = 8 AND `ConditionValue1` IN (826, 25165);
UPDATE `conditions` SET `ConditionValue1` = 25165, `Comment` = 'Bom''bay - show text 3795 if Never Trust a Big Barb and a Smile rewarded'
 WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 3062 AND `SourceEntry` = 3795 AND `ConditionTypeOrReference` = 8 AND `ConditionValue1` IN (826, 25165);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 14 AND `SourceGroup` = 3062 AND `SourceEntry` = 3794;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ScriptName`,`Comment`) VALUES
(14,3062,3794,0,0,8,0,25165,0,0,1,'','Bom''bay - show text 3794 if Never Trust a Big Barb and a Smile not rewarded');
-- Close gossip and Voodoo on the player (target 7), the sound from Bom'bay himself (target 1), as both TDBs.
UPDATE `smart_scripts` SET `target_type` = 7 WHERE `entryorguid` = 1057800 AND `source_type` = 9 AND `id` IN (0, 2);
UPDATE `smart_scripts` SET `target_type` = 1 WHERE `entryorguid` = 1057800 AND `source_type` = 9 AND `id` = 1;
-- His gossip-select rows (ids 0-6) only for players who handed in 25165: sGossipSelect runs before the menu check, so the
-- source-15 gates alone would let a forged select cast Voodoo (port-traps 5, Arathi). Ours.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` BETWEEN 1 AND 7 AND `SourceEntry` = 10578 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ScriptName`,`Comment`) VALUES
(22,1,10578,0,0,8,0,25165,0,0,0,'','Bom''bay - gossip select 0 only if Never Trust a Big Barb and a Smile rewarded'),
(22,2,10578,0,0,8,0,25165,0,0,0,'','Bom''bay - gossip select 1 only if Never Trust a Big Barb and a Smile rewarded'),
(22,3,10578,0,0,8,0,25165,0,0,0,'','Bom''bay - gossip select 2 only if Never Trust a Big Barb and a Smile rewarded'),
(22,4,10578,0,0,8,0,25165,0,0,0,'','Bom''bay - gossip select 3 only if Never Trust a Big Barb and a Smile rewarded'),
(22,5,10578,0,0,8,0,25165,0,0,0,'','Bom''bay - gossip select 4 only if Never Trust a Big Barb and a Smile rewarded'),
(22,6,10578,0,0,8,0,25165,0,0,0,'','Bom''bay - gossip select 5 only if Never Trust a Big Barb and a Smile rewarded'),
(22,7,10578,0,0,8,0,25165,0,0,0,'','Bom''bay - gossip select 6 only if Never Trust a Big Barb and a Smile rewarded');
