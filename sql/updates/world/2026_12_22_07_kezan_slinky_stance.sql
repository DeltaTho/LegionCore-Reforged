-- Kezan KTC HQ: Slinky Sharpshiv stands in her sneaking stance (KB2 H-5, owned by KA1).
--
-- Slinky Sharpshiv 34693: template aura 80264 (ANIM_REPLACEMENT_SET 61, a sneaking stance; client-side, the Legion handler
--    sends nothing - SpellAuraEffects.cpp HandleAnimReplacementSet) as in TDB 12.1 and MoP. Removed Legion rows: smart_scripts
--    34693 ids 0 and 4 (cast / remove 1784 Stealth every 500-510 s: the player spell, no effect on a creature in 7.3.5).
--    Her group 1 (garbled class-quest line, ids 5/6 on 14010) is left: 14010 is disabled (draft 01).
UPDATE `creature_template_addon` SET `auras` = '80264' WHERE `entry` = 34693;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 34693 AND `source_type` = 0 AND `id` IN (0, 4);
