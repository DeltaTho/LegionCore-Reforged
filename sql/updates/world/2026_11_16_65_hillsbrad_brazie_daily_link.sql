-- Hillsbrad Foothills, Brazie's Farmstead: Brazie's daily Tending the Garden 28751 is offered only after Lawn of the Dead 28748.
-- Ported from MoP 986_68 (b179e298). Sourced: warcraft.wiki.gg "You must complete the Plants vs. Ghouls quest chain first".
-- Legion's row exists (PrevQuestID 0; SpecialFlags 1 kept). Lands with the Plants vs Ghouls script and data (2026_11_16_66), which
-- make the chain completable.
UPDATE `quest_template_addon` SET `PrevQuestID`=28748 WHERE `ID`=28751;
