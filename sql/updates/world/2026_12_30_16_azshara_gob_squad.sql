-- Azshara, the Gob Squad of the Ruins of Eldarath (Extermination 14480, Head of the Snake 14484, Ticker Required 14485,
-- Handling the Goods 14486, Still Beating Heart 14487): data for the squad script (event brief S1 / S2 of
-- internal notes C2-eldarath-and-gob-squad.md; MoP ledger 164 and 165).
-- Goes in together with the C++ (npc_azshara_gob_squad_member, spell_azshara_gob_squad_flare,
-- spell_azshara_gob_squad_heartbeat) and with hotfixes\2026_12_30_16_azshara_gob_squad_flare_effects.sql, which
-- gives the flare 69310 its own effects back. Applied alone it leaves the flare doing nothing.

-- 1. The stand-in this replaces. The flare was overridden in hotfixes_legion to summon "VO Bunny" 734361, whose
--    SmartAI had the player cast five made-up spells 436972-436976 that summon the Bilgewater Harbor squad
--    36972-36976 (the five who stand in town); Patch 36973 said one line 5 yd from a Runestone Bunny, Ticker 36976
--    two, cast the credit 69432 and despawned the bunny. No parachute, no follow before a first fight, no dismissal,
--    a new five with every flare, no explosion. Rows removed, each read on 2026-12-08:
--      smart_scripts 734361/0/0-4 (INVOKER_CAST 436972-436976 on being summoned)
--      smart_scripts 36973/0/0-1 (line at a bunny, SET_DATA to Ticker), 36974/0/0 (aggro line),
--      36976/0/16-19 (lines, credit 69432, SET_DATA to the bunny), 36843/0/0 (despawn on SET_DATA)
--      creature_text 36973 (1 row), 36974 (2), 36976 (3): the same lines the squad 36750/36780/36782 gets below
--    36976/0/0-15 and all of 36975 and 36972 (their fighting rows) stay.
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND ((`entryorguid` = 734361 AND `id` BETWEEN 0 AND 4)
  OR (`entryorguid` = 36973 AND `id` IN (0, 1)) OR (`entryorguid` = 36974 AND `id` = 0)
  OR (`entryorguid` = 36976 AND `id` BETWEEN 16 AND 19) OR (`entryorguid` = 36843 AND `id` = 0));
DELETE FROM `creature_text` WHERE `CreatureID` IN (36973, 36974, 36976);
UPDATE `creature_template` SET `AIName` = '' WHERE `entry` IN (734361, 36973, 36974, 36843) AND `AIName` = 'SmartAI';

-- 2. The harbor five 36972-36976 are townsfolk again: faction 106 and IMMUNE_TO_NPC as both TDBs (they were
--    faction 2 / 35 with PLAYER_CONTROLLED 0x8 for the stand-in), and Dual Wield 42459 on the four who carry two
--    weapons (TDB 12.1 creature_template_addon). speed_run 1.14286 as both TDBs (1 was the imported base value).
UPDATE `creature_template` SET `faction` = 106, `unit_flags` = (`unit_flags` & ~0x8) | 0x200, `speed_run` = 1.14286 WHERE `entry` IN (36972, 36973, 36974, 36975, 36976);
UPDATE `creature_template_addon` SET `auras` = '42459' WHERE `entry` IN (36973, 36974, 36975, 36976) AND (`auras` IS NULL OR `auras` = '');

-- 3. Runestone Bunny 36843 (16 spawns: the two sniffed columns of four and eight single ones): the explosion 69417
--    and the remains 69418 are cast from them, so they lose Quest Invisibility 1 (65050, not in either TDB; with it no
--    player sees their spell visuals) and every spawn takes the invisible display 17200 (the template's other
--    display, 20570, is a visible imp, and nothing marks the template a trigger: legion-lint L11). They already stand
--    still (MovementType 0), as MoP ledger 163 made them.
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 36843 AND `auras` = '65050';
UPDATE `creature` SET `modelid` = 17200 WHERE `id` = 36843 AND `map` = 1 AND `modelid` = 0;

-- 4. Scripts
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_gob_squad_member' WHERE `entry` IN (36750, 36780, 36781, 36782, 36783) AND `AIName` = '';

DELETE FROM `spell_script_names` WHERE `spell_id` IN (69310, 69555);
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(69310, 'spell_azshara_gob_squad_flare'),
(69555, 'spell_azshara_gob_squad_heartbeat');

