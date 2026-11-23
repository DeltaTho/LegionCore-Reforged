-- Badlands, Tomb of the Watchers: The Warden's Game (27693 / 27885) and The Sentinel's Game (27709 / 27886) - the data of the
-- board scripts in zone_badlands_titans.cpp (go_badlands_titan_slab, npc_badlands_wardens_game_controller,
-- npc_badlands_sentinels_game_start_pawn, npc_badlands_titan_game_piece). SHIPS WITH THAT FILE.
--
-- Legion before: nothing laid out either board (no script, no SmartAI), nothing gave the credit 46339 / 46398, so the Games could
--   not be done and blocked Ancient Protectors, the Trove and Return to Blam for both factions.
-- Sourced: 86343 "Warden's Game: Summon Controller" / 86429 "Sentinel's Game: Summon Start Pawn" (the controller / red statue on
--   the slab, a 20-minute marker aura on the player) and their summon points (spell_target_position of both TDBs: x, y, z; the
--   orientations are MoP's, no source holds them), BroadcastText 47074 "Place the statue down on the slab." (a gossip text no
--   menu uses; frFR "Placer la statue sur la dalle." comes from the broadcast text), the slabs' menus 12172 / 12171.
-- Ours (as MoP 510ab47b / 06ee0341 / 1673486d): the slab starts the board on quest accept and offers the restart option while the
--   Game is in the log and the player has no marker (no board out: after a logout, the 20-minute expiry or leaving the tomb).
--   The marker aura is never saved in Legion (every spell with a SPELL_EFFECT_SUMMON effect gets SPELL_ATTR0_CU_CANT_BE_SAVED_IN_DB,
--   SpellMgr.cpp), so MoP's spell_custom_attribute rows are not needed (and the table does not exist here).
-- Legion-only fixes in this file:
-- * spell_target_position of 86343 / 86429: Legion had none, and a DEST_DB summon without one lands on the caster (the board
--   would have been laid out round the player). The other summon points (86430, 86431, 86546-86553) are not needed: the script
--   lays out the pieces itself (a summon spell cast by a personal creature would be seen by nobody in Legion).
-- * faction 35 on the game pieces 46339, 46344, 46395, 46397, 46398 (TDB 12.1.0 and MoP): UWOW has 2401, an Alliance player
--   faction (FactionTemplate 2401: friend group Alliance, enemy group Horde + monsters), most likely the summoner's faction in an
--   Alliance sniff. The pieces the script summons keep the template faction, so a Horde player's own board would have been
--   hostile to him. (The spell-summoned masters take the player's faction: SummonProperties 2841 is an ally summon.)
-- Legion rows overwritten: creature_template faction 2401 -> 35 and npcflag 3 -> 0 (46339 / 46398: no quest dialog on a game
--   piece; Legion has no queststarter rows for them) of the pieces, ScriptName '' -> the scripts; gameobject_template ScriptName ''
--   of 206335 / 206336. No Legion gossip_menu_option 12171 / 12172, conditions or spell_target_position rows exist for these ids
--   (checked 2026-11-22): the deletes only clear this file's own rows.

UPDATE `creature_template` SET `faction` = 35, `npcflag` = 0, `ScriptName` = 'npc_badlands_wardens_game_controller' WHERE `entry` = 46339;
UPDATE `creature_template` SET `faction` = 35, `npcflag` = 0, `ScriptName` = 'npc_badlands_titan_game_piece' WHERE `entry` IN (46344, 46395, 46398);
UPDATE `creature_template` SET `faction` = 35, `npcflag` = 0, `ScriptName` = 'npc_badlands_sentinels_game_start_pawn' WHERE `entry` = 46397;

UPDATE `gameobject_template` SET `ScriptName` = 'go_badlands_titan_slab' WHERE `entry` IN (206335, 206336);

DELETE FROM `spell_target_position` WHERE `id` IN (86343, 86429);
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(86343, 0, -6964.45, -3445.2, 201.065, 3.11646),
(86429, 0, -6895.69, -3375.16, 202.281, 4.71162);

DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (12171, 12172) AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(12172, 0, 0, 'Place the statue down on the slab.', 47074, 0, 0, 0, 0, '', 0, 0),
(12171, 0, 0, 'Place the statue down on the slab.', 47074, 0, 0, 0, 0, '', 0, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (12171, 12172) AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 12172, 0, 0, 0, 9, 0, 27693, 0, 0, 0, 0, '', 'Stone Slab restart - The Warden''s Game (Alliance) in progress'),
(15, 12172, 0, 0, 0, 1, 0, 86343, 1, 0, 1, 0, '', 'Stone Slab restart - and no board out (no marker aura)'),
(15, 12172, 0, 0, 1, 9, 0, 27885, 0, 0, 0, 0, '', 'Stone Slab restart - The Warden''s Game (Horde) in progress'),
(15, 12172, 0, 0, 1, 1, 0, 86343, 1, 0, 1, 0, '', 'Stone Slab restart - and no board out (no marker aura)'),
(15, 12171, 0, 0, 0, 9, 0, 27709, 0, 0, 0, 0, '', 'Marble Slab restart - The Sentinel''s Game (Alliance) in progress'),
(15, 12171, 0, 0, 0, 1, 0, 86429, 1, 0, 1, 0, '', 'Marble Slab restart - and no board out (no marker aura)'),
(15, 12171, 0, 0, 1, 9, 0, 27886, 0, 0, 0, 0, '', 'Marble Slab restart - The Sentinel''s Game (Horde) in progress'),
(15, 12171, 0, 0, 1, 1, 0, 86429, 1, 0, 1, 0, '', 'Marble Slab restart - and no board out (no marker aura)');
