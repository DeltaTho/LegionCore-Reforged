-- Azshara (A3): Gunk in the Trunk (14209): the Tinkering click on Clubnik's Dozer 35526. ADAPT of MoP.
-- DEPENDS ON scope B4's Dozercism file (14423): row id 1 has event_phase_mask 5 (SmartAI phases 1 idle, 3 priest inbound)
-- and only B4's rows set those phases; and Legion's present id 0 links to id 1 (its "Start Attack"), which this file
-- replaces: B4's file rewrites id 0. NEVER APPLY THIS FILE WITHOUT B4's: alone, the click would do nothing.
-- Shared actor: this file owns SmartAI id 1, list 3552600, creature_text groups 0-1 and the 67688 spellclick; B4 owns
-- ids 0 and 2-17, text group 2 and the template (unit_flags, VehicleId, position).
-- Legion today: the click casts Ghostly Backfire 67689 at once (no cast bar, no emotes) and the Exhaust appears on the
-- player (67687 has no spell_target_position, Spell.cpp TARGET_DEST_DB falls back to the object target).
-- Sourced (wiki, MR evidence 14209): cast bar "Tinkering", emotes 35867 then 35868, "An Ectoplasmic Exhaust spawns".

-- cast_flags, user_type 1 (friend: a Horde player is, an enraged dozer on faction 14 no longer is clickable) and add_npc_flag are Legion's own values of the row it replaces
-- cast_flags 1, user_type 1 (friend: faction 1933 is friendly to Horde players; an enraged dozer on faction 14 is not
-- clickable) and add_npc_flag 1 are Legion's own values of the row replaced
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 35526 AND `spell_id` IN (67688, 67689);
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`, `add_npc_flag`) VALUES (35526, 67688, 1, 1, 1);
-- Legion's rows for the old click: its quest condition, and "no Exhaust within 30 yd" on 67689, which would leave a second
-- player's Tinkering with the emotes and no Exhaust of his own
DELETE FROM `conditions` WHERE (`SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 35526 AND `SourceEntry` IN (67688, 67689))
 OR (`SourceTypeOrReferenceId` = 17 AND `SourceGroup` = 0 AND `SourceEntry` = 67689)
 OR (`SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 67688);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 35526, 67688, 0, 0, 9, 0, 14209, 0, 0, 0, 0, '', 'Clubnik''s Dozer: Tinkering spellclick only while Gunk in the Trunk is incomplete'),
(13, 1, 67688, 0, 0, 31, 0, 3, 35526, 0, 0, 0, '', 'Tinkering targets Clubnik''s Dozer');

DELETE FROM `smart_scripts` WHERE (`entryorguid` = 35526 AND `source_type` = 0 AND `id` = 1) OR (`entryorguid` = 3552600 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35526, 0, 1, 0, '', 8, 5, 100, 0, 67688, 0, 3000, 3000, 0, 80, 3552600, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Clubnik''s Dozer - On Spellhit Tinkering (idle or priest inbound) - Run Script'),
(3552600, 9, 0, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Clubnik''s Dozer - Script - Emote 35867 at invoker'),
(3552600, 9, 1, 0, '', 0, 0, 100, 0, 2000, 2000, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Clubnik''s Dozer - Script - Emote 35868'),
(3552600, 9, 2, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 67690, 2, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Clubnik''s Dozer - Script - Cast Smoke'),
(3552600, 9, 3, 0, '', 0, 0, 100, 0, 0, 0, 0, 0, 0, 11, 67689, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Clubnik''s Dozer - Script - Cast Ghostly Backfire on invoker (forces 67687)');

DELETE FROM `creature_text` WHERE `CreatureID` = 35526 AND `GroupID` IN (0, 1);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(35526, 0, 0, '$n pops open the engine hatch and mucks around with the machine''s innards...', 16, 0, 100, 0, 0, 0, 35867, 0, 0, 0, 'Clubnik''s Dozer - Tinkering'),
(35526, 1, 0, '%s shudders as piles of green sludge ooze out of the exhaust pipes!', 16, 0, 100, 0, 0, 0, 35868, 0, 0, 0, 'Clubnik''s Dozer - exhaust');

-- 67687 He slimed me summons at TARGET_DEST_DB: beside the dozer's sniffed spot (TDB 12.1 2909.2,-5032.95)
DELETE FROM `spell_target_position` WHERE `id` = 67687;
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES (67687, 1, 2910.2, -5032.4, 127.0, 0);

-- The Exhaust goes for whoever raised it and leaves when it evades. Legion's id 1 (on death: add item 48780 to the
-- killer) goes: creature_loot_template 35558 already drops 48780 at 100% for players on the quest, and the row handed
-- the quest item to any killer.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35558 AND `source_type` = 0 AND `id` IN (1, 2);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35558, 0, 1, 0, '', 54, 0, 100, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Ectoplasmic Exhaust - On Just Summoned - Attack summoner'),
(35558, 0, 2, 0, '', 7, 0, 100, 0, 0, 0, 0, 0, 0, 41, 1000, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Ectoplasmic Exhaust - On Evade - Despawn');
