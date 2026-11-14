-- Silverpine Forest, Of No Consequence (27547): a rescued Cowering Trooper can be clicked once.
-- Legion's own SmartAI credits the clicker (On Spellclick -> kill credit 45910), says its line and despawns 4 s after the line, but
-- the trooper kept its spellclick flag meanwhile, so the same player could click it again and again in those ~7 s and finish the
-- quest on one trooper. Its link chain already points at a row 2 that did not exist (row 1 links to 2): that row now removes the
-- spellclick flag, as the MoP fix does. Legion's rows 0, 1 and 3 stay (no Legion row removed or changed).
-- Not ported: MoP's npc_spellclick_spells row (the MoP fault was a wrong spellclick spell, 90102; Legion has no spellclick row and
-- credits through SmartAI::OnSpellClick, which Unit::HandleSpellClick calls with or without one), MoP's On Respawn immune flags
-- (Legion's template already has UNIT_FLAG_NON_ATTACKABLE | IMMUNE_TO_PC and the cower aura 91166) and MoP's 2 s despawn (Legion
-- despawns 4 s after the line ends).
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 45910;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 45910 AND `source_type` = 0 AND `id` = 2;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45910, 0, 2, 0, '', 61, 0, 100, 0, 0, 0, 0, 0, 0, 83, 16777216, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Cowering Trooper - On Spellclick - Remove Spellclick Flag');
