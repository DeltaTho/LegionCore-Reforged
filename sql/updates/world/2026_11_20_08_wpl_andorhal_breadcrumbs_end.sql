-- Western Plaguelands: "The Battle for Andorhal" breadcrumbs are no longer offered once their ender has left Andorhal for good.
-- Alliance: Valorfist (27158), Talonaxe (28505), the Hero's Call boards (28576) and Erallier (28749) stop offering their breadcrumb
-- once Alas, Andorhal 27206 is rewarded; Horde: Derrington (26920), Darkcleric Marnal (28508), Arcanist Arman (28750) and 28575 (no starter in Legion) once The
-- Reckoning 27144 is complete or rewarded.
-- Legion before (with the Andorhal stage model, 2026_11_20_02 and scope B's 2026_11_20_28): the four Alliance breadcrumbs are ended
-- only by Thassarian 44453, who is in phase 172 (first-battle camp, off once a second-battle quest is taken) or 179 (second-battle
-- camp, off once 27206 is rewarded); the Horde ones only by Koltira 44452, in phase 171 (off once 27144 is complete or rewarded).
-- Neither breadcrumb is needed for the chain (27161 / 26922 have PrevQuestID 0), so a player who finished both battles without one
-- was still offered it and could only abandon it.
-- Sourced: Wowhead 27206 (2011-03-22) "Thassarian is gone, only the corpse(!) of his minion Lurid remains"; Koltira leaves with The
-- Reckoning (scope B's phase 171). Ours: the conditions (CONDITION_SOURCE_TYPE_QUEST_ACCEPT 19 gates CanTakeQuest and the "!" in
-- Legion's Player::SatisfyQuestConditions / GetQuestDialogStatus; source 20 is not used, it would also hide an ender's "?").
-- Keeps Legion's ExclusiveGroup 26920 / 27158 on the breadcrumbs (LT 5c50531e). Inserts conditions 19/0/<quest> (none existed).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 19 AND `SourceGroup` = 0 AND `SourceEntry` IN (27158,28505,28576,28749,26920,28508,28575,28750) AND `ConditionTypeOrReference` IN (8,28) AND `ConditionValue1` IN (27206,27144);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,27158,0,0,8,0,27206,0,0,1,0,'','The Battle for Andorhal (Valorfist) - not after Alas, Andorhal (Thassarian gone)'),
(19,0,28505,0,0,8,0,27206,0,0,1,0,'','The Battle for Andorhal (Talonaxe) - not after Alas, Andorhal (Thassarian gone)'),
(19,0,28576,0,0,8,0,27206,0,0,1,0,'','The Battle for Andorhal (Hero''s Call board) - not after Alas, Andorhal (Thassarian gone)'),
(19,0,28749,0,0,8,0,27206,0,0,1,0,'','The Battle for Andorhal (Erallier) - not after Alas, Andorhal (Thassarian gone)'),
(19,0,26920,0,0,8,0,27144,0,0,1,0,'','The Battle for Andorhal (Derrington) - not after The Reckoning (Koltira gone)'),
(19,0,26920,0,0,28,0,27144,0,0,1,0,'','The Battle for Andorhal (Derrington) - not with The Reckoning complete'),
(19,0,28508,0,0,8,0,27144,0,0,1,0,'','The Battle for Andorhal (Marnal) - not after The Reckoning (Koltira gone)'),
(19,0,28508,0,0,28,0,27144,0,0,1,0,'','The Battle for Andorhal (Marnal) - not with The Reckoning complete'),
(19,0,28575,0,0,8,0,27144,0,0,1,0,'','The Battle for Andorhal (28575) - not after The Reckoning (Koltira gone)'),
(19,0,28575,0,0,28,0,27144,0,0,1,0,'','The Battle for Andorhal (28575) - not with The Reckoning complete'),
(19,0,28750,0,0,8,0,27144,0,0,1,0,'','The Battle for Andorhal (Arman) - not after The Reckoning (Koltira gone)'),
(19,0,28750,0,0,28,0,27144,0,0,1,0,'','The Battle for Andorhal (Arman) - not with The Reckoning complete');
