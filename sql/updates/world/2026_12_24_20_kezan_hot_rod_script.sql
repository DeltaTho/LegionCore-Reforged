-- Kezan: the Hot Rod (34840) runs its own script, npc_hot_rod (kezan.cpp, namespace KezanHotRod): the radio when the
-- player gets in, the citizens and Hired Looters knocked aside while he drives forward.
--
-- Legion ran SmartAI on 34840 (rows taken from TDB 7.3.5) and its C++ npc_hot_rod was left out of AddSC_kezan. The rows go:
-- - ids 0-2 (PASSENGER_REMOVED -> INVOKER_CAST 66644 / 66645 / 66646): every exit made the player summon three more
--   permanent homie copies (SummonProperties 2021, nothing evicts them), in any quest state. The homies' follow logic in
--   kezan.cpp replaces them (one copy each, only between 14071 and the 14070 hand-in).
-- - ids 3-8 (PASSENGER_BOARDED / DISTANCE_CREATURE -> SET_DATA on 34957 / 34958 / 34959): their data rows never run,
--   because those entries have ScriptName npc_roling_friends_guard, which wins over AIName (CreatureAISelector.cpp).
-- Nothing else on 34840 changes (VehicleId 448, spells 66300 / 66298 / 66299 on the bar).
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_hot_rod' WHERE `entry` = 34840;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34840 AND `source_type` = 0 AND `id` BETWEEN 0 AND 8;
