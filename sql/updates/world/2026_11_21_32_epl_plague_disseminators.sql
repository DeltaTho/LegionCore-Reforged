-- Eastern Plaguelands, Postponing the Inevitable (27420): overcharging a Plague Disseminator.
--
-- Before (Legion's own rows): the Overcharged Mote's Overcharge 84973 on a Disseminator 45475 started a timed list that, 2 s
-- later, gave the kill credit and killed the construct. Nothing spent a Plague Disseminator Control Rune (one rune did all three:
-- the rune is only a totem item of 84973), no beam ran and nobody was thrown back.
--
-- What the player should see (quest text: "aim them ... then overcharge"; comments 2010-11-26 [+28], 2013-01-22; DB2): he stands
-- under a Disseminator with a rune and uses the Mote; the Overcharge Effect 84972 runs from him to the construct (a dummy aura on
-- it), knocks him back (knockback 100 on the caster), gives the credit (effect KILL_CREDIT 45475 on the caster) and spends one rune
-- (its reagent: 1 x 61037), and the construct dies. "Do this three times."
-- Mechanism (as on MoP, rows of the LoA data both cores share): on the Overcharge hit (5 s cooldown) the player casts 84972 on the
-- Disseminator, not triggered, so the reagent is taken; on the 84972 hit it dies.
-- Replaced Legion rows: smart_scripts 45475 id 0 and the timed list 4547500 ids 0-1 (their credit would come on top of 84972's).

DELETE FROM `smart_scripts` WHERE (`entryorguid` = 45475 AND `source_type` = 0 AND `id` IN (0, 1)) OR (`entryorguid` = 4547500 AND `source_type` = 9);
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45475, 0, 0, 0, '', 8, 0, 100, 0, 84973, 0, 5000, 5000, 0, 86, 84972, 0, 7, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Plague Disseminator - On Spellhit Overcharge - Invoker Casts Overcharge Effect on it (spends a rune)'),
(45475, 0, 1, 0, '', 8, 0, 100, 0, 84972, 0, 0, 0, 0, 37, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Plague Disseminator - On Spellhit Overcharge Effect - Die');
