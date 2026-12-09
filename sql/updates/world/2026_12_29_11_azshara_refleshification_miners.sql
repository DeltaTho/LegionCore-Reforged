-- Azshara, 14194 Refleshification and the Mountainfoot Miners 35257 (data only; works with or without the Stone Cold
-- scripts of 2026_12_29_12). Dossier A2-mountainfoot-and-kalec-crossing, port-table rows 81 and 87.
--
-- What the player sees: The Refleshifier on a stone miner: the stone clears, the miner says one of his eight lines
-- ("I'm free!", "I quit, I QUIT!", ...), runs about 15 yd and is gone; before, he was freed without a word and
-- strolled about. The item is refused on anything that is not a Mountainfoot Miner ("invalid target"). A miner shows
-- its cogwheel only to a player who has Stone Cold (14165) in the log: before, anybody could click one, and a click
-- by a mounted or shapeshifted player (whose Lugging a Goblin cast fails) turned the miner to flesh for good.
--
-- Sourced: both TDBs give the miners one template aura, 67024 Stonified (UWOW has 67023, the same stun with another
-- visual kit); the eight lines are broadcast texts 35570-35575, 35581, 35582 (Wowhead 2011-09-11 [+12] and the wiki:
-- the freed miner speaks and runs off); MoP's source-18 condition "14165 taken" on the click (Wowhead 2010-11-24:
-- the cogwheel appears with the quest).
-- Ours: clearing the spellclick flag while a freed miner runs (a respawn restores the template's npcflag:
-- Creature::setDeathState JUST_RESPAWNED), and "run 15 yd forward" for UWOW's random stroll.
-- Idempotent: guarded UPDATEs; DELETE + INSERT.

-- 1. The stone look of both TDBs. The two rows that take the aura off follow it.
UPDATE `creature_template_addon` SET `auras` = '67024' WHERE `entry` = 35257 AND `auras` = '67023';
UPDATE `smart_scripts` SET `action_param1` = 67024 WHERE `entryorguid` = 35257 AND `source_type` = 0 AND `id` = 2 AND `action_type` = 28 AND `action_param1` = 67023;
UPDATE `smart_scripts` SET `action_param1` = 67024 WHERE `entryorguid` = 3525700 AND `source_type` = 9 AND `id` = 0 AND `action_type` = 28 AND `action_param1` = 67023;

-- 2. The freed miner's eight lines (frFR comes with the broadcast texts).
DELETE FROM `creature_text` WHERE `CreatureID` = 35257 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(35257,0,0,'I''m free!',12,0,100,0,0,0,35570,0,0,0,'Mountainfoot Miner - freed by The Refleshifier (14194)'),
(35257,0,1,'I''m outta here...',12,0,100,0,0,0,35571,0,0,0,'Mountainfoot Miner - freed by The Refleshifier (14194)'),
(35257,0,2,'The nightmare is over!',12,0,100,0,0,0,35572,0,0,0,'Mountainfoot Miner - freed by The Refleshifier (14194)'),
(35257,0,3,'I can still clock in for the time I was petrified, right?',12,0,100,0,0,0,35573,0,0,0,'Mountainfoot Miner - freed by The Refleshifier (14194)'),
(35257,0,4,'Give that $gman:woman; a raise!',12,0,100,0,0,0,35574,0,0,0,'Mountainfoot Miner - freed by The Refleshifier (14194)'),
(35257,0,5,'No job is worth this!',12,0,100,0,0,0,35575,0,0,0,'Mountainfoot Miner - freed by The Refleshifier (14194)'),
(35257,0,6,'I quit, I QUIT!',12,0,100,0,0,0,35581,0,0,0,'Mountainfoot Miner - freed by The Refleshifier (14194)'),
(35257,0,7,'That was surprisingly restful.',12,0,100,0,0,0,35582,0,0,0,'Mountainfoot Miner - freed by The Refleshifier (14194)');

-- 3. The freeing chain. Legion's rows 1-5 stay (on spellhit 67362, once per spawn: credit 35375 to the caster, stone
--    off, 67367 Refleshified, despawn after 6 s); row 4 was RANDOM_MOVE 20 (a walk) and becomes "run", and the chain
--    goes on: the line (the caster is the invoker, so $g follows the player), no click while he runs, 15 yd forward.
UPDATE `smart_scripts` SET `action_type` = 59, `action_param1` = 1, `comment` = 'Mountainfoot Miner - Linked - Set Run'
WHERE `entryorguid` = 35257 AND `source_type` = 0 AND `id` = 4 AND `action_type` IN (59, 89);
UPDATE `smart_scripts` SET `link` = 9 WHERE `entryorguid` = 35257 AND `source_type` = 0 AND `id` = 5 AND `action_type` = 41;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35257 AND `source_type` = 0 AND `id` IN (9, 10, 11);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35257,0,9,10,'',61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Mountainfoot Miner - Linked - Say Line 0 (freed)'),
(35257,0,10,11,'',61,0,100,0,0,0,0,0,0,83,16777216,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Mountainfoot Miner - Linked - Remove Npc Flag Spellclick'),
(35257,0,11,0,'',61,0,100,0,0,0,0,0,0,46,15,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Mountainfoot Miner - Linked - Move Forward 15 yd');

-- 4. The Refleshifier takes Mountainfoot Miners only. Legion's row (13,1,67362: entry 35257) is never read: the
--    spell's one effect targets TARGET_UNIT_TARGET_ANY, and implicit-target conditions are applied to nearby, cone,
--    area and chain selections only (Spell.cpp). Source 17 is checked in Spell::CheckCast against the explicit target
--    (ConditionTarget 1) and fails with SPELL_FAILED_BAD_TARGETS. The source-13 row is left as it is.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceGroup` = 0 AND `SourceEntry` = 67362;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,67362,0,0,31,1,3,35257,0,0,0,'','Refleshification - the target is a Mountainfoot Miner');

-- 5. The cogwheel is for Stone Cold players (CONDITION_QUESTTAKEN 9 is "incomplete" in Legion: once the miner is
--    delivered the quest is complete and the miners stop being clickable).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 35257 AND `SourceEntry` = 67032;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18,35257,67032,0,0,9,0,14165,0,0,0,0,'','Mountainfoot Miner - Lugging a Goblin click needs Stone Cold (14165) in the log');
