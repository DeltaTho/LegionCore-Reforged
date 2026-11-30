-- Hillsbrad Foothills, Tarren Mill: after Heroes of the Horde! (28400) the perched Kasha 48576 (guid 146950203, on the roof above
-- High Warlord Cromush, seen through Apply Quest Invis Zone 5 90119 / Detect 90116) holds Kingslayer Orkus' body 48575 in her
-- claws. The sniff (LoA's mop_world: 48576 guid 375402 with VehicleId 1337 flying down onto this perch with Orkus 48575 guid 375404
-- in its seat) shows her as a vehicle carrying him; MoP dropped those two rows as a vehicle and passenger caught in the air, and
-- Legion's 48576 has VehicleId 0 and no 48575 at all. The scene's Kasha 48504 now carries the body up to this spot after Cromush has
-- lifted it (npc_hillsbrad_kasha_heroes), and the perched Kasha takes over with it.
-- Vehicle 1337 (7.3.5 DB2): one seat, 9123, on attachment 21 (the claws, as Kasha's carry seats 9114/9115). The body boards as an
-- accessory through spellclick 46598 (Vehicle::InstallAccessory -> HandleSpellClick), which only Orkus' body may use, with no
-- click cursor for players (add_npc_flag 0). He lies dead in her claws as Twinkles hangs from his mount: Permanent Feign Death
-- 29266, unit_flags 0x8300, and the perched Kasha's own invisibility 90119, so only those who see her see him.
UPDATE `creature_template` SET `VehicleId` = 1337 WHERE `entry` = 48576;
UPDATE `creature_template` SET `unit_flags` = 33536 WHERE `entry` = 48575;

DELETE FROM `vehicle_template_accessory` WHERE `EntryOrAura` = 48576;
INSERT INTO `vehicle_template_accessory` (`EntryOrAura`, `accessory_entry`, `seat_id`, `offsetX`, `offsetY`, `offsetZ`, `offsetO`, `minion`, `description`, `summontype`, `summontimer`) VALUES
(48576, 48575, 0, 0, 0, 0, 0, 0, 'Kasha (Tarren Mill perch) - Kingslayer Orkus'' body', 8, 0);

DELETE FROM `npc_spellclick_spells` WHERE `npc_entry` = 48576;
INSERT INTO `npc_spellclick_spells` (`npc_entry`, `spell_id`, `cast_flags`, `user_type`, `add_npc_flag`) VALUES
(48576, 46598, 1, 0, 0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 18 AND `SourceGroup` = 48576 AND `SourceEntry` = 46598;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(18, 48576, 46598, 0, 0, 31, 0, 3, 48575, 0, 0, 0, '', 'Kasha (Tarren Mill perch): only Orkus'' body rides her');

DELETE FROM `creature_template_addon` WHERE `entry` = 48575;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(48575, 0, 0, 0, 1, 0, '29266 90119');
