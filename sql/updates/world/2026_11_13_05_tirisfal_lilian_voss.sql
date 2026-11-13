-- Tirisfal Glades: A Daughter's Embrace - Lilian Voss comes back after a relog, after she dies, and after the player comes back to life
-- Summon Lilian Voss (Guardian) (73306) had no spell_area row, so its aura was saved (Aura::CanBeSaved) while Lilian was not: after a
-- relog the player kept the aura, Lilian was gone and nothing summoned her again. Her action list (6618500, started by High Priest Voss)
-- is the only credit for Lilian's Mission Accomplished (39098), so the quest could not be finished without abandoning it.
-- spell_area casts it again on login and on entering Tirisfal while the quest is incomplete (quest_start_status 1 << 3 = 8; allowed
-- statuses, no quest_end), and a spell with spell_area rows is never saved. Zone 85, not MoP's area 459 only: Sanders' accept cast
-- (SmartAI 13158/0/0) happens in the Scarlet Encampment (4918), and once a spell has spell_area rows SpellInfo::CheckLocation fails
-- it wherever none fits. Once the quest is complete the row no longer fits: no new Lilian; the one in her scene finishes it.
-- Not as a ghost (aura_spell -8326, as Darnell's rows): she would otherwise be summoned at the graveyard and follow the ghost; she
-- comes on resurrection instead (the Ghost aura's removal and Player::ResurrectPlayer -> UpdateZone cast it).
DELETE FROM `spell_area` WHERE `spell` = 73306 AND `area` = 85 AND `quest_start` = 25046;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(73306, 85, 25046, 0, -8326, 0, 0, 0, 2, 1, 8, 0);

-- AddQuest's spell_area cast and Sanders' accept cast would summon two Lilians (Legion does not unsummon an earlier summon of the same
-- slot): spell_summon_lilian_voss_guardian keeps a live Lilian near the player and replaces one that died or was left behind.
DELETE FROM `spell_script_names` WHERE `spell_id` = 73306 AND `ScriptName` = 'spell_summon_lilian_voss_guardian';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(73306, 'spell_summon_lilian_voss_guardian');

-- If Lilian dies while the player lives, the aura stays and spell_area does not cast it again until a relog, a zone change or the
-- player's resurrection. Ours, not sourced: on her death her owner casts Summon Lilian Voss (Guardian) again (triggered; it still has
-- to pass spell_area, so only while the quest is incomplete, in Tirisfal and not as a ghost); spell_summon_lilian_voss_guardian sends
-- the dead one away and lets the new one come, so there is never a second Lilian. Legion's ids 0-3 stay.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 66185 AND `source_type` = 0 AND `id` = 4;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(66185, 0, 4, 0, '', 6, 0, 100, 0, 0, 0, 0, 0, 0, 86, 73306, 2, 23, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 'Lilian Voss - On Death - Owner casts Summon Lilian Voss (Guardian) again (triggered)');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 66185 AND `ScriptName` = '';
