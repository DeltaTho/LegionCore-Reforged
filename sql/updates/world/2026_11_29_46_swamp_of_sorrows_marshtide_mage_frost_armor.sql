-- Swamp of Sorrows, the Bloodmire stage II: the Marshtide Mages wear Frost Armor.
--
-- What was wrong in Legion: the Marshtide Mage 46775 never has Frost Armor 79865 (its creature_template_spell list holds only
-- Frostbolt, Blizzard and the portal); MoP's ledger had it as an unused ability.
-- Sourced: Frost Armor is the Marshtide Mage's (Wowhead abilities tab, its Chilled proc 6136; MoP ae96e5d1, ledger
-- ABILITY-UNUSED). 7.3.5 = 5.4.8 (aura 22 + proc trigger 6136, self).
-- Ours: as a template addon aura (MoP cast it out of combat from SmartAI every 30 min). The mage keeps Legion's generic AI and
-- its spell list (SmartAI would silence the list); creature addon auras are applied at spawn and re-applied on every evade
-- (LoadCreaturesAddon). No creature_addon row by guid exists for 46775 (checked), so the template aura reaches every mage.
-- Overwrites creature_template_addon 46775 auras '87114' -> '87114 79865' (Ritual of Summoning kept).

UPDATE `creature_template_addon` SET `auras`='87114 79865' WHERE `entry`=46775;
