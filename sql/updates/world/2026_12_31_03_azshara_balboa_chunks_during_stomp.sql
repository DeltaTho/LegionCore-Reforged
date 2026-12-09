-- Azshara, quest 14250 Renewable Resource: an Arcane Charge that goes off while Balboa casts Thundering Stomp still
-- knocks five Animate Besalt Chunks off him. His five Summon Besalt Bunny 67962 casts (SPELLHIT 67915 link chain,
-- ids 1-5) were plain casts, which Spell::prepare refuses while the 1.5 s Thundering Stomp 80835 (id 6, file
-- 2026_12_29_31) is being cast (SPELL_FAILED_SPELL_IN_PROGRESS); the chain ran on and the charge was spent for nothing.
-- Cast flag 2 = SMARTCAST_TRIGGERED (SmartScriptMgr.h:1570): a triggered cast skips the in-progress check
-- (TRIGGERED_IGNORE_CAST_IN_PROGRESS, Spell.cpp:3881) and does not interrupt the stomp.
UPDATE `smart_scripts` SET `action_param2` = 2 WHERE `entryorguid` = 35759 AND `source_type` = 0 AND `id` IN (1, 2, 3, 4, 5) AND `action_type` = 11 AND `action_param1` = 67962;
