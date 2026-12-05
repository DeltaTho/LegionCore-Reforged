-- Northern Barrens: Barrens Vultures bite and screech at the player they fight instead of at themselves.
-- Legion's SmartAI 34640 ids 0-1 cast Bloody Screech 24423 and Bite 113687 at target 1 (SELF). In 7.3.5 both spells'
-- first target is TARGET_UNIT_TARGET_ENEMY (24423: effect 64 triggers Mortal Wounds 115804, -25% healing taken; 113687:
-- weapon damage 100%), and Legion lets a caster target itself with an enemy spell (legion_lint L8, 9beb9d47), so each
-- vulture bit itself and put Mortal Wounds on itself. Both rows now target the victim (2). Timers and spells are Legion's.
-- Overwrites Legion: smart_scripts 34640/0 ids 0 and 1, target_type 1 -> 2. The stale guid script -86987 (one vulture whose
-- only row boarded a vehicle in Icecrown) is removed in 2026_12_27_20, so that vulture runs these rows too.
UPDATE `smart_scripts` SET `target_type` = 2 WHERE `entryorguid` = 34640 AND `source_type` = 0 AND `id` IN (0, 1);
