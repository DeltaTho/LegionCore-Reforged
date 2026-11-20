-- Searing Gorge, Set Them Ablaze! 28029: no tower burns before its Sentry Brazier is used; using it sets the tower ablaze for ten
-- minutes.
-- Legion before [V]: event_scripts 3201-3204 (the braziers' events, gameobject_template 149025/149030/149031/149032 Data2) did not
-- exist, so a brazier gave quest credit and lit nothing; the classic tower-top fire and smoke of each tower (spawntimesecs -600) were
-- never shown; 23 Cataclysm-sniffed Tower Fires (spawntimesecs 300) burned from server start, 15 on three tower tops and 8 beside
-- three braziers; the south-eastern tower's smoke 55622 (+600) smoked from server start.
-- Sourced: the classic layout (one Tower Fire and one Tower Smoke per tower, hidden until the brazier's event respawns them for
-- 600 s: AzerothCore base data, MoP 857dfaed / ac0d74c6); the user's play report on MoP (towers burning before lighting) and
-- test-sheet answer Q10 (no flames before).
-- Ours: the 23 sniffed fires are hidden and respawned by their own tower's event with the classic pair (each assigned to its nearest
-- brazier, 5-30 yd); MoP deleted the 15 tower-top ones, here they stay as Legion's rows (no deletion) and burn with the tower.
-- The eastern tower 149031 has no sniffed fires: tower-top fire 55624 and smoke 55621 only.
-- Replaces: gameobject spawntimesecs 300 on 56086-56108 (-> -600) and +600 on 55622 (-> -600).
UPDATE `gameobject` SET `spawntimesecs`=-600 WHERE `guid` BETWEEN 56086 AND 56108 AND `id` IN (148996,149017,149019,149020);
UPDATE `gameobject` SET `spawntimesecs`=-600 WHERE `guid`=55622 AND `id`=149018;

DELETE FROM `event_scripts` WHERE `id` IN (3201,3202,3203,3204);
INSERT INTO `event_scripts` (`id`,`delay`,`command`,`datalong`,`datalong2`,`dataint`,`x`,`y`,`z`,`o`) VALUES
-- 3201 south-western tower (brazier 149025): classic fire 55626 + smoke 55623; sniffed 56092-56101
(3201,0,9,55626,600,0,0,0,0,0),(3201,0,9,55623,600,0,0,0,0,0),
(3201,2,9,56092,600,0,0,0,0,0),(3201,2,9,56093,600,0,0,0,0,0),(3201,2,9,56094,600,0,0,0,0,0),(3201,2,9,56095,600,0,0,0,0,0),
(3201,2,9,56096,600,0,0,0,0,0),(3201,2,9,56097,600,0,0,0,0,0),(3201,2,9,56098,600,0,0,0,0,0),(3201,2,9,56099,600,0,0,0,0,0),
(3201,2,9,56100,600,0,0,0,0,0),(3201,2,9,56101,600,0,0,0,0,0),
-- 3202 south-eastern tower (brazier 149030): classic fire 55625 + smoke 55622; sniffed 56086-56091
(3202,0,9,55625,600,0,0,0,0,0),(3202,0,9,55622,600,0,0,0,0,0),
(3202,2,9,56086,600,0,0,0,0,0),(3202,2,9,56087,600,0,0,0,0,0),(3202,2,9,56088,600,0,0,0,0,0),(3202,2,9,56089,600,0,0,0,0,0),
(3202,2,9,56090,600,0,0,0,0,0),(3202,2,9,56091,600,0,0,0,0,0),
-- 3203 eastern tower (brazier 149031): classic fire 55624 + smoke 55621
(3203,0,9,55624,600,0,0,0,0,0),(3203,0,9,55621,600,0,0,0,0,0),
-- 3204 western tower (brazier 149032): classic fire 55631 + smoke 55630; sniffed 56102-56108
(3204,0,9,55631,600,0,0,0,0,0),(3204,0,9,55630,600,0,0,0,0,0),
(3204,2,9,56102,600,0,0,0,0,0),(3204,2,9,56103,600,0,0,0,0,0),(3204,2,9,56104,600,0,0,0,0,0),(3204,2,9,56105,600,0,0,0,0,0),
(3204,2,9,56106,600,0,0,0,0,0),(3204,2,9,56107,600,0,0,0,0,0),(3204,2,9,56108,600,0,0,0,0,0);
