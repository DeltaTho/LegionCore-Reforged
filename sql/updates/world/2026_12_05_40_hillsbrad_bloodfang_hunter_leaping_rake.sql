-- Hillsbrad Foothills, Southshore fields: the Bloodfang Forsaken Hunters 48272 open their fight with Leaping Rake again.
--
-- Legion had no AI for them, so AggressorAI ran their creature_template_spell list (Stalking 86237, Leaping Rake 89712), and
-- it never casts Leaping Rake: the spell is a jump (effect 41) plus a 2 s stun (aura 12), and SpellInfo::CanAutoCast refuses a
-- jump when the victim is in melee range and a stun when the victim is not casting (SpellInfo.cpp:4380-4431). The first try
-- also waits 15-30 s (UnitAI.cpp:206-209, CombatAI.cpp:280). The hunters only meleed.
-- The retail sniffs (TDB 12.1.0 and 4.4.2) and MoP (mop_world) give them SmartAI: Stalking on spawn and on evade, Leaping Rake
-- on aggro at the invoker. Only the aggro row is needed here: Legion's creature_template_addon already carries Stalking 86237,
-- and CreatureAI::_EnterEvadeMode reloads the addon after clearing auras. Spell checked in the 7.3.5 DB2 (range 0-30 yd, effects
-- as in 5.4.8). Enums: event 4 AGGRO, action 11 CAST, target 7 ACTION_INVOKER, as in SmartScriptMgr.h. No creature_text for
-- 48272, so AggressorAI's chatter is not lost.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=48272 AND `ScriptName`='';
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `entryorguid`=48272;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(48272,0,0,0,'',4,0,100,0,0,0,0,0,0,11,89712,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Bloodfang Forsaken Hunter - On Aggro - Cast Leaping Rake on Invoker');
