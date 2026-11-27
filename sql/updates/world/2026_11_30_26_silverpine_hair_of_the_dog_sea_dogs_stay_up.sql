-- Silverpine Forest: Hair of the Dog (27226) - Orc Sea Dogs (45196) lay back down and slid along the ground (playtest), both after
-- being roused and, unroused, when the player fought a Hillsbrad Worgen (45255, spawned among them) nearby.
-- The lying pose is the sea dog's Mortally Wounded aura 84511 (7.3.5: one dummy aura, infinite). Legion had it twice: in
-- creature_template_addon.auras and cast by SmartAI on respawn. Every evade runs CreatureAI::_EnterEvadeMode, which strips all
-- auras and calls LoadCreaturesAddon, so 84511 came back and the dog walked home under it:
-- - roused: the action list removes 84511, sends the dog at a worgen (attack 45255 within 15 yd); the fight ends, it evades, 84511
--   is re-added and it slides back to its spawn point;
-- - unroused: 45196 has TypeFlags CAN_ASSIST (0x1000) and the default aggressive react state, so SmartAI::AssistPlayerInCombat
--   starts an attack on a worgen fighting a nearby player (Unit::Attack ignores its IMMUNE_TO_NPC flag); the evade strips 84511
--   (it stands), re-adds it from the addon (it lies down) and moves it home lying.
-- MoP (mop_world) has no addon aura for 45196: SmartAI adds 84511 on respawn and sets the react state to aggressive when roused.
-- (TDB keeps the sniffed addon aura but has no script for the quest.)
-- 1. 45196 addon: no auras; the respawn event adds 84511 (add-aura like MoP, instead of a triggered cast) and makes the dog passive,
--    so a sleeping dog never joins a fight (SmartAI::MoveInLineOfSight returns for passive creatures; CanAssistTo needs aggressive).
-- 2. 4519600 (roused): aggressive again before it picks its worgen fight (ids 9-10 move to 10-11). After that fight it evades
--    standing and walks home; the action list still despawns it 40 s later.
-- Quest credit is unchanged (spellhit 84514 -> killed monster 45196 to the invoker).

-- 1. Sleeping sea dogs
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 45196;

DELETE FROM `smart_scripts` WHERE `entryorguid` = 45196 AND `source_type` = 0 AND `id` IN (2, 3, 4);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45196, 0, 2, 3, '', 11, 0, 100, 0, 0, 0, 0, 0, 0, 75, 84511, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Orc Sea Dog - On Respawn - Add Aura Mortally Wounded'),
(45196, 0, 3, 4, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 33408, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Orc Sea Dog - Linked - Set Unit Flags'),
(45196, 0, 4, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Orc Sea Dog - Linked - Set React Passive');

-- 2. Roused sea dogs fight
DELETE FROM `smart_scripts` WHERE `entryorguid` = 4519600 AND `source_type` = 9 AND `id` IN (9, 10, 11);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(4519600, 9, 9, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Orc Sea Dog - Action list - Set React Aggressive'),
(4519600, 9, 10, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 11, 45255, 15, 0, 0, 0, 0, 0, 0, 'Orc Sea Dog - Action list - Attack Hillsbrad Worgen'),
(4519600, 9, 11, 0, '', 0, 0, 100, 0, 40000, 40000, 0, 0, 0, 41, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Orc Sea Dog - Action list - Despawn');

-- Review follow-up: the barrel only rouses a dog that still lies Mortally Wounded (84511). A roused dog that evaded had its
-- spellhit cooldown reset and could be roused again for a second credit.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceGroup` = 7 AND `SourceEntry` = 84514 AND `SourceId` = 0 AND `ElseGroup` = 0 AND `ConditionTypeOrReference` = 1 AND `ConditionValue1` = 84511;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 7, 84514, 0, 0, 1, 0, 84511, 0, 0, 0, 0, '', 'Barrel of Explosive Ale - target Orc Sea Dog must still be Mortally Wounded');
