-- Lost Isles: the Oomlot Tribesman (38575) shows the gun-shot animation when it shoots (user report, 2026-12-06).
-- Wrong in Legion: its SmartAI row 0 casts Shoot 74613. In the 7.3.5 client data (SpellXSpellVisual) 74613 has no spell
-- visual at all, so there is no cast animation and no missile; Shoot 6660 has visual 10208 (events: kit 4289 on cast, kit 167
-- on launch). Both spells are the same hit (5-30 yd, 132+d29 physical, bow/gun/crossbow required); the tribesman already
-- carries the gun 61320 (ranged slot, same as TDB 12.1 creature_equip_template 38575/1).
-- Fix: row 0 casts 6660 like the 240 other Legion SmartAI shooters. Nothing else on the entry changes.
UPDATE `smart_scripts` SET `action_param1` = 6660 WHERE `entryorguid` = 38575 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 11 AND `action_param1` = 74613;
