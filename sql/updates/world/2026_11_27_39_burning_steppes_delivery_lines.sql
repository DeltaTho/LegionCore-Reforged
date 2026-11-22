-- Burning Steppes: Acride and the three Blackrock commanders speak at their hand-ins; General Thorg'izog yells when he is pulled.
--
-- What was wrong in Legion: none of these lines existed (no creature_text for 48292, 48312, 48314, 48316).
-- What the player sees now:
--   * A Deal With a Dragon 28316 / 28448 handed in: Acride says "Your conspirator has informed me of your plan. ..." (BT 48783).
--   * A Delivery for Thorg'izog 28317 / 28450 handed in: General Thorg'izog yells "Come on boys, let's eat! ..." (BT 48784).
--   * A Delivery for Neeralak 28318 / 28451: Dragon-Lord Neeralak says "I guess I'll just... leave the sleeping imps ..." (48785).
--   * A Delivery for Xi'lun 28319 / 28452: High Warlock Xi'lun says "You know, I'm going to be using this orb ..." (48786).
--   * General Thorg'izog, on every pull: "Lok-Narash! To battle!" (BT 50368).
-- Sourced: the wiki quest pages (MoP research), broadcast_text 48783-48786 / 50368 (hotfixes_legion, frFR present: the texts
--   are sent through their BroadcastTextID); the aggro yell from a Wowhead comment on Glory Amidst Chaos (2012-04-13).
-- Legion mechanism (ours):
--   * Acride (no spells, no SmartAI rows, AIName empty in Legion): SmartAI on quest reward (event 20), as MoP.
--   * The three commanders get the C++ AI npc_bs_blackrock_commander (zone_burning_steppes_vigil.cpp), derived from Legion's
--     generic AggressorAI so that they keep casting their creature_template_spell lists (7.x sniff; SmartAI would silence them):
--     the delivery line from the AI's OnQuestReward hook, the aggro yell from EnterCombat on every pull. The yell is group 5, not
--     the generic AI's TEXT_GROUP_COMBAT 1, which AggressorAI plays for a non-elite on one pull in four only.
-- DEPLOY: the ScriptName must exist in the core at startup; ships with the C++ in the same commit.
-- Ported-From: MoP 5.4.8 9bc2b360 (lines part).
-- Legion rows removed or overwritten: creature_template.AIName of 48292 ('' -> SmartAI), creature_template.ScriptName of 48312,
--   48314, 48316 ('' -> npc_bs_blackrock_commander; AIName stays ''). Nothing else exists for these keys.
-- Idempotent: DELETE + INSERT, absolute UPDATEs.

DELETE FROM `creature_text` WHERE `CreatureID` = 48292 AND `GroupID` = 0;
DELETE FROM `creature_text` WHERE `CreatureID` IN (48312, 48314) AND `GroupID` = 0;
DELETE FROM `creature_text` WHERE `CreatureID` = 48316 AND `GroupID` IN (0, 5);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(48292, 0, 0, 'Your conspirator has informed me of your plan.  I shall see you on the battlefield... painted with the ashes of the elementals.', 12, 0, 100, 0, 0, 0, 48783, 0, 0, 0, 'Acride - A Deal With a Dragon rewarded'),
(48316, 0, 0, 'Come on boys, let''s eat!  My favorite soldier brought enough worg for everyone!', 14, 0, 100, 0, 0, 0, 48784, 0, 0, 0, 'General Thorg''izog - A Delivery for Thorg''izog rewarded (npc_bs_blackrock_commander)'),
(48316, 5, 0, 'Lok-Narash! To battle!', 14, 0, 100, 0, 0, 0, 50368, 0, 0, 0, 'General Thorg''izog - aggro, every pull (npc_bs_blackrock_commander)'),
(48314, 0, 0, 'I guess I''ll just... leave the sleeping imps right over here?  Are these even... imps?  Gah!', 12, 0, 100, 0, 0, 0, 48785, 0, 0, 0, 'Dragon-Lord Neeralak - A Delivery for Neeralak rewarded (npc_bs_blackrock_commander)'),
(48312, 0, 0, 'You know, I''m going to be using this orb to perform a powerful ritual in just a few minutes.  Don''t tell anyone this... but I''ll be summoning a pit lord.  Redridge will bow to the Blackrock!', 12, 0, 100, 0, 0, 0, 48786, 0, 0, 0, 'High Warlock Xi''lun - A Delivery for Xi''lun rewarded (npc_bs_blackrock_commander)');

UPDATE `creature_template` SET `ScriptName` = 'npc_bs_blackrock_commander' WHERE `entry` IN (48312, 48314, 48316);

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 48292 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 48292 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48292, 0, 0, 0, '', 20, 0, 100, 0, 28316, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Acride - On A Deal With a Dragon (A) rewarded - Say 0'),
(48292, 0, 1, 0, '', 20, 0, 100, 0, 28448, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Acride - On A Deal With a Dragon (H) rewarded - Say 0');
