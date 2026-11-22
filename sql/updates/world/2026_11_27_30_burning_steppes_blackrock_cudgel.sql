-- Burning Steppes: the Blackrock Cudgel of Discipline 89562 (item 63390; I Am the Law 28278 / I Am the Lash 28439, Abuse of Power
-- 28279 / 28440). Every hit on a Fields of Honor troop (Blackrock Soldier 7025, Smolderthorn Assassin 48119, Firegut Flamespeaker
-- 48121, Blackrock Sergeant 48201) counts for "Blackrock minions cudgeled", the same troop again and again, and takes a whole quarter
-- of the health the player sees (four hits kill it at every level 40-60); the troop says "Ouch! What did I do?" and the like, and now and then notices the mask
-- ("Hey, wait a minute...") and channels Unmask on the player. A sergeant notices on the first hit and says one of his four lines.
--
-- Ported from MoP 5.4.8 1c534a9a + 4f5b17c0 (final state), adapted:
-- * The credit, the quarter and the target list are the C++ SpellScript spell_burning_steppes_blackrock_cudgel
--   (zone_burning_steppes_hovel.cpp, event brief C-E1): Legion has no spell_custom_attribute table, applies the damage variance and the
--   troop's armor to spell damage, and its SmartAI CALL_KILLEDMONSTER credits the troop's loot recipient instead of the hitter.
--   The script also stops the DBC credit path (89562 eff1 triggers 89568 KILL_CREDIT once per troop per 30 s, on any unit).
-- * Text groups 10 (hit lines 48428-48431) and 11 (notice lines 48424-48427; sergeant lines 48434-48437) are new: Legion's sniffed
--   one-line groups (7025 0-5/7, 48119 0/1/3/4, 48201 0/1/2/4/10) are kept untouched.
-- * Row ids leave room for section G's abilities (MoP ids: 7025 0-2, 48119 3-4, 48121 3-6, 48201 3-4); 48201 row 0 is Legion's own
--   death credit (Sergeant Cudgel Credit 48210 to the loot recipient and his group) and stays.
-- * 48121 had no AIName (generic AI casting its creature_template_spell list): it gets SmartAI here, so its abilities depend on G's rows.
-- Unmask 89596 is scripted by spell_burning_steppes_unmask (2026_11_27_22).
-- Nothing of Legion's is removed or overwritten except 48121's empty AIName.
-- SOURCED: per-hit credit and four hits (wiki 28278 "a quarter of the target's health", comments 2010-11-24 [+15], 2010-12-23 [+7],
-- 2010-12-29 [+6], 28279 2011-02-06 [+7]); the lines (broadcast texts, wiki); "occasionally notice the mask" (wiki, 2010-12-03 [+5]);
-- sergeants unmask on the first hit (wiki 28279). OURS: 90 % hit line, 10 % notice once per troop life, rounding up.

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 48121 AND `ScriptName` = '';

DELETE FROM `spell_script_names` WHERE `spell_id` = 89562 AND `ScriptName` = 'spell_burning_steppes_blackrock_cudgel';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(89562, 'spell_burning_steppes_blackrock_cudgel');

