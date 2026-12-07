-- The Lost Isles, Gallywix Labor Mine (25109 / 25110 / 25122 Morale Boost): the enslaved goblins swing picks.
-- The 23 Goblin Survivors (38409) and 28 Kezan Citizens (38745) of the mine (area 4924, mask 16384) stood idle with
-- 73617 Intimidated (a dummy aura without a visual).
-- OURS, from the user's retail memory (decision 2026-12-06): emote state 233 EMOTE_STATE_WORK_MINING on these 51 spawns
-- and a Mining Pick (1910, what the Citizens already hold) for the mine's Survivors. No data source shows it: TDB 12.1
-- and TDB 4.4.2 give these spawns only aura 73617 (no emote, no anim kit, no SmartAI); a sniff does not record emotes a
-- server script plays.
-- Only the mine's spawns, by guid (creature.id IN (38409,38745) AND areaId = 4924): the 77 spawns of both entries in the
-- other phases of the isle keep their addon and their look. bytes1 0 (standing), bytes2 1 and aura 73617 are kept.
-- Morale Boost: spell_cola_zero_one already clears UNIT_FIELD_EMOTE_STATE and 73617 on the freed goblin before it
-- follows the player and despawns; the respawn loads the addon again.
UPDATE `creature_addon` SET `emote` = 233 WHERE `guid` IN
(242560,242572,242579,242580,242584,242585,242586,242587,242589,242592,242593,242603,242620,242621,242632,242635,242653,242658,242660,242663,242670,242676,242678,
 242570,242575,242576,242582,242583,242596,242597,242600,242604,242605,242611,242612,242614,242619,242622,242624,242625,242634,242639,242640,242641,242643,242648,242649,242662,242667,242677,242679);

-- Picks for the mine's Survivors only: creature.equipment_id 0 loads creature_equip_template ID 1 (Creature::LoadEquipment
-- default, never a random id), which stays 50154 for every other Survivor; the 23 mine spawns point at a new ID 2.
DELETE FROM `creature_equip_template` WHERE `CreatureID` = 38409 AND `ID` = 2;
INSERT INTO `creature_equip_template` (`CreatureID`,`ID`,`ItemID1`,`ItemID2`,`ItemID3`,`ItemID4`,`ItemID5`,`ItemID6`) VALUES
(38409,2,1910,0,0,0,0,0);
UPDATE `creature` SET `equipment_id` = 2 WHERE `id` = 38409 AND `areaId` = 4924 AND `guid` IN
(242560,242572,242579,242580,242584,242585,242586,242587,242589,242592,242593,242603,242620,242621,242632,242635,242653,242658,242660,242663,242670,242676,242678);
