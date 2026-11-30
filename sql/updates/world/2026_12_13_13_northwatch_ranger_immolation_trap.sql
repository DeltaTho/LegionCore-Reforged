-- Durotar: the Northwatch Ranger (39261) throws its Immolation Trap at its target, not at itself.
-- Cause: row 17 "Cast Immolation Trap" (78578, periodic damage aura, enemy implicit target) used target type 1 (self), so the
-- ranger burned itself; MoP's row uses target 2 (victim). Also the "Stop Moving on Aggro" row existed twice as id 0, once with
-- link 0 and once with link 1 (the one chained to the Shoot cast); MoP has no such row. The unlinked twin goes.

UPDATE `smart_scripts` SET `target_type`=2 WHERE `source_type`=0 AND `entryorguid`=39261 AND `id`=17 AND `action_type`=11 AND `action_param1`=78578 AND `target_type`=1;
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=39261 AND `id`=0 AND `link`=0 AND `event_type`=4 AND `action_type`=21;
