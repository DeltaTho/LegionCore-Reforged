-- Deathknell: Darnell at the Rotbrain Encampment is there only between No Better Than the Zombies and its follow-up
-- Both TDBs: Darnell (49425, ender of No Better Than the Zombies 24970, starter of Assault on the Rotbrain Encampment 24971)
-- carries Generic Quest Invisibility 2 (49415, invisibility type 8), and spell_area gives Undead players Generic Quest
-- Invisibility Detection 2 (49417, type 8) in Deathknell while 24970 is complete or rewarded (quest_start_status
-- (1<<1)|(1<<6) = 66) and 24971 is not rewarded (quest_end_status (1<<0)|(1<<1)|(1<<3) = 11). Legion had neither: Darnell stood
-- there for everyone from the start, and after Assault on the Rotbrain Encampment its reward Summon Darnell (92229 -> 49426,
-- who talks and walks off) put a second Darnell beside him.
-- Checked: Legion's invisibility test (WorldObject::CanDetectInvisibilityOf) hides only when detection < invisibility: 100 vs 100
-- is seen. SpellArea::IsFitToRequirements and Player::SetQuestUpdate match the row's area against the player's zone or area id.
-- Ours: racemask 0 instead of TDB's 16 (Undead): No Better Than the Zombies and Assault on the Rotbrain Encampment are open to every
-- Horde race in Legion (AllowableRaces 234881970), and Darnell ends the first and starts the second: another race could not see
-- (and so not finish with) him. Ours: zone 6454 instead of TDB's area 154. Legion's SpellArea::IsFitToRequirements matches the zone or area id exactly (no
-- parent areas), and the Rotbrain Encampment is its own area (4915) inside Deathknell: an area-154 row would hide Darnell
-- whenever the player stands in the encampment. Status bits as TDB (allowed statuses, the core's rule since e0e296e0).
-- Darnell had no creature_template_addon row (and his spawn no creature_addon row): inserted, nothing replaced.
DELETE FROM `creature_template_addon` WHERE `entry` = 49425;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(49425, 0, 0, 0, 1, 0, '49415');
DELETE FROM `spell_area` WHERE `spell` = 49417 AND `area` = 6454 AND `quest_start` = 24970;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(49417, 6454, 24970, 24971, 0, 0, 0, 0, 2, 1, 66, 11);
