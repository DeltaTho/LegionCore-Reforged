-- Burning Steppes, Done Nothing Wrong (28172 / 28417): a Fettered Whelpling frees itself (item to the bags, whelp gone until its
-- respawn) only for a player who does not hold that colour's Freed Whelpling yet; a second click on the same colour leaves the
-- whelp chained for the next player.
-- Legion before [V]: the click works by SmartAI (npcflag SPELLCLICK, no npc_spellclick_spells row, so Unit::HandleSpellClick calls
-- SmartAI::OnSpellClick -> event 73, rows 47814/47820/47821/47822 id 1 ADD_ITEM to the clicker + linked id 2 FORCE_DESPAWN), gated
-- by conditions 22/2/<entry> QUESTTAKEN 28417 (ElseGroup 0) or 28172 (ElseGroup 1); the whelps are phased to quest holders (PhaseId
-- 1001, phase_definitions 46/2). A player already holding the item still made the whelp vanish (ADD_ITEM fails, the despawn runs).
-- Ours (MoP 1c81be71's "that colour not yet held" condition, here on Legion's SmartAI event instead of a spellclick row).
-- Not ported from 1c81be71: the private Freed Whelpling summon (90368-90371) and its fly-off (MoP's own design; Legion's SmartAI
-- has no move-offset action: 114 is RISE_UP, declared but not implemented); unit_flags 0 (Legion already 0).
-- Legion rows: none removed or overwritten (four condition pairs added beside Legion's QUESTTAKEN rows, same ElseGroups).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=2 AND `SourceEntry` IN (47814,47820,47821,47822) AND `ConditionTypeOrReference`=2;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,2,47814,0,0,2,0,63114,1,1,1,0,'','Fettered Red Whelpling - clicker holds no Freed Red Whelpling yet (bags or bank)'),
(22,2,47814,0,1,2,0,63114,1,1,1,0,'','Fettered Red Whelpling - clicker holds no Freed Red Whelpling yet (bags or bank)'),
(22,2,47820,0,0,2,0,63116,1,1,1,0,'','Fettered Green Whelpling - clicker holds no Freed Green Whelpling yet (bags or bank)'),
(22,2,47820,0,1,2,0,63116,1,1,1,0,'','Fettered Green Whelpling - clicker holds no Freed Green Whelpling yet (bags or bank)'),
(22,2,47821,0,0,2,0,63117,1,1,1,0,'','Fettered Blue Whelpling - clicker holds no Freed Blue Whelpling yet (bags or bank)'),
(22,2,47821,0,1,2,0,63117,1,1,1,0,'','Fettered Blue Whelpling - clicker holds no Freed Blue Whelpling yet (bags or bank)'),
(22,2,47822,0,0,2,0,63119,1,1,1,0,'','Fettered Bronze Whelpling - clicker holds no Freed Bronze Whelpling yet (bags or bank)'),
(22,2,47822,0,1,2,0,63119,1,1,1,0,'','Fettered Bronze Whelpling - clicker holds no Freed Bronze Whelpling yet (bags or bank)');
