-- Burning Steppes: dead guid script on one Cockroach. smart_scripts rows 13, 54, 55, 56 of entryorguid -120562 (channel Shadow
-- Beam 55070, Shadow Word: Pain, Shadow Bolt Volley, Unstable Affliction) are left over from the creature that used guid 120562
-- in UWOW's data; the spawn 120562 is now a Cockroach (45439, -3845, -830) whose template has AIName '' and no ScriptName, so the
-- rows never run (MoP: guid 120562 is another creature and has no rows). Nothing in src or sql names 120562 as a script.
DELETE FROM `smart_scripts` WHERE `entryorguid` = -120562 AND `source_type` = 0 AND `id` IN (13,54,55,56);
