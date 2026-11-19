-- Western Plaguelands: Nathaniel Dumah, Kelly Dumah and Thurman Grant are flagged for PvP like the zone's other faction quest NPCs.
-- Sourced: TDB 4.4.2 and 12.1.0 creature_template_addon PvPFlags 1 for 11616, 44472 and 45165; Legion had the flag (bytes2 byte 1,
-- read by Creature::ApplyAddonPvPFlag since 8c60eb40) on 13 of the 17 such NPCs of the zone but not on these three. Only the PvP byte
-- changes (sheath byte 1 kept); no spawn of theirs has its own creature_addon row.
UPDATE `creature_template_addon` SET `bytes2`=257 WHERE `entry` IN (11616,44472,45165) AND `bytes2`=1;
