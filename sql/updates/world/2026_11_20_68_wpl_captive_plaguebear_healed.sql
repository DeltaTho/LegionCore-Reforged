-- Western Plaguelands, Zen'Kiki and the Cultists (26955): the Captive Plaguebear Zen'Kiki heals turns into a Shaggy Brown Bear, and
-- its coat turns plagued again before it goes.
--  * Kept from Legion: a Cultist Cage opened (GO state 2) sets data on the Captive Plaguebear within 5 yd (it walks 5 yd out and
--    despawns after 7 s) and on every Zen'Kiki 44904 within 10 yd, who casts Rejuvenation 12160 on the nearest Captive Plaguebear
--    and gives his owner the credit (44904 ids 1-2, the cages' ids 0-1).
--  * Legion faults (fixed in npc_wpl_zenkiki_escort::SetData, C++): that Rejuvenation never lands (a player's minion is
--    PvP-attackable, Unit::SetMinion, and may assist a creature only with the CAN_ASSIST type flags, Unit::_IsValidAssistTarget;
--    44902 has TypeFlags 0); and a door reaches its SmartAI twice per opening (GameObject::UseDoorOrButton) and a closed empty cage
--    can be opened again, so two openings of one cage completed the quest. Now each living bear counts once per Zen'Kiki, the bear
--    takes the Rejuvenation on itself in Zen'Kiki's name, and the script sets data 1 = 1 on it.
--  * Sourced: Wowhead (26955, 2011-06-03 [+10]): "The bear transforms into a Shaggy Brown Bear and you witness the bear's coat turn
--    ... into a nice unblemished, beautiful light brown coat... which then proceeds to revert back to the nasty-looking hide when the
--    bear despawns". Legion's bear kept its Dark Plague 86180 and its model.
--  * Ours: the heal (data 1 = 1 from the script) gives it Shaggy Brown Bear 44903's model and takes Dark Plague off; 4 s later the plagued model
--    is back, before Legion's 7 s despawn. The respawn brings back the aura (template addon) and model.
-- Ported-From: MoP 5.4.8 c7061be6 (Scripts/WesternPlaguelands: Let Zen'Kiki heal the Captive Plaguebears in Zen'Kiki and the Cultists)
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44902 AND `source_type` = 0 AND `id` BETWEEN 2 AND 5;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44902,0,2,3,'',38,0,100,0,1,1,0,0,0,3,44903,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captive Plaguebear - On Data 1 = 1 (healed by Zen''Kiki, npc_wpl_zenkiki_escort) - Morph to Shaggy Brown Bear'),
(44902,0,3,4,'',61,0,100,0,0,0,0,0,0,28,86180,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captive Plaguebear - Linked - Remove Dark Plague'),
(44902,0,4,0,'',61,0,100,0,0,0,0,0,0,67,1,4000,4000,0,0,100,1,0,0,0,0,0,0,0,0,'Captive Plaguebear - Linked - Create Timed Event 1 (4 s)'),
(44902,0,5,0,'',59,0,100,0,1,0,0,0,0,3,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Captive Plaguebear - On Timed Event 1 - Demorph (plagued coat back)');
