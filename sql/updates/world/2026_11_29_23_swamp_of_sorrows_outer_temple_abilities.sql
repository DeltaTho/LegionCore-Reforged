-- Swamp of Sorrows: the outer Sunken Temple's Atal'ai, Corrupted Guardians and step bosses cast their spells.
--
-- The SmartAI rows of Murk Spitter 5225, Cursed Atal'ai 5243, Enthralled Atal'ai 5261, Mummified Atal'ai 5263, Atal'ai
-- Priest 5269, Corrupted Guardian 46068, Priestess Udum'bra 46424, Gomora the Bloodletter 46623 and Jammal'an the Prophet
-- 46656 (45 rows) carry Difficulties '1,3' with the old dungeon event flags 2 / 3: SmartScript::FillScript skips a row whose
-- Difficulties do not list the map's difficulty (continents are DIFFICULTY_NONE), and every spawn of these entries is on map
-- 0, so they cast nothing (AIName SmartAI, no generic AI). The rows are kept as they are; only the list and the deprecated
-- difficulty bits 0x02-0x10 go (SmartScriptMgr.cpp rejects those bits once Difficulties is empty), so event_flags 2 -> 0 and
-- 3 -> 1 (not repeatable), as 2026_11_20_21_wpl_ace_in_the_hole.sql did. Every spell exists in 7.3.5 (spell_diff.py: 6917,
-- 9613, 11639, 11642, 12468, 12492, 16186, 16583, 18266, 81109 differ only in base points; 8376, 12020, 12021, 75015, 79893,
-- 88844 unchanged). Legion-only fault (UWOW's dungeon-converted rows).
--
-- Atal'ai Priest 5269's flee at 15 % health (ids 11 flee, 13 line) carries event_phase_mask 3 = phases 1 | 2 (Legion's
-- SmartScript::IsInPhase: bit 1 << (phase - 1)). Its id 10 (mask 2, the low-mana phase 2 set by id 7) enters phase 3 at the
-- same 15 % health, so a priest low on mana skipped the flee and the line. Mask 7 (phases 1 | 2 | 3): it flees from phase 1
-- directly and from phase 2 after id 10; both rows are not repeatable, so it flees once. UWOW's own rows; id 12 (evade, mask 3)
-- is left alone (OnReset sets phase 0 anyway).
--
-- Overwrites (Legion values): smart_scripts source_type 0 of the nine entries, Difficulties '1,3' and event_flags 2 / 3 only;
-- 5269 ids 11 / 13 event_phase_mask 3. Idempotent: the first UPDATE matches only rows still listed '1,3', the second is absolute.

UPDATE `smart_scripts` SET `event_flags` = `event_flags` & ~30, `Difficulties` = ''
WHERE `source_type` = 0 AND `entryorguid` IN (5225, 5243, 5261, 5263, 5269, 46068, 46424, 46623, 46656) AND `Difficulties` = '1,3';

UPDATE `smart_scripts` SET `event_phase_mask` = 7 WHERE `source_type` = 0 AND `entryorguid` = 5269 AND `id` IN (11, 13);
