-- The Lost Isles, 14019 Monkey Business: the Bomb-Throwing Monkey is launched into the air (dossier L1 port table row 235,
-- brief B-MONKEY). SHIPS WITH the SpellScript of B-MONKEY (spell_loi_nitro_potassium_bananas on 67917).
--
-- Legion today (verified, SmartAI 34699 ids 0-3): banana hit 67917 -> credit 35760 -> sound 18658 -> the monkey casts 67919
-- Exploding Bananas on itself -> action 37 DIE in the same link chain. 67919's straight-up knock-back moves no creature in
-- Legion (MotionMaster::MoveKnockbackFrom with speedXY 0 -> MoveSplineInitArgs::Validate refuses velocity <= 0.1,
-- MoveSpline.cpp:316), and the monkey dies on the spot: a corpse where the sources say "launched up into the air ... they
-- fall back down after awhile" (completion text; comments 2010-07-20, 2010-12-07, 2011-01-19) and "2 or 3 credits per monkey
-- if you are quick" (2010-12-13).
-- Now: ids 0-1 (credit, sound) stay; id 1 no longer links on. The cast of 67919 moves into the SpellScript, before its jump
-- (a cast after the jump would put a new EffectMovementGenerator(0) in the controlled slot and the landing would report id 0).
-- New id 2: the monkey dies when the launch (MoveJump id 67919, EFFECT_MOTION_TYPE 16) lands (ours, as MoP).
-- Idempotent: DELETE + INSERT on (entry, 0, id).

DELETE FROM `smart_scripts` WHERE `entryorguid` = 34699 AND `source_type` = 0 AND `id` IN (1, 2, 3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34699,0,1,0,'',61,0,100,0,0,0,0,0,0,4,18658,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bomb-Throwing Monkey - Linked - Play Sound'),
(34699,0,2,0,'',34,0,100,0,16,67919,0,0,0,37,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Bomb-Throwing Monkey - On Banana Launch Landed (effect motion 67919) - Die');
DELETE FROM `spell_script_names` WHERE `spell_id` = 67917 AND `ScriptName` = 'spell_loi_nitro_potassium_bananas';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (67917,'spell_loi_nitro_potassium_bananas');
