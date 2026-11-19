-- Eastern Plaguelands, Just Encased (27368) at cocooned Gidwin Goldbraids (Terrorweb Tunnel, east mouth).
--
-- 1. "You can count the bodies ... I killed four of them" (quest text): the four nerubians beside Gidwin (Legion spawns 125755
--    Crypt Stalker 5 yd, 125756 Crypt Walker 8 yd, 125748 Crypt Horror 7 yd, 125761 Crypt Slayer 11 yd; the same four spots as
--    MoP's bodies) stood alive and hostile, except the Slayer, which lay in Permanent Feign Death only because Legion put 29266
--    on the Crypt Slayer *template*: so every living Crypt Slayer in the tunnel (125594, 125616, 125680) lay "dead" too.
--    Sourced: both TDBs flag these bodies IMMUNE_TO_PC | IMMUNE_TO_NPC | NOT_SELECTABLE (0x2000300) with the feign-death aura,
--    and TDB 12.1's template addon of 8558 has no aura. The flags go on the four spawns (a non-zero spawn unit_flags replaces
--    the template's), the aura on a creature_addon row each, and the 8558 template aura goes.
-- 2. The reward spell Knockback 50 No Log 70966 is cast by Gidwin on the player (Player::RewardQuest: unit quest giver,
--    KNOCK_BACK effect, TargetA SRC_CASTER), as a 35 yd area around Gidwin with no condition: it threw every unit near him.
--    Ours (as MoP's fix, adapted: Legion's caster is Gidwin, not the player): only players who have handed in Just Encased are
--    hit. The spell runs after the reward is saved, so the one handing in qualifies; Gidwin and the bodies do not.

UPDATE `creature` SET `unit_flags` = 33555200 WHERE `guid` IN (125755, 125756, 125748, 125761) AND `id` IN (8555, 8556, 8557, 8558);

DELETE FROM `creature_addon` WHERE `guid` IN (125755, 125756, 125748, 125761);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(125755, 0, 0, 0, 1, 0, '29266'),
(125756, 0, 0, 0, 1, 0, '29266'),
(125748, 0, 0, 0, 1, 0, '29266'),
(125761, 0, 0, 0, 1, 0, '29266');

UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 8558 AND `auras` = '29266';

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 70966;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 1, 70966, 0, 0, 8, 0, 27368, 0, 0, 0, 0, '', 'Knockback 50 No Log (Just Encased reward, cast by Gidwin) - only players who handed in Just Encased');
