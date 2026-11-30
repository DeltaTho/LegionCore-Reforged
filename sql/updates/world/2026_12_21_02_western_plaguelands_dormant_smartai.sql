-- Western Plaguelands (zone 28): dormant SmartAI templates (internal notes ported-zones-ek.md).
--   45239 Lesser Val'kyr     FIX+ENABLE  source: TDB 12.1 = TDB 4.4.2 = MoP (Spectre Blast 85536 on the victim, first after
--                                        5-8 s, then every 12-15 s). Legion's dormant UWOW row had 2-4 s / 22-24 s; the generic
--                                        AI cast Spectre Blast from creature_template_spell meanwhile. 15 spawns, Andorhal,
--                                        phase 272 (Alliance val'kyr layer), faction 68 since the WPL port.
--   54638 Generic Bunny      LEAVE       313 spawns world-wide (Draenor/Broken Isles); its entry rows cast Chain Beam 167505 on
--                                        every spawn and run Legion-content lists; WPL's 5 are paladin class-hall triggers.
--   26401 Summer Scorchling  see 2026_12_21_01_arathi_dormant_smartai.sql (shared template, fixed once there).
-- Guarded: the row by key (DELETE + INSERT), AIName only when '' and no ScriptName.

DELETE FROM `smart_scripts` WHERE `entryorguid` = 45239 AND `source_type` = 0 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`,
  `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`,
  `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`,
  `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45239, 0, 0, 0, '', 0, 0, 100, 0, 5000, 8000, 12000, 15000, 0, 11, 85536, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Lesser Val''kyr - In Combat - Cast Spectre Blast');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 45239 AND `AIName` = '' AND `ScriptName` = '';
