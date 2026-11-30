-- Burning Steppes: Flamekin Rager (9779) no longer carries Poison (744) as a permanent aura.
-- Cause: its creature_template_addon had auras '744' (a 15 s, 22 damage per 3 s poison), so every Rager ticked on itself. MoP's
-- template addon has no aura, none of MoP's 42 spawns (nor Legion's) has a creature_addon aura, TDB 12.1's template addon and
-- its 42 spawns have none either, and neither SmartAI (Legion ids 0/10/11, MoP 0/10/11) casts 744 on the Rager.
-- Change: clear the template addon's aura list, keeping the row's other fields.
UPDATE `creature_template_addon` SET `auras`=NULL WHERE `entry`=9779 AND `auras`='744';
