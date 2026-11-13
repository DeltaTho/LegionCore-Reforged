-- Tirisfal Glades: Darnell comes with you for Beyond the Graves and Recruitment, comes back after a relog, and leaves when the quest is handed in
-- Summon Darnell (91938) had one spell_area row, (area 154, quest_start 26800 in complete/incomplete/rewarded, quest_end 26800 in
-- none/complete/rewarded), written for UWOW's old reading of quest_end_status (statuses that end the aura). The core reads it as the
-- statuses the end quest must be IN (SpellArea::IsFitToRequirements), so the row fit only once Recruitment was complete or rewarded, and
-- SpellInfo::CheckLocation fails every cast of a spell where no spell_area row fits (triggered casts too): the casts on accepting Beyond
-- the Graves (Caretaker Caice) and Recruitment (the quest's SourceSpellID) failed and no Darnell came, so no corpse could be credited.
-- Replaces that row. New rows (as MoP): while Beyond the Graves (25089) or Recruitment (26800) is in the log, incomplete or
-- complete (quest_start_status (1 << 3) | (1 << 1) = 10), no quest_end, not as a ghost (-8326), in Deathknell (zone 6454, where both
-- quests are) and in the rest of Tirisfal (85). A spell with spell_area rows is never saved (Aura::CanBeSaved): spell_area casts it
-- again on login, so Darnell comes back after a relog.
DELETE FROM `spell_area` WHERE `spell` = 91938 AND `area` = 154 AND `quest_start` = 26800 AND `quest_end` = 26800;
DELETE FROM `spell_area` WHERE `spell` = 91938 AND `area` IN (6454, 85) AND `quest_start` IN (25089, 26800);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(91938, 6454, 25089, 0, -8326, 0, 0, 0, 2, 1, 10, 0),
(91938, 6454, 26800, 0, -8326, 0, 0, 0, 2, 1, 10, 0),
(91938, 85, 25089, 0, -8326, 0, 0, 0, 2, 1, 10, 0),
(91938, 85, 26800, 0, -8326, 0, 0, 0, 2, 1, 10, 0);

-- The script that sends Darnell away when Summon Darnell goes (and now also keeps a second cast from making a second Darnell) was
-- bound to 49337, Darnell's creature entry, not to the spell. Replaces spell_script_names (49337, 'spell_summon_darnel_q26800').
DELETE FROM `spell_script_names` WHERE `spell_id` = 49337 AND `ScriptName` = 'spell_summon_darnel_q26800';
DELETE FROM `spell_script_names` WHERE `spell_id` = 91938 AND `ScriptName` = 'spell_summon_darnel_q26800';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(91938, 'spell_summon_darnel_q26800');
