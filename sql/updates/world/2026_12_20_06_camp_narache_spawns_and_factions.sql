-- Camp Narache: the guard pair at the east entrance, markers and dummies that stand still, and the thorncallers, gun thieves and
-- invaders as the retail sniffs have them.
--
-- (a) Camp Narache Brave 7975: Legion 169388/169389 stand 0.98 yd apart at (-2841,-200), 64 yd from any TDB guard (MoP had the
-- same pair). Sourced: TDB 12.1 = TDB 4.4.2 put two guards at the east entrance (295454 at -2778.63,-243.908 facing 1.16937;
-- 295984 at -2784.82,-231.271 facing 6.03884) and all six guards idle; Legion: all six wander 3 yd (MovementType 1). The other
-- four Legion guards stand on TDB spots (0.0 yd). Matched by entry and position, not by MoP guid.
-- (b) Markers and dummies that wander 3 yd in Legion and are idle in both TDBs: the eight Romo's Half-Size Bunnies 37162 (the
-- Fledgling Braves' shooting targets, which a brave must find within 5 yd), the Mulgore Offering Credit Bunny 38438 at the
-- grave, and the eight Training Dummies 44848 (npc_training_dummy is Scripted_NoMovementAI: it never chases, but the random
-- wander of the spawn still moves it).
-- (c) Faction: Bristleback Thorncaller 36697 and Bristleback Gun Thief 36708 are faction 14 (hostile, attack on sight) in Legion;
-- TDB 12.1 = TDB 4.4.2 = MoP have 189 and 7 (neither hostile to either team: they fight when attacked). Starting-zone mobs of
-- Stop the Thorncallers and Rite of Courage.
-- (d) Bristleback Invaders 2952 (the Rite of Strength objective) carry npcflag 2 (questgiver) in Legion and give no quest; TDB
-- 12.1 = TDB 4.4.2 = MoP have 0.
-- 169388/169389 are Legion's own guids (checked: entry 7975, zone 6452); the statements also match their current position, so
-- they apply once and never move a spawn that was moved later.
-- Overwrites: creature 169388/169389 position; MovementType/spawndist 1/3 -> 0/0 on 6 + 8 + 1 + 8 spawns (by entry in zone 6452);
-- creature_template 36697 faction 14 -> 189, 36708 faction 14 -> 7, 2952 npcflag 2 -> 0.
UPDATE `creature` SET `position_x` = -2778.63, `position_y` = -243.908, `position_z` = 55.9913, `orientation` = 1.16937 WHERE `guid` = 169388 AND `id` = 7975 AND `map` = 1 AND ABS(`position_x` + 2841.44) < 0.5 AND ABS(`position_y` + 200.324) < 0.5;
UPDATE `creature` SET `position_x` = -2784.82, `position_y` = -231.271, `position_z` = 55.5632, `orientation` = 6.03884 WHERE `guid` = 169389 AND `id` = 7975 AND `map` = 1 AND ABS(`position_x` + 2840.85) < 0.5 AND ABS(`position_y` + 199.543) < 0.5;
UPDATE `creature` SET `MovementType` = 0, `spawndist` = 0 WHERE `id` IN (7975, 37162, 38438, 44848) AND `map` = 1 AND `zoneId` = 6452;
UPDATE `creature_template` SET `faction` = 189 WHERE `entry` = 36697;
UPDATE `creature_template` SET `faction` = 7 WHERE `entry` = 36708;
UPDATE `creature_template` SET `npcflag` = 0 WHERE `entry` = 2952;
