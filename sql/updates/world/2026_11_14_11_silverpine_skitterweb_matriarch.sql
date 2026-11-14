-- Silverpine Forest, the Skittering Dark: the Skitterweb Matriarch (Deeper into Darkness, 27094) lurks on the ceiling and drops on
-- whoever comes near, climbing back up her web when she gets home (npc_silverpine_skitterweb_matriarch, ported from MoP /
-- TrinityCore).
-- Not MoP's flags_extra 512: in Legion 0x200 is CREATURE_FLAG_EXTRA_PERSONAL_LOOT (Creature.h:75), and NO_MOVE_FLAGS_UPDATE is
-- commented out of Creature::UpdateMovementFlags. Legion's own model keeps her gravity off while she is in the air:
-- creature_template_movement Flight 1 (gravity disabled in the air, Creature.cpp:919-926), Ground 1 (walks when on the floor).
-- Creature::UpdateMovementFlags runs on every creature update and resets a scripted SetDisableGravity on a creature without a
-- flight state, which is why the row is needed. Legion's npcflag 3 (gossip + quest giver) on a hostile spider goes (TDB 4.4.2 and MoP: 0).
UPDATE `creature_template` SET `AIName` = '', `npcflag` = 0, `ScriptName` = 'npc_silverpine_skitterweb_matriarch' WHERE `entry` = 44906;
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 44906;
INSERT INTO `creature_template_movement` (`CreatureId`, `Ground`, `Swim`, `Flight`, `Rooted`, `Random`, `InteractionPauseTimer`) VALUES
(44906, 1, 0, 1, NULL, 0, NULL);

-- Skitterweb Web (83827, cast every few seconds by her template aura 83826, which Legion already has): the strands reach only the
-- Skitterweb Invisible Stalkers above her (TDB condition), not anyone standing in the area
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 83827;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 83827, 0, 0, 31, 0, 3, 44908, 0, 0, 0, '', 'Skitterweb Web - Target Skitterweb Invisible Stalker');

-- She keeps a fixed level 13 in Legion while the spiders around her scale 10-60 (2026_11_14_73): she scales the same way (ours,
-- following the zone's own rows).
DELETE FROM `creature_template_scaling` WHERE `Entry` = 44906;
INSERT INTO `creature_template_scaling` (`Entry`, `LevelScalingMin`, `LevelScalingMax`, `LevelScalingDeltaMin`, `LevelScalingDeltaMax`, `LevelScalingDuration`) VALUES
(44906, 10, 60, 0, 0, 0);
