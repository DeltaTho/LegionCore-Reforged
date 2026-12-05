-- Northern Barrens: the Far Watch Caravan Kodo 34432 (pack kodo of rides 1 and 2, 13949 and 13975) follows its lead kodo from
-- the moment it is summoned.
-- Legion before 2026_12_26_30: 34432 had no AIName; as the guardian summon of the lead kodo (spell 65494, SummonProperties 186)
-- it got AnyPetAI, which follows its owner whenever it is not following (CombatAI.cpp AnyPetAI::UpdateAI). 2026_12_26_30 gave it
-- SmartAI (data row: despawn; evade row: follow again), and SmartAI starts no follow of its own after a summon
-- (Spell::SummonGuardian issues no MoveFollow; SmartAI follows its owner only after an evade), so the pack kodo stood at the
-- summon spot while the lead kodo walked off. Ride 1's Razormane Raiders 34487 reveal only when a 34432 comes within 30 yd
-- (34487 id 0, event 75), so ride 1 had no ambush at all.
-- Now: JUST_SUMMONED (TempSummon::InitSummon -> SmartAI::IsSummonedBy) -> FOLLOW the summoner (target 23 OWNER_OR_SUMMONER =
-- Unit::GetAnyOwner -> TempSummon::GetSummoner, the lead kodo 34430 or 34577) at 3 yd, angle 3, the same follow as the evade row
-- 34432 id 1. No end entry (FOLLOW's arrival check looks for entry 0, which never matches), no credit.
-- What the player sees: the pack kodo walks behind the lead kodo on rides 1 and 2, and on ride 1 the Razormane Raiders come out
-- of hiding along the road as it passes (Wowhead 13949; MoP test sheet Q5 "Razormane raiders run at the kodo").
-- Adds smart_scripts 34432 id 2 (34432 has no Legion rows of its own; ids 0-1 are 2026_12_26_30's). Removes nothing of Legion's.
DELETE FROM `smart_scripts` WHERE `entryorguid`=34432 AND `source_type`=0 AND `id`=2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34432,0,2,0,'',54,0,100,0,0,0,0,0,0,29,3,3,0,0,0,0,23,0,0,0,0,0,0,0,0,'Far Watch Caravan Kodo - On just summoned - Follow its lead kodo');
