-- Northern Barrens, A Growing Problem (13988): Tonga's eagle comes when the quest is accepted.
-- Sourced: quest text ("Here, $n, I will loan you my 'eyes.' My eagle companion here ... Please accompany him to Thunderhead
-- Summit"); Wowhead 13988 comments 2010-07-07 beta ("Once you have accepted this quest you will get an Eagle companion"),
-- 2011-01-14 [+20], 2011-09-13. QuestHandler.cpp casts SourceSpellID on the player at accept; 65751 is the totem's own spell
-- (Tonga's Totem 46782 still summons the eagle again for a player who lost it, 60 s item cooldown).
UPDATE `quest_template_addon` SET `SourceSpellID` = 65751 WHERE `ID` = 13988;
