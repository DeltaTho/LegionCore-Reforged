-- Azshara, quest 14250 Renewable Resource. MoP rebuilt this event on LoA; Legion has
-- its own working chain (Arcane Charge 35762 blasts 67915 once when Balboa is within 5 yd -> Balboa 35759 casts
-- Summon Besalt Bunny 67962 five times -> each Besalt Bunny 35772 drops one Animate Besalt Chunk 195602) and keeps
-- it, with his sniffed spawn and 10-point walkway path. Only its faults are fixed here.

-- 1. Besalt Bunny 35772: the chunk was summoned for 35000 seconds (SUMMON_GO's time is in seconds,
--    WorldObject::SummonGameObject -> SetRespawnTime), so unlooted chunks lay for 9.7 hours and were there for the next
--    player without a charge. Now 120 s, the duration of 67950 Summon Animate Besalt Chunk.
UPDATE `smart_scripts` SET `action_param2` = 120 WHERE `entryorguid` = 35772 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 50 AND `action_param1` = 195602;

-- 2. Balboa 35759 walks and runs as in TDB 12.1 and 4.4.2 (1.2 / 1.42857; Legion had the base 1 / 1).
UPDATE `creature_template` SET `speed_walk` = 1.2, `speed_run` = 1.42857 WHERE `entry` = 35759;

-- 3. Balboa cast nothing in a fight: Thundering Stomp 80835 (his creature_template_spell row; MoP and both TDBs cast it).
DELETE FROM `smart_scripts` WHERE `entryorguid` = 35759 AND `source_type` = 0 AND `id` = 6;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(35759, 0, 6, 0, '', 0, 0, 100, 0, 4000, 6000, 15000, 18000, 0, 11, 80835, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Balboa - In Combat - Cast Thundering Stomp');

-- 4. Balboa's yell when a charge hits him was a made-up English line without a broadcast text (no locale). 7.3.5 has
--    his own line, BroadcastText 35969 (enUS and frFR in hotfixes_legion). Ours: that it is this event that says it.
UPDATE `creature_text` SET `Text` = 'Leave Balboa alone you shiny gnats!', `BroadcastTextID` = 35969, `comment` = 'Balboa - hit by an Arcane Charge (14250)' WHERE `CreatureID` = 35759 AND `GroupID` = 0 AND `ID` = 0;
--    The text now comes from the broadcast text in every locale; the French row is brought in line with it
--    (hotfixes_legion broadcast_text_locale 35969 frFR, written from its bytes: NBSP before "!").
UPDATE `creature_text_locale` SET `Text` = CONVERT(UNHEX('4C61697373652042616C626F61207472616E7175696C6C652C206D6F7573746971756520717569206272696C6C65C2A021') USING utf8mb4) WHERE `CreatureID` = 35759 AND `GroupID` = 0 AND `ID` = 0 AND `Locale` = 'frFR';
