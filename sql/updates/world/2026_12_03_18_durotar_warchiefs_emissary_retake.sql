-- Durotar, Bladefist Bay: Warchief's Emissary (25266, goblins) can be taken again from the Kor'kron Loyalist after an abandon.
-- Legion: Thrall 38935 is its only starter, and both his spawns are on the Lost Isles (map 648, guids 242408/243122, late goblin
-- phase masks 16384/65536). A goblin reaches Durotar by Sassy's sail (74924 -> 74029, a one-way teleport to Bladefist Bay) and
-- nothing in Legion takes him back to map 648 (no areatrigger_teleport to it; its spell_target_position rows are the Lost Isles'
-- own teleports). So a goblin who abandons 25266 in Durotar can never take it again, and Message for Garrosh (25267, PrevQuestID
-- 25266) and the chain after it (25275, PrevQuestID 25267) are closed to him for good.
-- Now: the Kor'kron Loyalist 39609 on the dock, already its ender, also starts it. Quest prerequisites stay as they are (PrevQuestID
-- 25265), so only a goblin who has done the Lost Isles and not yet handed 25266 in is offered it: on a normal run he arrives with
-- it in his log and is never offered it here. It is complete on accept (StartItem 52582 is its objective, given again on accept).
-- Ours (as MoP 4bdd3040's kept row, against both TDBs, which have Thrall only). The Darkspear Loyalist 86884 (Legion-intro phases
-- 7553/7554, also its ender) gets the same row so the 7.x layer behaves the same.
DELETE FROM `creature_queststarter` WHERE `quest` = 25266 AND `id` IN (39609, 86884);
INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES
(39609, 25266),
(86884, 25266);
