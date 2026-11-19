-- Eastern Plaguelands, Fiona's Caravan: the eight caravan buffs (27555-27562) can be taken again and again, only one is held
-- at a time, each is offered once its owner has joined the caravan, and Hidden Stashes drop for a player with Fiona's Lucky
-- Charm (and only for him).
--
--  * Before (Legion): each buff quest could be taken once per character (SpecialFlags 0: a rewarded non-repeatable quest
--    reports QUEST_STATUS_REWARDED, Player::GetQuestStatus), all eight were offered from the first visit (PrevQuestID 0) and
--    stacked, and Hidden Stash 61387 never dropped for anyone: its 103 creature_loot_template rows are QuestRequired 1 and no
--    quest asks for the item (Loot::AllowedForPlayer -> Player::HasQuestForItem is false), so the charm did nothing.
--  * Sourced: "repeatable = Yes" on all eight wiki pages, "I can click this question mark at the caravan endless times"
--    (Wowhead 881665); one buff at a time (956654 [+7], newhon63, Duvvani); the charm adds the stash to the zone's loot
--    (Vlad [+85]); the members' recruitment quests from achievement 5442 Full Caravan (Achievement_Criteria): Gidwin 27368,
--    Tarenar 27371, Argus 27448, Pamela 27390, Vex'tul 27449, Rimblat 27457; Beezil's Cog only once Beezil has joined (wiki).
--  * Ours (MoP's, user-tested): the charm's gate 27372 (Fiona's own criterion is a spell credit, no quest), Beezil's Cog on his
--    flag quest 27563 (rewarded by the Beezil gossip script, event brief E-5; until it is in, the Cog cannot be taken), the
--    spell_group id 85612 with stack rule 1 EXCLUSIVE (SpellAuras.cpp Aura::CanStackWith returns false, the old buff goes).
--  * Kept from Legion: the stash's rates (0.25-14.1 %, 100 % from the rare Fene-mal 50813), its money (item_template_addon 122-366 copper; MoP had none and added
--    200-300 after a user report) and Mr. Grubbs at 35 % in item_loot_template.
--  * Two of the 103 loot tables are not only Eastern Plaguelands mobs (8596 Plaguehound Runt also in Western Plaguelands; 10820
--    Duke Ragereaver in Stratholme): the charm is a zone-139 aura, so no stash drops there, as on retail.

-- One buff at a time.
DELETE FROM `spell_group` WHERE `id`=85612;
INSERT INTO `spell_group` (`id`,`spell_id`) VALUES
(85612,85612),(85612,85613),(85612,85614),(85612,85615),(85612,85616),(85612,85617),(85612,85618),(85612,85619);
DELETE FROM `spell_group_stack_rules` WHERE `group_id`=85612;
INSERT INTO `spell_group_stack_rules` (`group_id`,`stack_rule`) VALUES (85612,1);

-- Repeatable, and each offered once its owner has joined.
UPDATE `quest_template_addon` SET `SpecialFlags`=1, `PrevQuestID`=27372 WHERE `ID`=27555; -- Fiona's Lucky Charm
UPDATE `quest_template_addon` SET `SpecialFlags`=1, `PrevQuestID`=27368 WHERE `ID`=27556; -- Gidwin's Weapon Oil
UPDATE `quest_template_addon` SET `SpecialFlags`=1, `PrevQuestID`=27371 WHERE `ID`=27557; -- Tarenar's Talisman
UPDATE `quest_template_addon` SET `SpecialFlags`=1, `PrevQuestID`=27390 WHERE `ID`=27558; -- Pamela's Doll
UPDATE `quest_template_addon` SET `SpecialFlags`=1, `PrevQuestID`=27449 WHERE `ID`=27559; -- Vex'tul's Armbands
UPDATE `quest_template_addon` SET `SpecialFlags`=1, `PrevQuestID`=27448 WHERE `ID`=27560; -- Argus' Journal
UPDATE `quest_template_addon` SET `SpecialFlags`=1, `PrevQuestID`=27457 WHERE `ID`=27561; -- Rimblat's Stone
UPDATE `quest_template_addon` SET `SpecialFlags`=1, `PrevQuestID`=0     WHERE `ID`=27562; -- Beezil's Cog (gate below)

-- Beezil's Cog once Beezil has joined.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry`=27562;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,27562,0,0,8,0,27563,0,0,0,0,'','Beezil''s Cog: only once Beezil has joined the caravan ([FLAG] Beezil''s Flag rewarded)');

-- Hidden Stash: for the looter who wears Fiona's Lucky Charm.
UPDATE `creature_loot_template` SET `QuestRequired`=0 WHERE `Item`=61387;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=1 AND `SourceEntry`=61387;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`)
SELECT 1, `Entry`, 61387, 0, 0, 1, 0, 85612, 0, 0, 0, 0, '', 'Hidden Stash: only with Fiona''s Lucky Charm'
FROM `creature_loot_template` WHERE `Item`=61387;
