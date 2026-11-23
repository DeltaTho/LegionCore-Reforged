-- Badlands: the Exploding Sheep of Fuselight lose a stray dummy aura.
-- Legion (read 2026-11-22): creature_template_addon 50594 auras '93751' (Explosive Sheep State, a DUMMY aura in 7.3.5) on all 50
--   sheep. No sniffed sheep has it (TDB 12.1.0 and 4.4.2 template addons: no aura) and nothing in Legion casts on it or checks it
--   (grep of src and smart_scripts). No sheep spawn has a creature_addon row of its own (queried).
-- Sourced: both TDBs (no aura). MoP a710afeb removed the same aura.
-- Overwrites: creature_template_addon 50594 auras '93751' -> NULL (the rest of the row kept).
UPDATE `creature_template_addon` SET `auras`=NULL WHERE `entry`=50594 AND `auras`='93751';
