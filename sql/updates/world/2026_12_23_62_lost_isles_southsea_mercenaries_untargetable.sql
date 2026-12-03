-- The Lost Isles (Slave Pits): the Southsea Mercenaries (39449) are untargetable guards, as TDB 4.4.2 and 12.1 (MoP 91639375).
-- Sourced: TDB 4.4.2 creature_template 39449 unit_flags 0x2000300 and TDB 12.1 0x2000300 (IMMUNE_TO_PC | IMMUNE_TO_NPC |
-- NOT_SELECTABLE). Legion has 0x8000 only, so the 31 mercenaries (mask 32768, the 25213/25214/25251 state) are hostile
-- level 9-10 mobs players pull while freeing the cages and fetching the uniform. No quest kills them (25214's objective
-- is the Captured Goblin 39456); their loot is junk (52575 "Slave Pits Cage Key", "We don't need no stinkin' keys!").
-- No spawn row carries unit_flags (checked), so the template applies to all.
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 0x2000300 WHERE `entry` = 39449;
