-- Hillsbrad Foothills: a Hill Fawn blessed for A Fighting Chance 28495 charges the nearest enemy, then explodes.
-- Hill Fawn 48187, wand Duskingdawn's Blessing 90679, Blessing aura 90685, Fawnplode 90686.
-- Cause: Legion's id 4 (linked from the wand's SpellHit, after id 3 sets faction 14) attacked only CLOSEST_CREATURE Hill Stag 48184
-- within 20 yd. 11 of the 23 fawn spawns (the doubled pair 130509/130510 among them) have no stag spawn within 20 yd, and the
-- template has flags_extra 2 (CIVILIAN), so Creature::canStartAttack never lets it pick a target by itself. Those fawns stood
-- still until 4818700 killed them at the 20 s mark, and Fawnplode went off where they stood.
-- Fix: id 4 attacks CLOSEST_ENEMY (target 25, Creature::SelectNearestTarget: nearest unit that IsValidAttackTarget, which for
-- faction 14 is every attackable unit: another fawn, a stag, a cougar or the player) within 40 yd, the wand's range (SpellRange 5,
-- 7.3.5 DB2), so the blesser is always a candidate. SmartAI::AttackStart then chases the target (the charge). Nothing changes
-- for the explosion: Fawnplode on death (id 5) at 20 s (4818700) or when it is killed.
-- Sourced: Wowhead comment on 28495 (2012): "They will put a fight against anything near them, that being other fawns, stags,
-- cougars or yourself. If there's no one to fight, they'll blow up." No TDB (4.4.2 / 12.1.0) has a wand script for 48187.
-- Ours: the 40 yd radius. Note: a GM-mode player is no valid target (Unit::IsValidAttackTarget / Unit::Attack).
-- Action 49 ATTACK_START; target 25 CLOSEST_ENEMY (param1 maxDist).
UPDATE `smart_scripts` SET `target_type`=25,`target_param1`=40,`target_param2`=0,`target_param3`=0,
`comment`='Hill Fawn - Linked - Attack the nearest enemy within 40 yd'
WHERE `entryorguid`=48187 AND `source_type`=0 AND `id`=4 AND `action_type`=49;
