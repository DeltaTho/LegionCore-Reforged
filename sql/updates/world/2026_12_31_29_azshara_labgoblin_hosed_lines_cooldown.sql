-- Azshara: the Hulking Labgoblin at the Secret Lab says his "hosed" lines at most once every 10-15 s.
--
-- What the player sees: spraying the standing Hulking Labgoblin 36958 with the Fireliminator's Extinguish 68283 still
-- puts his fire out on every hit, but he says one of his three hosed lines only on the first hit and then at most every
-- 10-15 s, not on every 1 s spray. The summoned Labgoblin 36136 already has an 8 s cooldown (its id 8).
-- Cause: smart_scripts 36958 id 5 (SMART_EVENT_SPELLHIT 8 = SpellID, School, CooldownMin, CooldownMax; SmartScriptMgr.h:79)
-- had cooldown 0-0 and linked its Talk 2 (id 6), so the line came with every hit (SmartScript.cpp:3598-3612 re-arms the
-- row with RecalcTimer(cooldownMin, cooldownMax)). The fire removal stays without a cooldown: his timed list 3695800
-- re-lights 52855 every 15 s, and a throttled removal would leave him burning under the hose.
-- Changes (Legion's own rows): smart_scripts 36958 id 5 link 6 -> 0; id 6 from LINK (61) to its own SPELLHIT 68283 with a
-- 10000-15000 ms cooldown, same action (Talk 2, self).
UPDATE `smart_scripts` SET `link` = 0 WHERE `entryorguid` = 36958 AND `source_type` = 0 AND `id` = 5 AND `event_type` = 8 AND `event_param1` = 68283;
UPDATE `smart_scripts` SET `event_type` = 8, `event_param1` = 68283, `event_param2` = 0, `event_param3` = 10000, `event_param4` = 15000
  WHERE `entryorguid` = 36958 AND `source_type` = 0 AND `id` = 6 AND `action_type` = 1 AND `action_param1` = 2;
