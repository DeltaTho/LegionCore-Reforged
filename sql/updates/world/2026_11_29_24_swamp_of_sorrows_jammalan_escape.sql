-- Swamp of Sorrows: Jammal'an the Prophet escapes at a quarter health in Step Three: Prophet (27773).
--
-- Sourced: at about 25 % health he says "Ya not be gettin' me dat easy! Atal'ai gonna rise up..." (BroadcastText 46720;
-- Legion's creature_text 46656 group 0 already holds it, unused) and teleports away; defeating him completes the quest (wiki
-- quest_27773 Notes and Jammal'an_the_Prophet Quotes; Wowhead 27773 2011-01-17 reply [+6]; Itharius's reward text "He has
-- escaped!"). Ours (as MoP d207d770): the visual 87459 Teleport Visual Only, that he vanishes (SmartAI forced despawn:
-- invisible after 1.5 s, removed 5 s later, respawns after spawntimesecs), immune / silenced / passive meanwhile, and a 1 hp
-- floor from spawn so a burst from above 25 % cannot kill him.
--
-- Credit: SMART_ACTION_CALL_KILLEDMONSTER rewards the loot recipient and his group (SmartScript.cpp), and only when there is
-- no loot recipient the players on his threat list (pets credit their owner). MoP's second credit row (target self) is not
-- needed, and its COMBAT_STOP (MoP action 203; Legion 203 is SET_KD) has no Legion equivalent: players stay in combat until
-- he is removed (about 6.5 s). Translated by name through enum_map.py; every parameter read in Legion's SmartScript.cpp.
--
-- Overwrites nothing: rows 0-2 (Earthgrab Totem, Flamestrike, Healing Wave) and the text row stay; AIName is already SmartAI
-- (set again for safety). Adds: smart_scripts 46656 ids 3-19 (none in Legion). Idempotent: DELETE + INSERT of ids 3-19.

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 46656;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 46656 AND `source_type` = 0 AND `id` BETWEEN 3 AND 19;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(46656, 0, 3, 4, '', 2, 0, 100, 1, 0, 25, 0, 0, 0, 33, 46656, 0, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Between 0-25% Health - Kill Credit (loot recipient and group, else his threat list) (No Repeat)'),
(46656, 0, 4, 5, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Say Line 0'),
(46656, 0, 5, 6, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 92, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Interrupt Spellcast'),
(46656, 0, 6, 7, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 117, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Disable Evade'),
(46656, 0, 7, 8, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Stop Auto Attack'),
(46656, 0, 8, 9, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 21, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Stop Combat Movement'),
(46656, 0, 9, 10, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 28, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Remove All Auras'),
(46656, 0, 10, 11, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 87459, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Cast Teleport Visual Only (triggered)'),
(46656, 0, 11, 12, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 18, 8960, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Set Immune To PC and NPC, Silenced'),
(46656, 0, 12, 13, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Set Passive'),
(46656, 0, 13, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1500, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Despawn in 1.5 s (respawns after spawntimesecs)'),
(46656, 0, 14, 15, '', 25, 0, 100, 0, 0, 0, 0, 0, 0, 19, 8960, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - On Reset - Remove Immune To PC and NPC, Silenced'),
(46656, 0, 15, 16, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 8, 2, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Set Aggressive'),
(46656, 0, 16, 17, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 20, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Allow Auto Attack'),
(46656, 0, 17, 18, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 21, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Allow Combat Movement'),
(46656, 0, 18, 19, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 117, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Enable Evade'),
(46656, 0, 19, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 42, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Jammal''an the Prophet - Linked - Set Invincibility 1 HP (the escape at 25 % always runs)');
