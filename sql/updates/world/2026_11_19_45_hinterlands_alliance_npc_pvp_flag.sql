-- The Hinterlands, Alliance: Gilda Cloudcaller (Quel'Danil Lodge) and the Wildhammer Lookout (Shadra'Alor) are PvP-flagged like the
-- other Wildhammer quest givers of the zone: their target frames show the PvP icon, a Horde player who attacks them is flagged, and
-- Alliance players can heal or buff them (Unit::_IsValidAssistTarget allows only PvP-flagged creatures).
-- Legion before: creature_template_addon bytes2 1 (sheathed, no PvP bit) on 43200 and 43298, while Talonaxe, Kerr, Dron, Fraggar,
-- Doran, Traska and Yoro already carry 257 (applied since core 8c60eb40, Creature::ApplyAddonPvPFlag in UpdateEntry/LoadCreaturesAddon).
-- Neither entry has a spawn creature_addon row that would replace the template's.
-- Sourced: TDB 4.4.2 and 12.1 creature_template_addon PvPFlags 1 on both (MoP c23d7f88). Bit-only and idempotent.
-- Overwrites bytes2 1 -> 257 on creature_template_addon 43200 and 43298.
UPDATE `creature_template_addon` SET `bytes2` = `bytes2` | 0x100 WHERE `entry` IN (43200,43298);
