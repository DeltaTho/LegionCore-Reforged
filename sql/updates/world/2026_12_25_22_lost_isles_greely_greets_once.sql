-- The Lost Isles (25110 -> 25122 Morale Boost): Assistant Greely yells "I'VE GOT AN IDEA!" once, when she first joins the
-- player after the 25110 hand-in, not on every re-summon. The yell moves to spell_kcgyi_assistant_greely (73631, once per
-- player per server run, only while 25122 is not yet taken). Removes Legion's 39199 id 0 (AI init -> Talk 0), which yelled
-- it at every summon: zone change, login, resurrection and every walk back into the mine area group.
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39199 AND `source_type` = 0 AND `id` = 0 AND `event_type` = 37;
