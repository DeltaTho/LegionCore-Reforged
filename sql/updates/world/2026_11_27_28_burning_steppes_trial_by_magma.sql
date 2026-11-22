-- Burning Steppes: Trial by Magma 28266 / 28438 - Wyrtle Spreelthonket 48159 offers "I'd like to challenge your magma lord to a fight."
-- while the Trial is in progress, yells, and releases the bound Magma Lord Kolob 48156 on the challenger; on Kolob's death Wyrtle
-- "Nooo! My baby..." and General Thorg'izog 48133 "Ah ha ha! Well done!". Kolob stays bound (immune to players, passive) until then,
-- so he no longer attacks every player who comes to the General.
-- Not here: the Abuse of Power push on accepting I Am the Law / I Am the Lash (MoP's General rows 0-1) belongs to section D's
-- PlayerScript (gate ruling R1: it also covers party-shared accepts, which reach no creature hook in Legion).
--
-- Ported from MoP 5.4.8 e7de7936 (final state), translated: QUESTSTATE conditions as QUESTTAKEN. Legion already had Kolob's IMMUNE_TO_PC (template 33024), the gossip menu 12397 with its option and
-- frFR locale, Wyrtle's yell 48375 as text group 0 (kept) and the gossip option shown by OptionNpc 0 + npcflag GOSSIP (MoP's
-- OptionNpcflag fix is not needed). Legion-only: Wyrtle had gossip_menu_id 0, so the menu never showed.
-- Kolob gets SmartAI: his Gout of Flame 80549 (creature_template_spell, cast by the generic AI until now) moves to row 0.
-- Nothing of Legion's is removed: 48133 / 48156 / 48159 had no smart_scripts, no conditions; 48133 no texts; 48159 texts 0 and 3 kept.
-- SOURCED: wiki/comments (Kolob "hostile, but cannot be attacked, yet", the option, the lines 48375 / 48376 / 48387). OURS: the mechanism, 48385 "indisposed" (attribution by id block), the 3 s before the General's line.

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` IN (48133, 48156, 48159) AND `ScriptName` = '';
UPDATE `creature_template` SET `gossip_menu_id` = 12397 WHERE `entry` = 48159;

DELETE FROM `creature_text` WHERE `CreatureID` = 48159 AND `GroupID` IN (1, 2);
DELETE FROM `creature_text` WHERE `CreatureID` = 48133 AND `GroupID` = 0;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(48159, 1, 0, 'The magma lord is a little... indisposed right now.  Stick around, this won''t take more than a minute or two.', 12, 0, 100, 0, 0, 0, 48385, 0, 0, 0, 'Wyrtle Spreelthonket - Kolob dead or busy'),
(48159, 2, 0, 'Nooo!  My baby...', 12, 0, 100, 0, 0, 0, 48376, 0, 0, 0, 'Wyrtle Spreelthonket - Kolob defeated'),
(48133, 0, 0, 'Ah ha ha!  Well done!', 12, 0, 100, 0, 0, 0, 48387, 0, 0, 0, 'General Thorg''izog - Kolob defeated');

-- Kolob: phase 1 = bound, phase 2 = fighting the challenger; the "busy" row (4) before the release chain (5-9), as ProcessEventsFor
-- checks each row's phase when it reaches it.
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 48156 AND `id` BETWEEN 0 AND 11)
  OR (`entryorguid` = 48159 AND `id` BETWEEN 0 AND 9) OR (`entryorguid` = 48133 AND `id` BETWEEN 0 AND 3));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(48156, 0, 0, 0, '', 0, 0, 100, 0, 5000, 8000, 12000, 15000, 0, 11, 80549, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Magma Lord Kolob - In Combat - Cast Gout of Flame'),
(48156, 0, 1, 2, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 18, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Magma Lord Kolob - On Reset - Set IMMUNE_TO_PC (bound)'),
(48156, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Magma Lord Kolob - On Reset - Set Passive'),
(48156, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Magma Lord Kolob - On Reset - Set Phase 1'),
(48156, 0, 4, 0, '', 38, 2, 100, 0, 1, 1, 0, 0, 0, 45, 3, 1, 0, 0, 0, 0, 19, 48159, 40, 0, 0, 0, 0, 0, 0, 'Magma Lord Kolob - On Data 1 1 (busy) - Set Data 3 1 on Wyrtle'),
(48156, 0, 5, 6, '', 38, 1, 100, 0, 1, 1, 0, 0, 0, 19, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Magma Lord Kolob - On Data 1 1 (bound) - Remove IMMUNE_TO_PC'),
(48156, 0, 6, 7, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Magma Lord Kolob - On Data 1 1 - Set Aggressive'),
(48156, 0, 7, 8, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 22, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Magma Lord Kolob - On Data 1 1 - Set Phase 2'),
(48156, 0, 8, 9, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 12, 1, 0, 0, 0, 0, 0, 0, 0, 'Magma Lord Kolob - On Data 1 1 - Attack the challenger (stored 1)'),
(48156, 0, 9, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 4, 1, 0, 0, 0, 0, 19, 48159, 40, 0, 0, 0, 0, 0, 0, 'Magma Lord Kolob - On Data 1 1 - Set Data 4 1 on Wyrtle (yell)'),
(48156, 0, 10, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 45, 2, 1, 0, 0, 0, 0, 19, 48159, 100, 0, 0, 0, 0, 0, 0, 'Magma Lord Kolob - On Death - Set Data 2 1 on Wyrtle'),
(48156, 0, 11, 0, '', 7, 0, 100, 0, 0, 0, 0, 0, 0, 18, 256, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Magma Lord Kolob - On Evade - Set IMMUNE_TO_PC'),
(48159, 0, 0, 1, '', 62, 0, 100, 0, 12397, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Wyrtle Spreelthonket - On Gossip Option 0 (Kolob alive) - Close Gossip'),
(48159, 0, 1, 2, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 64, 1, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Wyrtle Spreelthonket - On Gossip Option 0 - Store Challenger'),
(48159, 0, 2, 3, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 100, 1, 0, 0, 0, 0, 0, 19, 48156, 40, 0, 0, 0, 0, 0, 0, 'Wyrtle Spreelthonket - On Gossip Option 0 - Send Challenger to Kolob'),
(48159, 0, 3, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 48156, 40, 0, 0, 0, 0, 0, 0, 'Wyrtle Spreelthonket - On Gossip Option 0 - Set Data 1 1 on Kolob'),
(48159, 0, 4, 5, '', 62, 0, 100, 0, 12397, 0, 0, 0, 0, 72, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Wyrtle Spreelthonket - On Gossip Option 0 (Kolob dead) - Close Gossip'),
(48159, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wyrtle Spreelthonket - On Gossip Option 0 (Kolob dead) - Say Indisposed'),
(48159, 0, 6, 0, '', 38, 0, 100, 0, 3, 1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wyrtle Spreelthonket - On Data 3 1 (Kolob busy) - Say Indisposed'),
(48159, 0, 7, 0, '', 38, 0, 100, 0, 4, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wyrtle Spreelthonket - On Data 4 1 (Kolob released) - Yell Challenger'),
(48159, 0, 8, 9, '', 38, 0, 100, 0, 2, 1, 0, 0, 0, 1, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Wyrtle Spreelthonket - On Data 2 1 (Kolob died) - Say My Baby'),
(48159, 0, 9, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 45, 1, 1, 0, 0, 0, 0, 19, 48133, 30, 0, 0, 0, 0, 0, 0, 'Wyrtle Spreelthonket - On Data 2 1 - Set Data 1 1 on Thorg''izog'),
(48133, 0, 0, 0, '', 38, 0, 100, 0, 1, 1, 0, 0, 0, 67, 1, 3000, 3000, 0, 0, 100, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'General Thorg''izog - On Data 1 1 (Kolob died) - Timed Event 1 in 3 s'),
(48133, 0, 1, 0, '', 59, 0, 100, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'General Thorg''izog - On Timed Event 1 - Say Well Done');

-- The option only while a Trial by Magma is in the log (QUESTTAKEN = incomplete, as MoP's QUESTSTATE mask 8). The select rows are
-- gated on the quest too: sGossipSelect runs before the menu check (port-traps, Arathi). Release while Kolob lives, "indisposed"
-- while he is dead.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 12397 AND `SourceEntry` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` IN (1, 5) AND `SourceEntry` = 48159 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12397, 0, 0, 0, 9, 0, 28266, 0, 0, 0, 0, '', 'Wyrtle - challenge option while Trial by Magma (A) is in progress'),
(15, 12397, 0, 0, 1, 9, 0, 28438, 0, 0, 0, 0, '', 'Wyrtle - challenge option while Trial by Magma (H) is in progress'),
(22, 1, 48159, 0, 0, 29, 1, 48156, 40, 0, 0, 0, '', 'Wyrtle - release only while Kolob is alive'),
(22, 1, 48159, 0, 0, 9, 0, 28266, 0, 0, 0, 0, '', 'Wyrtle - release only with Trial by Magma (A) in progress'),
(22, 1, 48159, 0, 1, 29, 1, 48156, 40, 0, 0, 0, '', 'Wyrtle - release only while Kolob is alive'),
(22, 1, 48159, 0, 1, 9, 0, 28438, 0, 0, 0, 0, '', 'Wyrtle - release only with Trial by Magma (H) in progress'),
(22, 5, 48159, 0, 0, 29, 1, 48156, 40, 0, 1, 0, '', 'Wyrtle - indisposed while Kolob is dead'),
(22, 5, 48159, 0, 0, 9, 0, 28266, 0, 0, 0, 0, '', 'Wyrtle - indisposed: Trial by Magma (A) in progress'),
(22, 5, 48159, 0, 1, 29, 1, 48156, 40, 0, 1, 0, '', 'Wyrtle - indisposed while Kolob is dead'),
(22, 5, 48159, 0, 1, 9, 0, 28438, 0, 0, 0, 0, '', 'Wyrtle - indisposed: Trial by Magma (H) in progress');
