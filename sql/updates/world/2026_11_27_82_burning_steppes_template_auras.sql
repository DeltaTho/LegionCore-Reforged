-- Burning Steppes: Obsidian and Greater Obsidian Elementals reflect spells only once they are below 40 % (their SmartAI row in _76),
-- not from the pull.
-- Legion (creature_template_addon read 2026-11-20): 7031 Obsidian Elemental and 7032 Greater Obsidian Elemental (16 + 33 spawns) carry
-- aura 9941 Obsidian Reflection (aura 28, reflect spells, 20 %) permanently from spawn, and have no AI of their own (the generic AI
-- also re-casts 9941 from its list at full health; _76 gives them SmartAI).
-- Sourced: TDB 4.4.2 and TDB 12.1.0 creature_template_addon give 7031 / 7032 no aura; both TDBs cast 9941 at 40 % once (the row _76
-- adds); MoP removed the same addon aura (S5 dossier section 4). Scope A's H-2 handed this here.
-- Venomous Scorpid 9691's hunter-pet auras: scope A's draft 2026_11_27_07.
-- Legion rows overwritten: creature_template_addon 7031 / 7032 auras '9941' -> '' (their other fields stay).
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry` IN (7031,7032);