DELETE FROM `creature_text` WHERE `CreatureID` IN (7025, 48119, 48121) AND `GroupID` IN (10, 11);
DELETE FROM `creature_text` WHERE `CreatureID` = 48201 AND `GroupID` = 11;
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(7025, 10, 0, 'Ouch!  What did I do?', 12, 0, 100, 0, 0, 0, 48428, 0, 0, 0, 'Blackrock Soldier - cudgeled'),
(7025, 10, 1, 'Hey!  Who gave you the cudgel?', 12, 0, 100, 0, 0, 0, 48429, 0, 0, 0, 'Blackrock Soldier - cudgeled'),
(7025, 10, 2, 'It wasn''t me, I swear!  You can''t prove anything!', 12, 0, 100, 0, 0, 0, 48430, 0, 0, 0, 'Blackrock Soldier - cudgeled'),
(7025, 10, 3, 'Sorry!  Won''t happen again, sir!', 12, 0, 100, 0, 0, 0, 48431, 0, 0, 0, 'Blackrock Soldier - cudgeled'),
(7025, 11, 0, 'Hey, wait a minute...', 12, 0, 100, 0, 0, 0, 48424, 0, 0, 0, 'Blackrock Soldier - notices the disguise'),
(7025, 11, 1, 'I don''t recognize you...', 12, 0, 100, 0, 0, 0, 48425, 0, 0, 0, 'Blackrock Soldier - notices the disguise'),
(7025, 11, 2, 'Hmm... are you new around here...?', 12, 0, 100, 0, 0, 0, 48426, 0, 0, 0, 'Blackrock Soldier - notices the disguise'),
(7025, 11, 3, 'You''re not one of us, are you...?', 12, 0, 100, 0, 0, 0, 48427, 0, 0, 0, 'Blackrock Soldier - notices the disguise'),
(48119, 10, 0, 'Ouch!  What did I do?', 12, 0, 100, 0, 0, 0, 48428, 0, 0, 0, 'Smolderthorn Assassin - cudgeled'),
(48119, 10, 1, 'Hey!  Who gave you the cudgel?', 12, 0, 100, 0, 0, 0, 48429, 0, 0, 0, 'Smolderthorn Assassin - cudgeled'),
(48119, 10, 2, 'It wasn''t me, I swear!  You can''t prove anything!', 12, 0, 100, 0, 0, 0, 48430, 0, 0, 0, 'Smolderthorn Assassin - cudgeled'),
(48119, 10, 3, 'Sorry!  Won''t happen again, sir!', 12, 0, 100, 0, 0, 0, 48431, 0, 0, 0, 'Smolderthorn Assassin - cudgeled'),
(48119, 11, 0, 'Hey, wait a minute...', 12, 0, 100, 0, 0, 0, 48424, 0, 0, 0, 'Smolderthorn Assassin - notices the disguise'),
(48119, 11, 1, 'I don''t recognize you...', 12, 0, 100, 0, 0, 0, 48425, 0, 0, 0, 'Smolderthorn Assassin - notices the disguise'),
(48119, 11, 2, 'Hmm... are you new around here...?', 12, 0, 100, 0, 0, 0, 48426, 0, 0, 0, 'Smolderthorn Assassin - notices the disguise'),
(48119, 11, 3, 'You''re not one of us, are you...?', 12, 0, 100, 0, 0, 0, 48427, 0, 0, 0, 'Smolderthorn Assassin - notices the disguise'),
(48121, 10, 0, 'Ouch!  What did I do?', 12, 0, 100, 0, 0, 0, 48428, 0, 0, 0, 'Firegut Flamespeaker - cudgeled'),
(48121, 10, 1, 'Hey!  Who gave you the cudgel?', 12, 0, 100, 0, 0, 0, 48429, 0, 0, 0, 'Firegut Flamespeaker - cudgeled'),
(48121, 10, 2, 'It wasn''t me, I swear!  You can''t prove anything!', 12, 0, 100, 0, 0, 0, 48430, 0, 0, 0, 'Firegut Flamespeaker - cudgeled'),
(48121, 10, 3, 'Sorry!  Won''t happen again, sir!', 12, 0, 100, 0, 0, 0, 48431, 0, 0, 0, 'Firegut Flamespeaker - cudgeled'),
(48121, 11, 0, 'Hey, wait a minute...', 12, 0, 100, 0, 0, 0, 48424, 0, 0, 0, 'Firegut Flamespeaker - notices the disguise'),
(48121, 11, 1, 'I don''t recognize you...', 12, 0, 100, 0, 0, 0, 48425, 0, 0, 0, 'Firegut Flamespeaker - notices the disguise'),
(48121, 11, 2, 'Hmm... are you new around here...?', 12, 0, 100, 0, 0, 0, 48426, 0, 0, 0, 'Firegut Flamespeaker - notices the disguise'),
(48121, 11, 3, 'You''re not one of us, are you...?', 12, 0, 100, 0, 0, 0, 48427, 0, 0, 0, 'Firegut Flamespeaker - notices the disguise'),
(48201, 11, 0, 'What do you think you''re doing, soldier!?', 12, 0, 100, 0, 0, 0, 48434, 0, 0, 0, 'Blackrock Sergeant - cudgeled, notices the disguise'),
(48201, 11, 1, 'I''ll slice you in two!  Wait a minute... who are you?', 12, 0, 100, 0, 0, 0, 48435, 0, 0, 0, 'Blackrock Sergeant - cudgeled, notices the disguise'),
(48201, 11, 2, 'Stop that, I''m no soldier!  Hmm... are you?', 12, 0, 100, 0, 0, 0, 48436, 0, 0, 0, 'Blackrock Sergeant - cudgeled, notices the disguise'),
(48201, 11, 3, 'Is that a mask you''re wearing, soldier?', 12, 0, 100, 0, 0, 0, 48437, 0, 0, 0, 'Blackrock Sergeant - cudgeled, notices the disguise');

