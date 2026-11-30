-- Echo Isles: a Wildmane Cat (guid 81081), a Spitescale Wavethrasher (81113) and a Darkspear Tribesman (81110) carried UWOW's
-- generic 15-row "bolt caster" SmartAI under their own guid. A guid script replaces the entry's script (SmartScript::GetScript
-- takes the negative guid first), so that one cat cast Shadow Bolt from 15 yd instead of Leaping Rush / Swipe / Wild Pounce and
-- that one Wavethrasher lost its Frost Cleave. The Tribesman's entry has no AIName, so its rows never ran.
-- 2026_11_30_99 already deleted the flee row (id 11) of these three guids; the rest of the copy goes now so the entry scripts
-- (38046 Wildmane Cat 3 rows, 38300 Spitescale Wavethrasher 1 row) apply to them as to their neighbours.

DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid` IN (-81081,-81113,-81110);