-- 5. Patch 36780 opens menu 12253 ("$G Sir.:Ma'am.;" with "Dismissed!" and "<Make a series of complicated hand
--    gestures.>", both rows already in gossip_menu_option with their broadcast texts). No other template uses the
--    menu here (Patch 47374 of Twilight Highlands has menu 0), so MoP's per-creature conditions are not needed.
UPDATE `creature_template` SET `gossip_menu_id` = 12253, `npcflag` = `npcflag` | 1 WHERE `entry` = 36780;

-- 6. Lines. Groups 0 (enemy spotted), 1 (kill), 2 (hurt) and 3 (answer to the hand gestures) exist for all five.
--    Sourced: Patch's, Ticker's runestone and Newt's lines (wiki, Wowhead quote list of 36780). Ours: who says which
--    of the unassigned lines 36681-36703, the answers 36927-36935, and Ticker's group 7 (no broadcast text).
DELETE FROM `creature_text` WHERE `CreatureID` IN (36750, 36780, 36781, 36782, 36783);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
-- Patch
(36780, 0, 0, 'Target sighted.', 12, 0, 100, 0, 0, 0, 36680, 0, 0, 0, 'Patch - enemy spotted (owner only, in the script)'),
(36780, 1, 0, 'Hostile down.', 12, 0, 100, 0, 0, 0, 36694, 0, 0, 0, 'Patch - kill (owner only, in the script)'),
(36780, 1, 1, 'Enemy down.', 12, 0, 100, 0, 0, 0, 36702, 0, 0, 0, 'Patch - kill (owner only, in the script)'),
(36780, 2, 0, 'Medic!', 12, 0, 100, 0, 0, 0, 36689, 0, 0, 0, 'Patch - hurt (owner only, in the script)'),
(36780, 3, 0, 'What the heck was that?', 12, 0, 100, 6, 0, 0, 36927, 0, 0, 0, 'Patch - hand gestures'),
(36780, 3, 1, '%s looks confused.', 16, 0, 100, 0, 0, 0, 36930, 0, 0, 0, 'Patch - hand gestures'),
(36780, 3, 2, 'Now that''s just rude...', 12, 0, 100, 0, 0, 0, 36932, 0, 0, 0, 'Patch - hand gestures'),
(36780, 3, 3, 'Sir, I think the explosions and gunfire gave us away. You don''t have to use hand signals.', 12, 0, 100, 0, 0, 0, 36935, 0, 0, 0, 'Patch - hand gestures'),
(36780, 4, 0, 'Gob Squad reporting.', 12, 0, 100, 66, 0, 0, 36690, 0, 0, 0, 'Patch - landed'),
(36780, 4, 1, 'We''ve got your back.', 12, 0, 100, 0, 0, 0, 36691, 0, 0, 0, 'Patch - landed'),
(36780, 5, 0, 'Ticker, blow this thing.', 12, 0, 100, 0, 0, 0, 36713, 0, 0, 0, 'Patch - runestone order'),
(36780, 6, 0, 'Lead the way.', 12, 0, 100, 0, 0, 0, 36692, 0, 0, 0, 'Patch - runestone done'),
(36780, 6, 1, 'Awaiting your orders.', 12, 0, 100, 0, 0, 0, 36693, 0, 0, 0, 'Patch - runestone done'),
-- Newt (the lines with a female text only)
(36782, 0, 0, 'Enemy here.', 12, 0, 100, 0, 0, 0, 36684, 0, 0, 0, 'Newt - enemy spotted (owner only, in the script)'),
(36782, 0, 1, 'Hostile ahead.', 12, 0, 100, 0, 0, 0, 36683, 0, 0, 0, 'Newt - enemy spotted (owner only, in the script)'),
(36782, 1, 0, 'Target down.', 12, 0, 100, 0, 0, 0, 36698, 0, 0, 0, 'Newt - kill (owner only, in the script)'),
(36782, 1, 1, 'By a girl. Ouch.', 12, 0, 100, 0, 0, 0, 36699, 0, 0, 0, 'Newt - kill (owner only, in the script)'),
(36782, 2, 0, 'Medic!', 12, 0, 100, 0, 0, 0, 36689, 0, 0, 0, 'Newt - hurt (owner only, in the script)'),
(36782, 3, 0, 'Was that... Yoga?', 12, 0, 100, 6, 0, 0, 36928, 0, 0, 0, 'Newt - hand gestures'),
(36782, 3, 1, 'You want me to steal third?', 12, 0, 100, 6, 0, 0, 36929, 0, 0, 0, 'Newt - hand gestures'),
-- Grit
(36783, 0, 0, '12 o''clock.', 12, 0, 100, 0, 0, 0, 36681, 0, 0, 0, 'Grit - enemy spotted (owner only, in the script)'),
(36783, 0, 1, 'Spotted.', 12, 0, 100, 0, 0, 0, 36682, 0, 0, 0, 'Grit - enemy spotted (owner only, in the script)'),
(36783, 1, 0, 'Headshot!', 12, 0, 100, 0, 0, 0, 36703, 0, 0, 0, 'Grit - kill (owner only, in the script)'),
(36783, 1, 1, 'That''s for looking at me funny.', 12, 0, 100, 0, 0, 0, 36695, 0, 0, 0, 'Grit - kill (owner only, in the script)'),
(36783, 2, 0, 'Medic!', 12, 0, 100, 0, 0, 0, 36689, 0, 0, 0, 'Grit - hurt (owner only, in the script)'),
(36783, 3, 0, 'What did you just call my mother?', 12, 0, 100, 6, 0, 0, 36931, 0, 0, 0, 'Grit - hand gestures'),
(36783, 3, 1, '%s looks confused.', 16, 0, 100, 0, 0, 0, 36930, 0, 0, 0, 'Grit - hand gestures'),
-- Volt
(36781, 0, 0, 'Anyone up for a barbeque?', 12, 0, 100, 0, 0, 0, 36687, 0, 0, 0, 'Volt - enemy spotted (owner only, in the script)'),
(36781, 0, 1, 'Turnin'' up the heat!', 12, 0, 100, 0, 0, 0, 36688, 0, 0, 0, 'Volt - enemy spotted (owner only, in the script)'),
(36781, 1, 0, 'Roasted.', 12, 0, 100, 0, 0, 0, 36696, 0, 0, 0, 'Volt - kill (owner only, in the script)'),
(36781, 1, 1, 'I''m melting... melting!', 12, 0, 100, 0, 0, 0, 36697, 0, 0, 0, 'Volt - kill (owner only, in the script)'),
(36781, 2, 0, 'Medic!', 12, 0, 100, 0, 0, 0, 36689, 0, 0, 0, 'Volt - hurt (owner only, in the script)'),
(36781, 3, 0, 'Leading under the influence...', 12, 0, 100, 0, 0, 0, 36933, 0, 0, 0, 'Volt - hand gestures'),
(36781, 3, 1, '%s looks confused.', 16, 0, 100, 0, 0, 0, 36930, 0, 0, 0, 'Volt - hand gestures'),
-- Ticker
(36750, 0, 0, 'Meatbag spotted.', 12, 0, 100, 0, 0, 0, 36700, 0, 0, 0, 'Ticker - enemy spotted (owner only, in the script)'),
(36750, 0, 1, 'Incoming.', 12, 0, 100, 0, 0, 0, 36701, 0, 0, 0, 'Ticker - enemy spotted (owner only, in the script)'),
(36750, 1, 0, 'Messy.', 12, 0, 100, 0, 0, 0, 36685, 0, 0, 0, 'Ticker - kill (owner only, in the script)'),
(36750, 1, 1, 'BOOM!', 12, 0, 100, 0, 0, 0, 36686, 0, 0, 0, 'Ticker - kill (owner only, in the script)'),
(36750, 2, 0, 'Medic!', 12, 0, 100, 0, 0, 0, 36689, 0, 0, 0, 'Ticker - hurt (owner only, in the script)'),
(36750, 3, 0, 'I don''t think that''s physically possible, sir.', 12, 0, 100, 0, 0, 0, 36934, 0, 0, 0, 'Ticker - hand gestures'),
(36750, 3, 1, '%s looks confused.', 16, 0, 100, 0, 0, 0, 36930, 0, 0, 0, 'Ticker - hand gestures'),
(36750, 4, 0, 'On it.', 12, 0, 100, 0, 0, 0, 36710, 0, 0, 0, 'Ticker - runestone, starts'),
(36750, 5, 0, 'Almost done.', 12, 0, 100, 0, 0, 0, 36711, 0, 0, 0, 'Ticker - runestone, half way'),
(36750, 6, 0, 'It''s set. Get clear!', 12, 0, 100, 0, 0, 0, 36712, 0, 0, 0, 'Ticker - runestone, charge set'),
(36750, 7, 0, '%s is down. Signal the Gob Squad again to bring him back.', 16, 0, 100, 0, 0, 0, 0, 0, 0, 0, 'Ticker - dead while Ticker Required is open (ours; owner only, in the script)');

-- 7. Exploding Runestone 69417 (cast by a Runestone Bunny when Ticker's charge goes off) throws back players who
--    have Ticker Required open, not the squad, the naga or the bunnies. Ours (no source says whom it threw).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69417;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13, 1, 69417, 0, 0, 31, 0, 4, 0, 0, 0, 0, '', 'Exploding Runestone - knocks back players only'),
(13, 1, 69417, 0, 0, 9, 0, 14485, 0, 0, 0, 0, '', 'Exploding Runestone - knocks back players with Ticker Required open only');

-- 8. Locales. The squad's lines carry broadcast texts (frFR in hotfixes_legion.broadcast_text_locale for all of them);
--    Ticker's group 7 has none and gets a frFR row of its own (ours; "Brigade gob" is the client's frFR name of the squad,
--    broadcast text 36690). The frFR row of the deleted 36976/0/0 ("On it." without a broadcast text) goes with it.
DELETE FROM `creature_text_locale` WHERE `CreatureID` = 36976 AND `GroupID` = 0 AND `ID` = 0 AND `Locale` = 'frFR';
DELETE FROM `creature_text_locale` WHERE `CreatureID` = 36750 AND `GroupID` = 7 AND `ID` = 0 AND `Locale` = 'frFR';
INSERT INTO `creature_text_locale` (`CreatureID`,`GroupID`,`ID`,`Locale`,`Text`) VALUES
(36750, 7, 0, 'frFR', '%s est à terre. Faites de nouveau appel à la Brigade gob pour le ramener.');
