-- Silverpine Forest, Lordaeron (27098): accepting it from Lady Sylvanas Windrunner at Forsaken High Command summons a Sylvanas and a
-- Forsaken Warhorse for the player (Summon Sylvanas + Horse, 84128): the player rides beside her to the Sepulcher while she tells
-- the story of the Forsaken in her 22 voiced lines, and is credited on arrival (npc_silverpine_sylvanas_windrunner_lordaeron,
-- npc_silverpine_forsaken_warhorse_lordaeron, ported from MoP; nothing sniffed: route along TaxiPath 2436).
-- The start is Sylvanas 44365's C++ AI (npc_silverpine_sylvanas_windrunner_high_command, derived from SmartAI so that Legion's
-- own SmartAI rows for The Warchief Cometh keep running: the template keeps AIName SmartAI, which SmartScript::IsSmart checks, and
-- the ScriptName selects the AI). It also starts the ride again when the player talks to her while it is unfinished (MoP's
-- OnGossipHello), only at Forsaken High Command, and hosts the Sepulcher's "To Forward Command" option (menu 11823, option 1).
-- Legion had nothing of the ride: no scripts, no VehicleId on the warhorse (0 -> 1077), no destination for 84128.
UPDATE `creature_template` SET `ScriptName` = 'npc_silverpine_sylvanas_windrunner_high_command' WHERE `entry` = 44365 AND `AIName` = 'SmartAI';
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_sylvanas_windrunner_lordaeron' WHERE `entry` = 45051;
-- The warhorse is ridden (vehicle 1077, MoP's; Legion had none, TDB 0): seat 8455 has no CAN_CONTROL, so its AI is not replaced
UPDATE `creature_template` SET `AIName` = '', `VehicleId` = 1077, `ScriptName` = 'npc_silverpine_forsaken_warhorse_lordaeron' WHERE `entry` = 45057;

-- Sylvanas rides her own horse, as at Forsaken High Command (Legion's 44365 addon: mount 29257); ours, TDB has her on foot
DELETE FROM `creature_template_addon` WHERE `entry` = 45051;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(45051, 0, 29257, 0, 1, 0, '');

-- Where 84128 summons them (Legion had no row: both effects are TARGET_DEST_DB)
DELETE FROM `spell_target_position` WHERE `id` = 84128;
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(84128, 0, 1381.35, 1040.73, 54.4004, 0);

DELETE FROM `creature_text` WHERE `CreatureID` = 45051;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(45051, 0, 0, 'I have not always been the Banshee Queen, $n.', 12, 0, 100, 0, 0, 20470, 45201, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 1, 0, 'And my people have not always been the Forsaken.', 12, 0, 100, 0, 0, 20471, 45202, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 2, 0, 'Long ago this land comprised the northern kingdoms of Lordaeron, ruled by King Terenas Menethil.', 12, 0, 100, 0, 0, 20472, 45203, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 3, 0, 'Terenas had a son named Arthas.', 12, 0, 100, 0, 0, 20473, 45204, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 4, 0, 'Arthas... even saying his name makes my body quiver in rage.', 12, 0, 100, 0, 0, 20474, 45205, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 5, 0, 'This man-child, Arthas, took for himself a cursed blade known as Frostmourne.', 12, 0, 100, 0, 0, 20475, 45206, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 6, 0, 'Through Frostmourne, Arthas killed his own father and razed this land along with every living creature in it!', 12, 0, 100, 0, 0, 20476, 45207, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 7, 0, 'My own death came at the hands of Arthas when he and his armies sacked my homeland, Quel''Thalas, and murdered my people.', 12, 0, 100, 0, 0, 20477, 45208, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 8, 0, 'In his vast cruelty, Arthas severed my spirit from my body and raised me as a banshee to serve in his Scourge army.', 12, 0, 100, 0, 0, 20478, 45209, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 9, 0, 'A similar fate befell all that would die to the Scourge war machine.', 12, 0, 100, 0, 0, 20479, 45210, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 10, 0, 'In death, they were reborn as mindless undead.', 12, 0, 100, 0, 0, 20480, 45217, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 11, 0, 'But Arthas was not invincible! With each passing day his power waned - his grip over the will of the damned loosening.', 12, 0, 100, 0, 0, 20481, 45218, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 12, 0, 'It was when Arthas was at his weakest that I struck!', 12, 0, 100, 0, 0, 20482, 45219, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 13, 0, 'And though the hour of his atonement had come, the worm managed to escape his fate, returning to the frozen wastes of Northrend.', 12, 0, 100, 0, 0, 20483, 45220, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 14, 0, 'With Arthas gone, so too was the control he held over the undead masses of Lordaeron. After recovering my body, I freed the remaining Scourge that were left behind.', 12, 0, 100, 0, 0, 20484, 45221, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 15, 0, 'From the cruelty and mercilessness of Arthas, the man who would be the Lich King, the Forsaken were born.', 12, 0, 100, 0, 0, 20485, 45222, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 16, 0, 'Our goal... Our sole purpose was to destroy the Lich King. We threw our lot in with the Horde and began our journey towards redemption.', 12, 0, 100, 0, 0, 20486, 45223, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 17, 0, 'Now the Lich King is dead and we have returned.', 12, 0, 100, 0, 0, 20487, 45224, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 18, 0, 'The people who called this land their home in life, do so in death as well.', 12, 0, 100, 0, 0, 20488, 45225, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 19, 0, 'But the Alliance does not recognize our rights. They claim this land is their own while attempting to invalidate the claims of the founders of this kingdom.', 12, 0, 100, 0, 0, 20489, 45226, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 20, 0, 'I will never allow it... Never!', 12, 0, 100, 0, 0, 20490, 45227, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron'),
(45051, 21, 0, 'Lordaeron belongs to the Forsaken - always and forever.', 12, 0, 100, 0, 0, 20491, 45228, 0, 0, 0, 'Lady Sylvanas Windrunner - Lordaeron');
