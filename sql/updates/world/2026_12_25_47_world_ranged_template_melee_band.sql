-- Ranged shooters of the old 18-row SmartAI "ranged caster" template stop flipping back to their melee weapon at 5-10 yd
--
-- Cause: the template's melee band (id 8, and id 24 in the four doubled copies) is a range event 0-10 yd with no repeat
-- timer, so it fires every update and links to id 9 SET_SHEATH 1 (melee). Their Shoot spell (id 4, range event 5-30 yd,
-- linked to id 5 SET_SHEATH 2) can be fired from 5 yd, so between 5 and 10 yd the bow or gun drawn for each shot was put
-- away again on the next tick: the sword showed between shots (player report: Northwatch Rangers 39261, Northern Barrens).
-- The band now ends at 5 yd, where these Shoot spells stop working (7.3.5 SpellRange min 5), so the melee weapon only
-- comes out when the shooter really has to melee.
-- Source: 7.3.5 DB2 (SpellEquippedItems: the id 4 spell needs a bow, gun or crossbow; SpellMisc/SpellRange: min range 5).
-- Scope: only entries with exactly this pattern: id 8 range 0-10 repeat 0 -> id 9 SET_SHEATH 1, and id 4 range 5-30
-- casting such a spell -> id 5 SET_SHEATH 2. 104 entries. The 147 other users of the template (spell casters, throwers)
-- are unchanged. Upstream TDB has none of these scripts (it uses one "In Combat - Cast Shoot" row).
-- Legion rows changed: smart_scripts source_type 0, ids 8 (all 104) and 24 (17815, 17820, 18094, 28132):
-- event_param2 10 -> 5.

UPDATE `smart_scripts` SET `event_param2` = 5
WHERE `source_type` = 0 AND `id` IN (8, 24) AND `event_type` = 9 AND `event_param1` = 0 AND `event_param2` = 10
  AND `event_param3` = 0 AND `event_param4` = 0 AND `action_type` = 21 AND `link` = 9
  AND `entryorguid` IN (2151,2184,2951,3265,3282,3377,3382,3384,3394,3691,3696,3745,3845,3926,4070,4638,4654,4673,4831,
    5251,5847,6649,7016,7155,7956,8895,8901,11454,11488,11686,12236,12856,12864,12896,13601,14715,14733,14753,16097,17270,
    17427,17609,17622,17670,17815,17820,18094,18670,24738,28132,28580,30233,30238,30263,30265,30864,32969,33207,33359,
    34177,34204,34208,34419,34420,34603,34706,34790,34946,35312,35880,36015,36636,36660,36708,36752,36925,36975,36976,
    37560,38006,38032,39261,39268,39437,39951,39972,40063,40069,41306,41864,41865,43440,44400,44612,46250,46979,46993,
    47067,47479,47510,47528,48443,48631,48668);
