-- Northern Barrens, Club Foote (14034): the two Theramore Deck Hands go for the clubber and leave after the fight.
-- What the player sees: clubbing Chief Engineer Foote brings two Theramore Deck Hands at the bar as before, and both attack
-- the clubber at once, whatever their level; when the fight ends (both killed, the clubber dead or out of reach) the
-- survivors disappear 10 s later instead of standing hostile at the bar for 5 minutes.
-- Sourced: the deck hands turn on the player and attack on the club (beta comment 2010-07-07 [+18]; MoP Q33 "both deck
-- hands turn red and attack"). The sources say nothing of the aftermath; ours: the 10 s out-of-combat despawn (on MoP the
-- tavern's own deck hands went back to rest; Legion has none in the tavern, these are summons).
-- Was wrong in Legion: Sashya's list 3465100 summoned them TIMED_OR_DEAD 300 s with no attack on the clubber (param5 0), so
-- they began only by proximity aggro and, since the timer runs only out of combat (TemporarySummon.cpp), lingered 5 min
-- hostile to any Horde player in the Broken Keel, two more per club. Running the summons from Sashya's timed list also
-- cut her and Hargash's Who's Shroomin' Who? exchange (list 3465110 on the same holder, SmartScript::SetScript9 replaces
-- the running list) when Foote was clubbed during it.
-- Now Foote summons them himself in his club link chain (SUMMON_CREATURE at SMART_TARGET_POSITION with attackInvoker 1:
-- AttackStart on the clubber, the chain's invoker; Unit::Attack puts them in combat at once), TIMED_OR_DEAD 10 s
-- (corpses stay lootable as before, TIMED_OR_DEAD removes them only once DEAD). Same spots and facings as Legion's list.
-- Overwrites Foote's smart_scripts 34754 id 5 (set data 1 1 on Sashya, from 2026_12_26_80) and adds id 11.
-- Removes Sashya's 34651 id 0 (on data 1 1 run list 3465100, from 2026_12_26_80) and Legion's list 3465100 ids 0-1 (the two
-- summons, moved to Foote; nothing else calls the list). Keeps Sashya's id 10 / list 3465110 (Who's Shroomin' Who?) and
-- her AIName (still used by id 10).

DELETE FROM `smart_scripts` WHERE `entryorguid` = 34754 AND `source_type` = 0 AND `id` IN (5, 11);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(34754, 0, 5, 11, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 34707, 1, 10000, 0, 1, 0, 8, 0, 0, 0, 0, -1048.97, -3642.17, 23.877, 4.59, 'Chief Engineer Foote - Linked - Summon Theramore Deck Hand (attacks the clubber, gone 10 s after the fight)'),
(34754, 0, 11, 6, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 12, 34707, 1, 10000, 0, 1, 0, 8, 0, 0, 0, 0, -1056.83, -3654.11, 23.96, 0.383, 'Chief Engineer Foote - Linked - Summon Theramore Deck Hand (attacks the clubber, gone 10 s after the fight)');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 34651 AND `source_type` = 0 AND `id` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3465100 AND `source_type` = 9 AND `id` IN (0, 1);
