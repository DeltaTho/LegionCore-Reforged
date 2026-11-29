-- Silverpine Forest, A Wolf in Bear's Clothing (27510): an Inconspicuous Bear (45750) shows itself when it dies. The bears are
-- Gilneas Liberation Front druids, and the dead bear is left as the Worgen Druid (45751: Displayid 34654-34656). In game
-- (2026-11-29) the bears stayed bears in death. The Silverpine port (dossier D-ambermill.md, 27510) left this out because the
-- TDB 4.4.2 and 12.1.0 bears have only Feral Charge, Demoralizing Roar and Swipe. MoP (b179e298 file 986_34 and mop_world
-- 45750 ids 0-5) gives credit at 1% health, updates the template to 45751, then kills and despawns it. The template update would
-- move Legion's loot and skinning ids onto 45751 (which has none) and the kill would no longer be the player's, so instead the
-- corpse takes 45751's model. Loot, skinning, XP and the kill credit (quest objective 45750 x10) stay with the bear, and
-- Creature::Respawn restores the native bear model.
-- Legion before this file: 45750 has SmartAI ids 6-8 only (2026_11_14_70); id 0 was left free for this.
DELETE FROM `smart_scripts` WHERE `entryorguid`=45750 AND `source_type`=0 AND `id`=0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45750, 0, 0, 0, 6, 0, 100, 0, 0, 0, 0, 0, 3, 45751, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 'Inconspicuous Bear - On Death - Morph To Worgen Druid');
