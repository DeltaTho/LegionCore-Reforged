-- Gilneas, Duskhaven coast (14347 Hold the Line): the Forsaken Invaders attack players who come near, instead of standing idle
-- until struck.
-- Cause: creature_template 34511 had flags_extra 2 (CIVILIAN), which stops a creature from ever starting a fight or
-- answering a call for help (Creature::canStartAttack, Creature::CanAssistTo). TDB and MoP have 0. Nothing scripts the
-- entry in Legion; the nearest creatures hostile to it (Duskhaven Watchmen 36211) stand 35+ yd from every spawn, so the
-- static invaders don't start NPC fights.
UPDATE `creature_template` SET `flags_extra`=`flags_extra`&~2 WHERE `entry`=34511;
