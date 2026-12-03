-- The Lost Isles, 14238 Infrared = Infradead: Kilag at the Wild Overlook finds you another Orc Scout.
-- Option "Kilag, I... uh, somehow... er, lost my scout." while the quest is in the log (incomplete), reply "You two be more
-- careful! There are only so many of us!"; picking it removes the scout aura 68338 and casts 68344 (retail's accept spell:
-- force-casts 68338, whose effect 1 makes the player cast 68336, which summons the Orc Scout 36100).
-- The aura now stays until the hand-in (spell_area 68338 also while complete), not only until the tenth assassin.
-- Taking the old scout away when 68338 goes (lost-scout option, hand-in, abandon) is event brief E1's AuraScript on 68338
-- (section C-L2a); without it the old scout stays beside the new one. Legion has no handler for 68337 "Despawn Orc Scout"
-- (SCRIPT_EFFECT, triggered by the reward spell 68345): no spell_script_names / spell_scripts row.
-- Sourced: wiki Infrared = Infradead ("If something happens to your Orc Scout, return to Kilag"), BroadcastText 36148 /
-- 36149 (npc_text 14868, Legion's), retail spell names 68346 "New Orc Scout from Gossip" / 68345 "Quest Complete".
-- Ours: the condition (quest incomplete) and the SmartAI pair doing it.
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10708 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(10708,0,0,'Kilag, I... uh, somehow... er, lost my scout.',36148,10711,0,0,0,'',0,0);
DELETE FROM `gossip_menu` WHERE `MenuID` = 10711 AND `TextID` = 14868;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (10711,14868);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 10708 AND `SourceEntry` = 0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 22 AND `SourceGroup` = 3 AND `SourceEntry` = 35917 AND `SourceId` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10708,0,0,0,9,0,14238,0,0,0,0,'','Kilag Gorefang - lost-scout option while Infrared = Infradead is in the log (incomplete)'),
(22,3,35917,0,0,9,0,14238,0,0,0,0,'','Kilag Gorefang - new scout only while Infrared = Infradead is in the log (incomplete)');

DELETE FROM `smart_scripts` WHERE `entryorguid` = 35917 AND `source_type` = 0 AND `id` IN (2,3);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35917,0,2,3,'',62,0,100,0,10708,0,0,0,0,28,68338,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kilag Gorefang - On Gossip Option 0 (lost my scout) - Remove Orc Scout (68338) from the player'),
(35917,0,3,0,'',61,0,100,0,0,0,0,0,0,11,68344,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kilag Gorefang - Linked - Cast Infrared = Infradead: Quest Accept (a new Orc Scout) on the player');

UPDATE `spell_area` SET `quest_start_status` = 10 WHERE `spell` = 68338 AND `area` = 4720 AND `quest_start` = 14238 AND `quest_start_status` = 8;
