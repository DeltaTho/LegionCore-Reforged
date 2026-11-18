-- Arathi Highlands: Death From Below (26628) plays its attack. Accepting starts Shakes O'Breen's defence of Faldir's Cove: he
-- yells, three waves of Daggerspine Marauders run from the hill to him, and the deck cannon kills those in its impact zone; the
-- quest is complete once they are gone (npc_shakes_obreen, npc_daggerspine_marauder, go_faldir_cove_cannon).
-- Legion before: 26628 has no objective and SpecialFlags 0 (complete on accept, no fight); Shakes 2610 and the marauder 2775 have
-- no script and no texts; the cannon 113531 has AIName SmartGameObjectAI with no rows behind it and no NODESPAWN flag (a used
-- goober without it despawns for its respawn time, GameObject::Update GO_JUST_DEACTIVATED); Cannon Ball 4170 has no
-- spell_target_position (a DEST_DB spell then lands on the caster) and no target condition.
-- Sourced: Shakes' and the marauders' lines (both TDBs' creature_text, BroadcastTextIDs 6372, 863, 855, 854, all with frFR in
-- hotfixes); no XP for a marauder (flags_extra 64, both TDBs; faction 74 is already Legion's); Cannon Ball hits only marauders
-- (conditions row of both TDBs); its impact point (AzerothCore, on the marauders' way); Shakes back in about 15 s (Wowhead
-- comments 2011-2014: "about 10 seconds", "12-16 seconds", "8 seconds", "about a 15 second respawn time"). Legion adds the corpse
-- delay to the respawn time: npc_shakes_obreen sets his to 5 s, so spawntimesecs 10 brings him back 15 s after his death.
-- Ours (as MoP 8aea0831): the event flag on the quest (no TDB has it; the quest text asks for the defence) and the cannon's
-- NODESPAWN flag, so it can be fired at every wave; the split of the 15 s into 10 s respawn + 5 s corpse.
UPDATE `creature_template` SET `ScriptName` = 'npc_shakes_obreen' WHERE `entry` = 2610;
UPDATE `creature_template` SET `flags_extra` = `flags_extra` | 64, `ScriptName` = 'npc_daggerspine_marauder' WHERE `entry` = 2775;
UPDATE `creature` SET `spawntimesecs` = 10 WHERE `guid` = 97587 AND `id` = 2610;
UPDATE `gameobject_template` SET `flags` = `flags` | 32, `AIName` = '', `ScriptName` = 'go_faldir_cove_cannon' WHERE `entry` = 113531;
UPDATE `quest_template_addon` SET `SpecialFlags` = `SpecialFlags` | 2 WHERE `ID` = 26628;

DELETE FROM `creature_text` WHERE `CreatureID` = 2610 AND `GroupID` IN (0,1);
DELETE FROM `creature_text` WHERE `CreatureID` = 2775 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(2610,0,0,'All hands to battle stations! Naga incoming!',14,0,100,0,0,0,6372,0,0,0,'Shakes O''Breen - Death From Below start'),
(2610,1,0,'If we can just hold them now, I am sure we will be in the clear.',12,0,100,0,0,0,863,0,0,0,'Shakes O''Breen - Death From Below hold'),
(2775,0,0,'Nothing will stop us! You will die!',14,0,100,0,0,0,855,0,0,0,'Daggerspine Marauder - summoned'),
(2775,0,1,'You''ve plundered our treasures too long.  Prepare to meet your watery grave!',14,0,100,0,0,0,854,0,0,0,'Daggerspine Marauder - summoned');

DELETE FROM `spell_target_position` WHERE `id` = 4170;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(4170,0,-2105.67,-2003.05,2.07,5.8);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 4170;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,4170,0,0,31,0,3,2775,0,0,0,'','Cannon Ball can only hit Daggerspine Marauder');
