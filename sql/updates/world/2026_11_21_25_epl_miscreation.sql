-- Eastern Plaguelands, What I Do Best (27371): the Death's Step Miscreations blew themselves up at the start of every fight.
--
-- Before: Death's Step Miscreation 45444 had neither AIName nor ScriptName, so the generic AI cast its creature_template_spell
-- list, Toxic Waste 83019 and Blight Bomb 83021, on a cd..2cd timer at any health; Blight Bomb (5 s cast, no cooldown: the
-- generic AI then casts it back to back) kills its caster when it completes. A Miscreation therefore wound up its own death
-- within seconds of each pull, at full health.
--
-- What the player should see (the MoP research's ruling): a Miscreation brought below 30 % health starts a 5 s Blight Bomb cast;
-- interrupted, it fights on; completed, it dies and burns the enemies within 20 yd.
--  * Sourced: spell 83021 (7.3.5 DB2 as 5.4.8): 5 s cast, effect 0 school damage to the caster's enemies in 20 yd, effect 1
--    INSTAKILL on the caster, no castable-while-dead attribute: shapes that fit a living caster. A 2014-04-12 [+3] comment
--    describes a mind-controlled Miscreation blowing itself up with it.
--  * Ours: the 30 % threshold, once per life (NOT_REPEATABLE, reset on evade/respawn), interrupting a Toxic Waste cast in
--    progress (cast flag INTERRUPT_PREVIOUS), not triggered (cast bar, interruptible). Both TDBs cast it on death instead.
--  * Toxic Waste: both TDBs' row (5-8 s, then every 19-26 s, on the victim). It is an abilities row (scope H); it is here
--    because giving the entry SmartAI ends the generic AI that cast it.
-- The creature_template_spell list stays (SmartAI ignores it; a charmed Miscreation's bar uses the template spells).

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 45444;

DELETE FROM `smart_scripts` WHERE `entryorguid` = 45444 AND `source_type` = 0 AND `id` IN (0, 1);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45444, 0, 0, 0, '', 2, 0, 100, 1, 0, 30, 0, 0, 0, 11, 83021, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Death''s Step Miscreation - Below 30% Health - Cast Blight Bomb (once)'),
(45444, 0, 1, 0, '', 0, 0, 100, 0, 5000, 8000, 19000, 26000, 0, 11, 83019, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Death''s Step Miscreation - In Combat - Cast Toxic Waste');
