-- Azshara, Bilgewater Harbor: Grit of the Gob Squad carries his Oil Canister. MoP ledger 192.
--
-- What the player sees: Grit 36972 (one spawn, 101098) has an Oil Canister (Small) 36787 on his back. Before, the
-- canister was a separate spawn (101097) on exactly his spot (the sniffed passenger stored as a spawn) and Grit was
-- no vehicle (VehicleId 0), so the canister stood inside him.
-- Sourced: TDB 12.1 and 4.4.2 creature_template 36972 VehicleId 547 (one seat, 6426), vehicle_template_accessory
-- (36972, 36787, seat 0, minion 1, summon type 5), npc_spellclick_spells (36972, 46598).
-- Ours: cast_flags 1 on the spellclick row (an accessory boards through Unit::HandleSpellClick, Vehicle.cpp:459; with
-- the TDB's 0 Grit would cast the ride spell on himself), add_npc_flag 0 (no click cursor for players) and the
-- condition that only the canister may board. Not seen in game: how the canister sits on him.
UPDATE `creature_template` SET `VehicleId` = 547 WHERE `entry` = 36972 AND `VehicleId` = 0;

DELETE FROM `vehicle_template_accessory` WHERE `EntryOrAura` = 36972 AND `seat_id` = 0;
INSERT INTO `vehicle_template_accessory` (`EntryOrAura`,`accessory_entry`,`seat_id`,`offsetX`,`offsetY`,`offsetZ`,`offsetO`,`minion`,`description`,`summontype`,`summontimer`) VALUES
(36972, 36787, 0, 0, 0, 0, 0, 1, 'Grit - Oil Canister (Small)', 5, 0);

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 36972 AND `spell_id` = 46598;
INSERT INTO `npc_spellclick_spells` (`npc_entry`,`spell_id`,`cast_flags`,`user_type`,`add_npc_flag`) VALUES
(36972, 46598, 1, 0, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 36972 AND `SourceEntry` = 46598;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(18, 36972, 46598, 0, 0, 31, 0, 3, 36787, 0, 0, 0, '', 'Grit: only his Oil Canister may ride him');

-- The static canister on Grit's spot: the accessory replaces it (no addon, pool, formation, event or linked-respawn
-- row refers to it, checked 2026-12-08).
DELETE FROM `creature` WHERE `guid` = 101097 AND `id` = 36787;