-- SpellHit runs after the damage (Spell.cpp ~3048): the hit-line and notice rows are gated on the troop being alive after the hit (condition 22 =
-- row id + 1, ConditionTarget 1 = the troop). A failed chance roll does not use up NOT_REPEATABLE (SmartScript.cpp ProcessAction).
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 7025 AND `id` IN (4, 5, 6))
  OR (`entryorguid` = 48119 AND `id` IN (1, 2, 5)) OR (`entryorguid` = 48121 AND `id` IN (1, 2, 7)) OR (`entryorguid` = 48201 AND `id` IN (1, 2)));
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(7025, 0, 4, 0, '', 8, 0, 90, 0, 89562, 0, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Blackrock Soldier - On Cudgel Hit (90%) - Say Hit Line'),
(7025, 0, 5, 6, '', 8, 0, 10, 1, 89562, 0, 0, 0, 0, 1, 11, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Blackrock Soldier - On Cudgel Hit (10%, once) - Say Notice Line'),
(7025, 0, 6, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 89596, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Blackrock Soldier - Linked - Cast Unmask on the cudgeler'),
(48119, 0, 1, 0, '', 8, 0, 90, 0, 89562, 0, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Smolderthorn Assassin - On Cudgel Hit (90%) - Say Hit Line'),
(48119, 0, 2, 5, '', 8, 0, 10, 1, 89562, 0, 0, 0, 0, 1, 11, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Smolderthorn Assassin - On Cudgel Hit (10%, once) - Say Notice Line'),
(48119, 0, 5, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 89596, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Smolderthorn Assassin - Linked - Cast Unmask on the cudgeler'),
(48121, 0, 1, 0, '', 8, 0, 90, 0, 89562, 0, 0, 0, 0, 1, 10, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Firegut Flamespeaker - On Cudgel Hit (90%) - Say Hit Line'),
(48121, 0, 2, 7, '', 8, 0, 10, 1, 89562, 0, 0, 0, 0, 1, 11, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Firegut Flamespeaker - On Cudgel Hit (10%, once) - Say Notice Line'),
(48121, 0, 7, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 11, 89596, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Firegut Flamespeaker - Linked - Cast Unmask on the cudgeler'),
(48201, 0, 1, 2, '', 8, 0, 100, 1, 89562, 0, 0, 0, 0, 11, 89596, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Blackrock Sergeant - On First Cudgel Hit - Cast Unmask on the cudgeler'),
(48201, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 1, 11, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Blackrock Sergeant - On First Cudgel Hit - Say Line');

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceId` = 0 AND ((`SourceGroup` IN (5, 6) AND `SourceEntry` = 7025)
  OR (`SourceGroup` IN (2, 3) AND `SourceEntry` IN (48119, 48121)));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(22, 5, 7025, 0, 0, 36, 1, 0, 0, 0, 0, 0, '', 'Blackrock Soldier - hit line only if the hit did not kill it'),
(22, 2, 48119, 0, 0, 36, 1, 0, 0, 0, 0, 0, '', 'Smolderthorn Assassin - hit line only if the hit did not kill it'),
(22, 2, 48121, 0, 0, 36, 1, 0, 0, 0, 0, 0, '', 'Firegut Flamespeaker - hit line only if the hit did not kill it'),
(22, 6, 7025, 0, 0, 36, 1, 0, 0, 0, 0, 0, '', 'Blackrock Soldier - notice the disguise only if the hit did not kill it'),
(22, 3, 48119, 0, 0, 36, 1, 0, 0, 0, 0, 0, '', 'Smolderthorn Assassin - notice the disguise only if the hit did not kill it'),
(22, 3, 48121, 0, 0, 36, 1, 0, 0, 0, 0, 0, '', 'Firegut Flamespeaker - notice the disguise only if the hit did not kill it');
