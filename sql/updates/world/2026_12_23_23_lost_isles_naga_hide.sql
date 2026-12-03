-- The Lost Isles, 24859 Naga Hide: Intact Naga Hide drops three times in four.
-- Legion today: 50437 at 35.6 % (Vashj'elan Warrior 38359) and 27.7 % (Siren 38360), quest-only; Legion also drops the
-- grey Damaged Naga Hide 50438 (49.7 % / 39.3 %), which MoP lacks - kept.
-- Sourced: both TDBs (4.4.2, 12.1.0) 75 %; MoP 2026_12_12_36 (L3 F01). House rule (2026-11-26): quest drops raised to
-- MoP's where higher. NOTE: stage 4's quest_drop_rates.py makes the same change; land only one of them.
UPDATE `creature_loot_template` SET `Chance` = 75 WHERE `Entry` IN (38359, 38360) AND `Item` = 50437 AND `QuestRequired` = 1 AND `Chance` < 75;
