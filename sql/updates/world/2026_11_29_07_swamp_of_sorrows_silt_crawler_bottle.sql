-- Swamp of Sorrows, Drinks on the Rocks 27592: every Silt Crawler holds its bottle of Silversnap Ice.
--
-- What was wrong in Legion [V world_legion]: Silt Crawlers 922 carried nothing (creature_template_addon auras ''); 88038
--   'Stolen Silversnap Ice' was only in their creature_template_spell list, so the generic AI cast it on itself in combat.
-- What the player sees now: each crawler holding a bottle of Silversnap Ice ("That crawler's holding a bottle of Silversnap Ice!",
--   the spell's description) before he attacks it.
-- Sourced: comments 27592 2011-01-23 [+8], 2011-10-31 [+7]; 88038 (7.3.5 Spell DB2: dummy aura, infinite duration). Ours: the
--   aura on every crawler (the TDBs cast it on half of them at respawn).
-- Legion rows overwritten (reason): creature_template_addon 922 auras '' -> '88038'. Nothing deleted; the spell stays in Legion's
--   creature_template_spell list (a cast of an aura already on it changes nothing).
-- Idempotent: absolute UPDATE.

UPDATE `creature_template_addon` SET `auras` = '88038' WHERE `entry` = 922;
