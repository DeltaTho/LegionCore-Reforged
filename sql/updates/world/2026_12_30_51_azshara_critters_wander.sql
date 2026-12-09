-- Azshara: the rabbits and squirrels hop about.
-- Legion: all 94 Rabbits 721 and 78 Squirrels 1412 of zone 16 have MovementType 0 and spawndist 0 and stand frozen
-- (a spawn moves only from its own row: legion-lint L16 [confirmed], port-diff "idle only in Legion").
-- Sourced: TDB 12.1.0 and 4.4.2 have every one of these spots wandering: Rabbit MovementType 1 wander 15 (98 of 98),
-- Squirrel MovementType 1 wander 20 (78 of 78); the same values the Northern Barrens port used (2026_12_27_16).
-- Legion rows overwritten: creature.MovementType 0 -> 1 and spawndist 0 -> 15 / 20 on the listed guids. Nothing else.
UPDATE `creature` SET `MovementType` = 1, `spawndist` = 15 WHERE `id` = 721 AND `zoneId` = 16 AND `MovementType` = 0 AND `guid` IN (
  97977, 98019, 98030, 98050, 98057, 98114, 98130, 98138, 98176, 98190, 98207, 98220,
  98223, 98242, 98246, 98294, 98332, 98333, 98340, 98352, 98368, 98550, 98566, 98568,
  98571, 98573, 98582, 98609, 98617, 98621, 98633, 98644, 98661, 98690, 98720, 98732,
  98734, 98743, 98744, 98859, 98920, 98922, 98923, 98924, 98933, 98944, 98948, 98954,
  98960, 98961, 98969, 98973, 98978, 99092, 99093, 99098, 99103, 99109, 99110, 99112,
  99123, 99149, 99177, 99194, 99209, 99218, 99245, 99261, 99263, 99268, 99271, 99288,
  99290, 99304, 99306, 99317, 99332, 99343, 99370, 99397, 99455, 99456, 99467, 99477,
  99481, 99491, 99574, 99598, 99795, 99797, 99803, 99805, 99862, 100274);
UPDATE `creature` SET `MovementType` = 1, `spawndist` = 20 WHERE `id` = 1412 AND `zoneId` = 16 AND `MovementType` = 0 AND `guid` IN (
  97949, 98059, 98097, 98113, 98116, 98129, 98135, 98140, 98148, 98151, 98152, 98164,
  98165, 98171, 98192, 98256, 98257, 98322, 98323, 98358, 98360, 98373, 98565, 98572,
  98604, 98612, 98620, 98624, 98627, 98634, 98635, 98641, 98653, 98699, 98704, 98717,
  98725, 98727, 98830, 98849, 98851, 98855, 98858, 98917, 98926, 98932, 98951, 98953,
  99099, 99118, 99122, 99174, 99189, 99197, 99203, 99210, 99219, 99221, 99240, 99249,
  99273, 99292, 99293, 99307, 99309, 99320, 99335, 99353, 99355, 99366, 99402, 99411,
  99420, 99446, 99473, 99558, 99794, 99796);
