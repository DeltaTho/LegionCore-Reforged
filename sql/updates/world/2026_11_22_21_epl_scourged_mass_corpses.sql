-- Eastern Plaguelands, Scourged Mass (27528): Kevin Frost's torch burns only a dead Overstuffed Golem, each corpse once, and the
-- burnt corpse is gone 5 s later.
--
-- Legion before: Burn Corpse 85555 (Crusader's Torch 61369) took any Overstuffed Golem within 7 yd, living or dead (the spell may
-- target the dead), and credited every use: eight clicks on one golem, alive or not, finished the quest.
-- Sourced: "Kill Overstuffed Golems, then use the torch on their corpses" (objectives), "waiting to be killed and burned" (2011-02-13).
-- Ours (as MoP 12ed0f3c and its walk fix): the refusal without a corpse in reach (C++ spell_epl_burn_corpse; Legion fails the
-- whole cast when the fire finds no corpse, so the credit needs no guard of its own), the corpse's 5 s, the burn aura as the
-- "burnt" mark. The despawn is done by the spell script, not by SmartAI: 45851 keeps Legion's generic AI (its Mighty Blow).
-- Keeps Legion's condition (13,1,85555) "target is an Overstuffed Golem"; adds the dead and not-burning conditions beside it.

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceGroup`=1 AND `SourceEntry`=85555 AND `ConditionTypeOrReference` IN (1,36);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,85555,0,0,36,0,0,0,0,1,0,'','Burn Corpse - target is dead'),
(13,1,85555,0,0,1,0,85555,0,0,1,0,'','Burn Corpse - target is not burning yet');

DELETE FROM `spell_script_names` WHERE `spell_id`=85555;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(85555,'spell_epl_burn_corpse');
