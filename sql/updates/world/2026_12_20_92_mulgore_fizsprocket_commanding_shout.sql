-- Mulgore, ledger rows 4 / 7 / 38 touch Supervisor Fizsprocket 3051 (MoP wave 1, later B row 119). Legion's row 0 ("Cast
-- Commanding Shout on Aggro") casts spell 7973, which in 7.3.5 is "Summon Deviate Viper" (SpellEffect 28, creature 5755):
-- the supervisor summons a viper into the pull. The spell meant is 79733 Commanding Shout (SpellEffect aura 230, party
-- buff, 7.3.5 DB2) which MoP's row casts; TDB 12.1's row carries the same dropped digit, so it is not a witness here.
-- Guarded on the old spell id, so a replay, or the same fix drafted in scope B, does nothing twice.
UPDATE `smart_scripts` SET `action_param1` = 79733
WHERE `entryorguid` = 3051 AND `source_type` = 0 AND `id` = 0 AND `action_type` = 11 AND `action_param1` = 7973;
