-- Swamp of Sorrows, Marking the Fallen (27845 Alliance / 27856 Horde): a marked body keeps lying where it fell, wears its
-- flag for 20 seconds, takes no second flag while it does, and can be marked again once the flag is gone.
--
-- What was wrong in Legion: the body's SmartAI gives the credit once per spawn (id 0, event_flags 1 NOT_REPEATABLE) and
-- despawns the body 1 s after the mark (id 1, linked FORCE_DESPAWN 1000); it is back 300 s later. A player needs seven
-- different bodies of the 15 Fallen Marshtide Footmen / 13 Fallen Stonard Warriors, and every body he marks vanishes for
-- every other player.
--
-- Sourced: "I marked this same Footman seven times" (27845 2010-12-04 [+26]); "Once you target one fallen warrior, you can
-- mark him with banner 7 times. Cooldown is 18 seconds, just wait until banner dissapears and do it again" (27856 2011-01-22
-- reply [+12]; 27845 2011-04-20 [+2]); a body that already carries a flag cannot be marked (2011-01-03 [+8], 2011-02-01
-- reply). Marked for Retrieval 87293 / 87296 (7.3.5 = 5.4.8: effect 0 dummy aura, target 38, 20 s) on Fallen Marshtide
-- Footman 46881 / Fallen Stonard Warrior 46882 (existing condition 13/1 type 31).
-- Ours: the encoding. The credit event repeats (SPELLHIT has no cooldown here: the aura condition is the cooldown); the spell
-- refuses a body on which anyone's flag still stands (CONDITION_AURA on the candidate target: Unit::HasAuraEffect, any
-- caster, ConditionMgr.cpp:85-90; ANDed with the entry condition).
-- Removes Legion's smart_scripts 46881 / 46882 id 1 (link "Despawn" 1000 ms) and overwrites id 0 link 1 -> 0,
-- event_flags 1 -> 0: they are the fault.

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (46881,46882) AND `source_type`=0 AND `id`=1;
UPDATE `smart_scripts` SET `link`=0, `event_flags`=0 WHERE `entryorguid` IN (46881,46882) AND `source_type`=0 AND `id`=0;
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (46881,46882);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry` IN (87293,87296) AND `ConditionTypeOrReference`=1;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,87293,0,0,1,0,87293,0,0,1,0,'','Marked for Retrieval - not on a Fallen Marshtide Footman whose flag is still up'),
(13,1,87296,0,0,1,0,87296,0,0,1,0,'','Marked for Retrieval - not on a Fallen Stonard Warrior whose flag is still up');
