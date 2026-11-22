-- Burning Steppes: John J. Keeshan / Ariok go with the player for Chiselgrip, the Heart of the Steppes 28184 / 28426; Keeshan and
-- Colonel Troteman / Ariok and Eitrigg for Morgan's Vigil 28310 / Flame Crest 28442; Keeshan / Ariok again for Blood Tour,
-- Draconic Vanguard, A Deal With a Dragon 28314-28316 / 28446-28448 and Glory Amidst Chaos 28321 / 28455, and the 03 copy takes
-- Blood Tour and Draconic Vanguard in the field. Nothing cast the eight Summon Personal Guardian spells (7.3.5 DB2: unchanged from
-- 5.4.8, SummonProperties 3007, AreaGroup 2830 = zone 46); spell_area now does, while a quest is in the log, complete or not;
-- zone_burning_steppes_followers.cpp drives them. Sourced: quest texts, wiki 28184/28426/28310/28442/28314/28446/28321, Wowhead
-- comments (MoP evidence files), the lines' broadcast ids (50371-50381, 50383, 50389-50397; texts as in the 5.4.8 broadcast_text,
-- localized by the client's BroadcastText: no creature_text_locale needed). Legion's own 48246 rows (groups 1 and 4, five lines
-- with sniffed timers, "to Firegut Reaver") are kept and are the model for the others.
-- Ours: spell_area as the caster (no TDB has one). Player::SetQuestUpdate re-checks only the rows keyed on the quest that changed
-- (as start or end) and removes the aura when none of those fits, so with one row per quest the hand-in of one Blood Tour quest
-- would strip the follower (the only ender of Blood Tour / Draconic Vanguard) while a sibling is held. spell_area's primary key
-- (spell, area, quest_start, aura_spell, racemask, classmask, gender, active_event) allows one row per quest, so the three group
-- rows name the next quest of the group as quest_end in any status (0x6B): its hand-in re-checks that row, which still fits
-- while the quest before it is held. The orders this does not cover (two held, the one handed in is not after the other) are
-- covered by the script, which puts the aura back while any of his quests is held. Glory Amidst Chaos is never held with the
-- group (its chain starts after the group's Placing the Pawns): its own row. Ariok's lines all in group 4, the 02/03 Keeshans'
-- groups copied from 48246's. Spell_area auras are never saved in Legion (Aura::CanBeSaved): no DONT_SAVE.
-- Legion rows overwritten: creature_template.ScriptName of the eight entries ('' -> npc_burning_steppes_follower; AIName stays '').
-- Legion rows removed: the static Keeshan 03 at Morgan's Vigil (creature 388149) and Ariok 03 at Flame Crest (234655): both are
-- the follower spells' summons standing as statics (neither TDB spawns them; MoP had the same two statics from the same old
-- source); with the follower out a second Keeshan / Ariok stood at camp, and 234655 stood where the camp Ariok 48565 (the
-- staging commit's spawn 146969500) now stands. No addon, formation, pool, event, linked-respawn or SmartAI rows on either.

UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_burning_steppes_follower' WHERE `entry` IN (48246,48562,48345,48347,48566,48570,48346,48567);

DELETE FROM `spell_area` WHERE `spell` IN (89674,90481,89868,89871,90482,90485,89869,90483) AND `area` = 46;
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(89674, 46, 28184, 0, 0, 0, 0, 0, 2, 1, 10, 0),
(90481, 46, 28426, 0, 0, 0, 0, 0, 2, 1, 10, 0),
(89868, 46, 28310, 0, 0, 0, 0, 0, 2, 1, 10, 0),
(89871, 46, 28310, 0, 0, 0, 0, 0, 2, 1, 10, 0),
(90482, 46, 28442, 0, 0, 0, 0, 0, 2, 1, 10, 0),
(90485, 46, 28442, 0, 0, 0, 0, 0, 2, 1, 10, 0),
(89869, 46, 28314, 28315, 0, 0, 0, 0, 2, 1, 10, 107),
(89869, 46, 28315, 28316, 0, 0, 0, 0, 2, 1, 10, 107),
(89869, 46, 28316, 28314, 0, 0, 0, 0, 2, 1, 10, 107),
(89869, 46, 28321, 0, 0, 0, 0, 0, 2, 1, 10, 0),
(90483, 46, 28446, 28447, 0, 0, 0, 0, 2, 1, 10, 107),
(90483, 46, 28447, 28448, 0, 0, 0, 0, 2, 1, 10, 107),
(90483, 46, 28448, 28446, 0, 0, 0, 0, 2, 1, 10, 107),
(90483, 46, 28455, 0, 0, 0, 0, 0, 2, 1, 10, 0);

DELETE FROM `spell_script_names` WHERE `spell_id` IN (89674,90481,89868,89871,90482,90485,89869,90483) AND `ScriptName` IN ('spell_burning_steppes_follower_summon', 'spell_burning_steppes_follower_aura');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(89674, 'spell_burning_steppes_follower_summon'),
(89674, 'spell_burning_steppes_follower_aura'),
(90481, 'spell_burning_steppes_follower_summon'),
(90481, 'spell_burning_steppes_follower_aura'),
(89868, 'spell_burning_steppes_follower_summon'),
(89868, 'spell_burning_steppes_follower_aura'),
(89871, 'spell_burning_steppes_follower_summon'),
(89871, 'spell_burning_steppes_follower_aura'),
(90482, 'spell_burning_steppes_follower_summon'),
(90482, 'spell_burning_steppes_follower_aura'),
(90485, 'spell_burning_steppes_follower_summon'),
(90485, 'spell_burning_steppes_follower_aura'),
(89869, 'spell_burning_steppes_follower_summon'),
(89869, 'spell_burning_steppes_follower_aura'),
(90483, 'spell_burning_steppes_follower_summon'),
(90483, 'spell_burning_steppes_follower_aura');

-- Lines: group 4 in combat (engaging, watching), group 1 on a kill (48246's sniffed layout); said to the owner only (the script).
DELETE FROM `creature_text` WHERE `CreatureID` = 48246 AND `GroupID` = 4 AND `BroadcastTextID` IN (50371,50372,50373,50374,50375,50376);
DELETE FROM `creature_text` WHERE `CreatureID` IN (48345,48346) AND `GroupID` IN (1,4) AND `BroadcastTextID` IN (50371,50372,50373,50374,50375,50376,50377,50378,50379,50380,50381);
DELETE FROM `creature_text` WHERE `CreatureID` IN (48562,48566,48567) AND `GroupID` = 4 AND `BroadcastTextID` IN (50383,50389,50390,50391,50392,50393,50394,50395,50396,50397);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(48246, 4, 1, 'Stay out of Redridge!', 12, 0, 100, 0, 0, 0, 50371, 0, 0, 0, 'John J. Keeshan 01 - combat'),
(48246, 4, 2, 'AAAAHHHHH!', 12, 0, 100, 0, 0, 0, 50372, 0, 0, 0, 'John J. Keeshan 01 - combat'),
(48246, 4, 3, 'You want more? YOU WANT MORE?', 12, 0, 100, 0, 0, 0, 50373, 0, 0, 0, 'John J. Keeshan 01 - combat'),
(48246, 4, 4, 'Oh no... I''m not done with you.', 12, 0, 100, 0, 0, 0, 50374, 0, 0, 0, 'John J. Keeshan 01 - combat'),
(48246, 4, 5, 'AAAAAAAAHHHHHHHH!!!', 12, 0, 100, 0, 0, 0, 50375, 0, 0, 0, 'John J. Keeshan 01 - combat'),
(48246, 4, 6, 'There''s nowhere for you to run. The disease is inside you.', 12, 0, 100, 0, 0, 0, 50376, 0, 0, 0, 'John J. Keeshan 01 - combat'),
(48345, 1, 0, 'More blood! I want more blood!', 12, 0, 100, 0, 0, 0, 50381, 0, 0, 0, 'John J. Keeshan 02 - kill'),
(48345, 4, 0, 'Stay out of Redridge!', 12, 0, 100, 0, 0, 0, 50371, 0, 0, 0, 'John J. Keeshan 02 - combat'),
(48345, 4, 1, 'AAAAHHHHH!', 12, 0, 100, 0, 0, 0, 50372, 0, 0, 0, 'John J. Keeshan 02 - combat'),
(48345, 4, 2, 'You want more? YOU WANT MORE?', 12, 0, 100, 0, 0, 0, 50373, 0, 0, 0, 'John J. Keeshan 02 - combat'),
(48345, 4, 3, 'Oh no... I''m not done with you.', 12, 0, 100, 0, 0, 0, 50374, 0, 0, 0, 'John J. Keeshan 02 - combat'),
(48345, 4, 4, 'AAAAAAAAHHHHHHHH!!!', 12, 0, 100, 0, 0, 0, 50375, 0, 0, 0, 'John J. Keeshan 02 - combat'),
(48345, 4, 5, 'There''s nowhere for you to run. The disease is inside you.', 12, 0, 100, 0, 0, 0, 50376, 0, 0, 0, 'John J. Keeshan 02 - combat'),
(48345, 4, 6, 'Damn these orcs.', 12, 0, 100, 0, 0, 0, 50377, 0, 0, 0, 'John J. Keeshan 02 - combat'),
(48345, 4, 7, 'Killin''s as easy as breathin''.', 12, 0, 100, 0, 0, 0, 50378, 0, 0, 0, 'John J. Keeshan 02 - combat'),
(48345, 4, 8, 'See you in hell.', 12, 0, 100, 0, 0, 0, 50379, 0, 0, 0, 'John J. Keeshan 02 - combat'),
(48345, 4, 9, 'You maggots brought this on yourselves.', 12, 0, 100, 0, 0, 0, 50380, 0, 0, 0, 'John J. Keeshan 02 - combat'),
(48346, 1, 0, 'More blood! I want more blood!', 12, 0, 100, 0, 0, 0, 50381, 0, 0, 0, 'John J. Keeshan 03 - kill'),
(48346, 4, 0, 'Stay out of Redridge!', 12, 0, 100, 0, 0, 0, 50371, 0, 0, 0, 'John J. Keeshan 03 - combat'),
(48346, 4, 1, 'AAAAHHHHH!', 12, 0, 100, 0, 0, 0, 50372, 0, 0, 0, 'John J. Keeshan 03 - combat'),
(48346, 4, 2, 'You want more? YOU WANT MORE?', 12, 0, 100, 0, 0, 0, 50373, 0, 0, 0, 'John J. Keeshan 03 - combat'),
(48346, 4, 3, 'Oh no... I''m not done with you.', 12, 0, 100, 0, 0, 0, 50374, 0, 0, 0, 'John J. Keeshan 03 - combat'),
(48346, 4, 4, 'AAAAAAAAHHHHHHHH!!!', 12, 0, 100, 0, 0, 0, 50375, 0, 0, 0, 'John J. Keeshan 03 - combat'),
(48346, 4, 5, 'There''s nowhere for you to run. The disease is inside you.', 12, 0, 100, 0, 0, 0, 50376, 0, 0, 0, 'John J. Keeshan 03 - combat'),
(48346, 4, 6, 'Damn these orcs.', 12, 0, 100, 0, 0, 0, 50377, 0, 0, 0, 'John J. Keeshan 03 - combat'),
(48346, 4, 7, 'Killin''s as easy as breathin''.', 12, 0, 100, 0, 0, 0, 50378, 0, 0, 0, 'John J. Keeshan 03 - combat'),
(48346, 4, 8, 'See you in hell.', 12, 0, 100, 0, 0, 0, 50379, 0, 0, 0, 'John J. Keeshan 03 - combat'),
(48346, 4, 9, 'You maggots brought this on yourselves.', 12, 0, 100, 0, 0, 0, 50380, 0, 0, 0, 'John J. Keeshan 03 - combat'),
(48562, 4, 0, 'You fight without HONOR!', 12, 0, 100, 0, 0, 0, 50383, 0, 0, 0, 'Ariok 01 - combat'),
(48562, 4, 1, 'Lok''tar ogar!', 12, 0, 100, 0, 0, 0, 50389, 0, 0, 0, 'Ariok 01 - combat'),
(48562, 4, 2, 'Your blood... my axe.', 12, 0, 100, 0, 0, 0, 50390, 0, 0, 0, 'Ariok 01 - combat'),
(48562, 4, 3, 'You have many lessons to learn.', 12, 0, 100, 0, 0, 0, 50391, 0, 0, 0, 'Ariok 01 - combat'),
(48562, 4, 4, 'You fought without honor.', 12, 0, 100, 0, 0, 0, 50392, 0, 0, 0, 'Ariok 01 - combat'),
(48562, 4, 5, 'Ha! I expected a challenge!', 12, 0, 100, 0, 0, 0, 50393, 0, 0, 0, 'Ariok 01 - combat'),
(48562, 4, 6, 'There''s more where that came from. I am a well of rage.', 12, 0, 100, 0, 0, 0, 50394, 0, 0, 0, 'Ariok 01 - combat'),
(48562, 4, 7, 'Feel my rage!', 12, 0, 100, 0, 0, 0, 50395, 0, 0, 0, 'Ariok 01 - combat'),
(48562, 4, 8, 'And stay down!', 12, 0, 100, 0, 0, 0, 50396, 0, 0, 0, 'Ariok 01 - combat'),
(48562, 4, 9, 'This is too easy.', 12, 0, 100, 0, 0, 0, 50397, 0, 0, 0, 'Ariok 01 - combat'),
(48566, 4, 0, 'You fight without HONOR!', 12, 0, 100, 0, 0, 0, 50383, 0, 0, 0, 'Ariok 02 - combat'),
(48566, 4, 1, 'Lok''tar ogar!', 12, 0, 100, 0, 0, 0, 50389, 0, 0, 0, 'Ariok 02 - combat'),
(48566, 4, 2, 'Your blood... my axe.', 12, 0, 100, 0, 0, 0, 50390, 0, 0, 0, 'Ariok 02 - combat'),
(48566, 4, 3, 'You have many lessons to learn.', 12, 0, 100, 0, 0, 0, 50391, 0, 0, 0, 'Ariok 02 - combat'),
(48566, 4, 4, 'You fought without honor.', 12, 0, 100, 0, 0, 0, 50392, 0, 0, 0, 'Ariok 02 - combat'),
(48566, 4, 5, 'Ha! I expected a challenge!', 12, 0, 100, 0, 0, 0, 50393, 0, 0, 0, 'Ariok 02 - combat'),
(48566, 4, 6, 'There''s more where that came from. I am a well of rage.', 12, 0, 100, 0, 0, 0, 50394, 0, 0, 0, 'Ariok 02 - combat'),
(48566, 4, 7, 'Feel my rage!', 12, 0, 100, 0, 0, 0, 50395, 0, 0, 0, 'Ariok 02 - combat'),
(48566, 4, 8, 'And stay down!', 12, 0, 100, 0, 0, 0, 50396, 0, 0, 0, 'Ariok 02 - combat'),
(48566, 4, 9, 'This is too easy.', 12, 0, 100, 0, 0, 0, 50397, 0, 0, 0, 'Ariok 02 - combat'),
(48567, 4, 0, 'You fight without HONOR!', 12, 0, 100, 0, 0, 0, 50383, 0, 0, 0, 'Ariok 03 - combat'),
(48567, 4, 1, 'Lok''tar ogar!', 12, 0, 100, 0, 0, 0, 50389, 0, 0, 0, 'Ariok 03 - combat'),
(48567, 4, 2, 'Your blood... my axe.', 12, 0, 100, 0, 0, 0, 50390, 0, 0, 0, 'Ariok 03 - combat'),
(48567, 4, 3, 'You have many lessons to learn.', 12, 0, 100, 0, 0, 0, 50391, 0, 0, 0, 'Ariok 03 - combat'),
(48567, 4, 4, 'You fought without honor.', 12, 0, 100, 0, 0, 0, 50392, 0, 0, 0, 'Ariok 03 - combat'),
(48567, 4, 5, 'Ha! I expected a challenge!', 12, 0, 100, 0, 0, 0, 50393, 0, 0, 0, 'Ariok 03 - combat'),
(48567, 4, 6, 'There''s more where that came from. I am a well of rage.', 12, 0, 100, 0, 0, 0, 50394, 0, 0, 0, 'Ariok 03 - combat'),
(48567, 4, 7, 'Feel my rage!', 12, 0, 100, 0, 0, 0, 50395, 0, 0, 0, 'Ariok 03 - combat'),
(48567, 4, 8, 'And stay down!', 12, 0, 100, 0, 0, 0, 50396, 0, 0, 0, 'Ariok 03 - combat'),
(48567, 4, 9, 'This is too easy.', 12, 0, 100, 0, 0, 0, 50397, 0, 0, 0, 'Ariok 03 - combat');

DELETE FROM `creature` WHERE `guid` = 388149 AND `id` = 48346; -- static Keeshan 03, Morgan's Vigil (-8395.9, -2792.0)
DELETE FROM `creature` WHERE `guid` = 234655 AND `id` = 48567; -- static Ariok 03, Flame Crest (-7503.4, -2191.2)
