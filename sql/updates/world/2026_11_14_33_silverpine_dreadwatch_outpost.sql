-- Break in Communications: Dreadwatch Outpost (27349): "Investigate Dreadwatch Outpost" is an area-trigger objective
-- (quest_objectives 266335, type 10) and no area trigger was linked to it, so it was never met. The quest carries the
-- auto-complete flag (handed in over the F.C.D.) but Legion lets such a quest be handed in only once its objectives are done
-- (Quest::IsAutoComplete is QuestType 0; this one is 2), so the chain stopped here.
-- The Cataclysm Classic world database gives AreaTrigger 6246 (Dreadwatch Outpost, a box at -1225,1788). In Legion the trigger
-- must be listed in areatrigger_questender: AreaTriggerDataStoreMgr::LoadQuestAreaTriggers clears the store that LoadQuests
-- fills from the objectives' ObjectID, so only this table counts (the objective's ObjectID -1 is left as Legion has it).
-- The trigger carries phase 274 in AreaTrigger.db2: the client fires it only for a player in that phase, which
-- 2026_11_14_31 gives to the Horde storyline in the Ruins of Gilneas. (MoP 986_45.)
DELETE FROM `areatrigger_questender` WHERE `id`=6246;
INSERT INTO `areatrigger_questender` (`id`, `quest`) VALUES
(6246, 27349);
