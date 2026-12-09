-- Azshara: Valormok Grunts no longer flash their gun after each Cleave.
--
-- What the player sees: a Valormok Grunt 36815 in melee cleaves with his melee weapon in hand; the ranged weapon no
-- longer shows for a moment after every Cleave.
-- Cause: row 16 (RANGE 0-5, Cleave 40505) links to row 5, the "Set Ranged Weapon Model" (SET_SHEATH 2) link of the Shoot
-- row 4, so each Cleave also sheathed to ranged until row 8 (RANGE 0-10) set the melee sheath again on the next update.
-- TDB 12.1's Cleave row (36815 id 1) has no link. Changes smart_scripts 36815 id 16: link 5 -> 0.
UPDATE `smart_scripts` SET `link` = 0 WHERE `entryorguid` = 36815 AND `source_type` = 0 AND `id` = 16 AND `event_type` = 9 AND `action_type` = 11 AND `action_param1` = 40505;
