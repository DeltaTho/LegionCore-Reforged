-- Hillsbrad Foothills, Ruins of Southshore: Stormpike Rendezvous 28348 plays in the Orkus Camera.
-- Legion before: 28348 has SpecialFlags 2 and nothing started or credited it (48218 had no SmartAI rows, nothing cast Summon
-- Orkus Camera 89971 or Cancel Cinematic 89987), and Kasha Will Fly Again 28354 needs it: the chain stopped here.
-- 7.3.5 DB2 (same as 5.4.8): 89971 Summon Orkus Camera (48395, SummonProperties 3038, DEST_DB, effect value = ride 89970), 89970
-- Orkus Camera (control vehicle, quest invisibility type 4 on the rider, phase 343 "Stormpike Rendezvous"), 89987 Cancel
-- Cinematic (effect 252 = Legion's EffectTeleportUnits to its DB spot, QUEST_COMPLETE 28348, trigger 89982 Despawn All
-- Summons); Vehicle 1325 (seat 9102). Lines broadcast_text 48624-48647 (hotfixes_legion, frFR too). The scene: C++
-- (zone_hillsbrad_purgation.cpp npc_hillsbrad_orkus_camera on the shared npc_hillsbrad_scene_camera base; Orkus' accept and
-- gossip replay in npc_hillsbrad_kingslayer_orkus_southshore, whose ScriptName 2026_11_16_25 sets). The ride aura 89970 is
-- already bound to spell_hillsbrad_scene_camera_ride (2026_11_16_95). Ported-From: 1380009d.
-- Legion keeps: the actors' factions and levels (48403/48407 faction 1216; they never fight here). None of the five templates
-- below has a spawn in Legion.

-- The camera needs its vehicle: Legion's template had VehicleId 0, and a vehicle summon without one seats nobody
UPDATE `creature_template` SET `VehicleId` = 1325, `AIName` = '', `ScriptName` = 'npc_hillsbrad_orkus_camera' WHERE `entry` = 48395;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_hillsbrad_scene_actor' WHERE `entry` IN (48396, 48397, 48403, 48407);

-- The camera 10 yd above the shore between Orkus and the docks, looking at the docks with Orkus and Kasha at its back;
-- Cancel Cinematic sets the player down in front of Legion's ashore Orkus (250828 at -930.0, -584.9). Ours.
DELETE FROM `spell_target_position` WHERE `id` IN (89971, 89987);
INSERT INTO `spell_target_position` (`id`, `target_map`, `target_position_x`, `target_position_y`, `target_position_z`, `target_orientation`) VALUES
(89971, 0, -920.0, -575.0, 10.0, 0.37),
(89987, 0, -927.2, -583.9, 1.9, 3.534);

-- The scene's lines. Legion's creature_text has no TextRange: the actors are the player's personal summons (only the player
-- sees them), but a say reaches every player in range sharing the phase; the C++ sends them to the scene's player only
-- (TalkToPlayer, zone_hillsbrad_scene.h). The narration comes from the camera as boss emotes.
DELETE FROM `creature_text` WHERE `CreatureID` IN (48395, 48397, 48403, 48407);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(48395, 0, 0, '|cFFFFFFFFI had just finished making use of the facilities on the docks when...|r', 41, 0, 100, 0, 0, 0, 48624, 0, 0, 0, 'Orkus Camera - Stormpike Rendezvous'),
(48395, 1, 0, '$B$B|cFFFFFFFFAs I emerged from the outhouse, I saw them! It should be noted that Orkus prefers silence when he is doing his duty.|r$B', 41, 0, 100, 0, 0, 0, 48626, 0, 0, 0, 'Orkus Camera - Stormpike Rendezvous'),
(48397, 0, 0, 'Ugh, the lok''tar must have been cooking up a turd - which would explain the smell.', 12, 0, 100, 0, 0, 0, 48625, 0, 0, 0, 'Kingslayer Orkus - Stormpike Rendezvous'),
(48397, 1, 0, 'By Hellscream''s axe!', 12, 0, 100, 5, 0, 0, 48627, 0, 0, 0, 'Kingslayer Orkus - Stormpike Rendezvous'),
(48397, 2, 0, 'You face Kingslayer Orkus now, dwarf!', 12, 0, 100, 5, 0, 0, 48643, 0, 0, 0, 'Kingslayer Orkus - Stormpike Rendezvous'),
(48397, 3, 0, 'KASHA! Your master needs you!', 14, 0, 100, 22, 0, 0, 48644, 0, 0, 0, 'Kingslayer Orkus - Stormpike Rendezvous'),
(48403, 0, 0, 'Oy, ''Linda, where are we meetin'' up with this Ivar Bloodfang fella? An'' what in Bronzebeard''s name is that terrible smell?', 12, 0, 100, 1, 0, 0, 48635, 0, 0, 0, 'Vanndar Stormpike - Stormpike Rendezvous'),
(48403, 1, 0, 'Look there, ''Linda! What in the...', 12, 0, 100, 0, 0, 0, 48641, 0, 0, 0, 'Vanndar Stormpike - Stormpike Rendezvous'),
(48403, 2, 0, 'ENOUGH TOYIN'' AROUND!!!', 14, 0, 100, 0, 0, 0, 48645, 0, 0, 0, 'Vanndar Stormpike - Stormpike Rendezvous'),
(48403, 3, 0, 'Let''s get outta here, ''Linda. We dun wanna draw any unwanted attention!', 12, 0, 100, 0, 0, 0, 48646, 0, 0, 0, 'Vanndar Stormpike - Stormpike Rendezvous'),
(48407, 0, 0, 'They are massing at Purgation Isle, just west of us here, off the coast. We are to meet them there, general.', 12, 0, 100, 1, 0, 0, 48639, 0, 0, 0, 'Captain Balinda Stonehearth - Stormpike Rendezvous'),
(48407, 1, 0, 'As for the smell... *Balinda sniffs at the air* I think it''s coming from over there...', 12, 0, 100, 1, 0, 0, 48640, 0, 0, 0, 'Captain Balinda Stonehearth - Stormpike Rendezvous'),
(48407, 2, 0, 'Aye, general!', 12, 0, 100, 0, 0, 0, 48647, 0, 0, 0, 'Captain Balinda Stonehearth - Stormpike Rendezvous');
