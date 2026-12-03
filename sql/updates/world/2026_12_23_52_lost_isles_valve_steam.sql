-- The Lost Isles (25204 Release the Valves): each valve gives a burst of steam when the player turns it.
-- Port of MoP (final state: once per turn). Sourced: comment
--    25204 2013-04-08; DB2 73838 (the valves' goober spell, a dummy on bunny 33765 with no script) and 73839 "Cosmetic - Water
--    Steam Impact". Legion: the valves have no AI. GameObject::Use (goober) calls SetLootState(GO_ACTIVATED, user) once per use
--    (GameObject.cpp ~1872) -> SmartGameObjectAI::OnStateChanged -> SMART_EVENT_GO_STATE_CHANGED (70) with state 2 and the
--    user as invoker; SMART_ACTION_CAST from a gameobject is go->CastSpell(invoker) (SmartScript.cpp ~697): the spell targets
--    its caster, the object's trigger at the valve.
UPDATE `gameobject_template` SET `AIName` = 'SmartGameObjectAI' WHERE `entry` IN (202609, 202610, 202611, 202612) AND `AIName` = '' AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (202609, 202610, 202611, 202612) AND `source_type` = 1 AND `id` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(202609,1,0,0,'',70,0,100,0,2,0,0,0,0,11,73839,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Valve #1 - On Activated - Cast Cosmetic Water Steam Impact'),
(202610,1,0,0,'',70,0,100,0,2,0,0,0,0,11,73839,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Valve #2 - On Activated - Cast Cosmetic Water Steam Impact'),
(202611,1,0,0,'',70,0,100,0,2,0,0,0,0,11,73839,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Valve #3 - On Activated - Cast Cosmetic Water Steam Impact'),
(202612,1,0,0,'',70,0,100,0,2,0,0,0,0,11,73839,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Valve #4 - On Activated - Cast Cosmetic Water Steam Impact');

