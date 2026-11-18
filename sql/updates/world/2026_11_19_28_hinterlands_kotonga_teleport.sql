-- Jintha'Alor (Horde): Kotonga at the camp below Jintha'Alor offers "Send me to Akil'darah at the middle terrace." and sends the
-- player up to the Totem of Akil'darah; the totem's "Akil'darah, return me to my allies." sends him back to Kotonga. Offered once
-- It's Ours Now, All That Skitters or Faces of Evil (the camp's first quests up the ruin, offered at once) or a later up-top quest
-- (Summit of Fate, Ongo'longo's Revenge, Venomous Secrets, Hunt the Keeper) is taken, complete or rewarded.
-- Legion before: Kotonga had gossip_menu_id 0 (Legion has menu 11649 / npc_text 16272 but nobody used it), neither menu had an
-- option, the totem had no AI and the Wings of Akil'darah spells (79486, 79496, 83482) no spell_target_position: no teleport.
-- Sourced: the option texts (broadcast 42500, 42498 in hotfixes_legion), Kotonga's menu 11649 (TDB creature_template_gossip) and
-- the totem's menu 11648 (its gameobject_template Data3), spells 79486/79496 (teleport to a DB destination; 7.3.5 effect 252
-- TELEPORT_L, handled by Spell::EffectTeleportUnits like 5); Wowhead comments (2010-2013): Kotonga "will port you to the top, to the
-- Totem of Akil'Darah", "the statue you arrive in front of", the totem ports you back, and Kotonga offers it from It's Ours Now on.
-- Ours (MoP c37c6b91): the arrival spots (4 yd in front of the totem facing out of its room; 4 yd in front of Kotonga facing him),
-- 79486 up / 79496 down (83482 unused), the gate, closing the window. Ours, Legion-only: All That Skitters and Faces of Evil in
-- the gate (no prerequisite, both played on the ruin; MoP's review D M2 asked for them, MoP kept the five).
-- No gossip_menu row for 11648: no text exists in any source,
-- so the totem shows the default greeting instead of MoP's "MISSING TEXT".
-- Translated for Legion: MoP's condition type 47 QUESTSTATE (taken|complete|rewarded) is Legion's TERRAIN_SWAP; here it is a
-- negated QUEST_NONE (14) per quest, one ElseGroup each (true for taken, complete, failed or rewarded). spell_target_position has
-- no effIndex. Conditions sit on both the options (source 15) and the SmartAI gossip-select rows (source 22, keys id+1 / entry /
-- source_type), so a crafted gossip-select packet can't skip the gate.
-- Overwrites Legion's creature_template 42624 gossip_menu_id (0 -> 11649) and AIName ('' -> SmartAI), gameobject_template 204002
-- AIName ('' -> SmartGameObjectAI); everything else is new (Legion had no rows for these keys).
DELETE FROM `spell_target_position` WHERE `id` IN (79486,79496);
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(79486,0,-261.94,-3827.28,238.45,3.0892),
(79496,0,-236.77,-4181.46,121.71,5.2884);

DELETE FROM `gossip_menu_option` WHERE `MenuID` IN (11648,11649) AND `OptionID`=0;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`,`VerifiedBuild`) VALUES
(11649,0,0,'Send me to Akil''darah at the middle terrace.',42500,0,0,0,0,'',0,0),
(11648,0,0,'Akil''darah, return me to my allies.',42498,0,0,0,0,'',0,0);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (11648,11649) AND `SourceEntry`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND ((`SourceEntry`=42624 AND `SourceId`=0) OR (`SourceEntry`=204002 AND `SourceId`=1));
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,11649,0,0,0,14,0,26308,0,0,1,0,'','Kotonga option: teleport once It''s Ours Now is taken, complete or rewarded'),
(15,11649,0,0,1,14,0,26363,0,0,1,0,'','Kotonga option: teleport once Summit of Fate is taken, complete or rewarded'),
(15,11649,0,0,2,14,0,26367,0,0,1,0,'','Kotonga option: teleport once Ongo''longo''s Revenge is taken, complete or rewarded'),
(15,11649,0,0,3,14,0,26368,0,0,1,0,'','Kotonga option: teleport once Venomous Secrets is taken, complete or rewarded'),
(15,11649,0,0,4,14,0,26369,0,0,1,0,'','Kotonga option: teleport once Hunt the Keeper is taken, complete or rewarded'),
(15,11649,0,0,5,14,0,26310,0,0,1,0,'','Kotonga option: teleport once All That Skitters is taken, complete or rewarded'),
(15,11649,0,0,6,14,0,26357,0,0,1,0,'','Kotonga option: teleport once Faces of Evil is taken, complete or rewarded'),
(15,11648,0,0,0,14,0,26308,0,0,1,0,'','Totem of Akil''darah option: teleport once It''s Ours Now is taken, complete or rewarded'),
(15,11648,0,0,1,14,0,26363,0,0,1,0,'','Totem of Akil''darah option: teleport once Summit of Fate is taken, complete or rewarded'),
(15,11648,0,0,2,14,0,26367,0,0,1,0,'','Totem of Akil''darah option: teleport once Ongo''longo''s Revenge is taken, complete or rewarded'),
(15,11648,0,0,3,14,0,26368,0,0,1,0,'','Totem of Akil''darah option: teleport once Venomous Secrets is taken, complete or rewarded'),
(15,11648,0,0,4,14,0,26369,0,0,1,0,'','Totem of Akil''darah option: teleport once Hunt the Keeper is taken, complete or rewarded'),
(15,11648,0,0,5,14,0,26310,0,0,1,0,'','Totem of Akil''darah option: teleport once All That Skitters is taken, complete or rewarded'),
(15,11648,0,0,6,14,0,26357,0,0,1,0,'','Totem of Akil''darah option: teleport once Faces of Evil is taken, complete or rewarded'),
(22,1,42624,0,0,14,0,26308,0,0,1,0,'','Kotonga SmartAI gossip select: teleport once It''s Ours Now is taken, complete or rewarded'),
(22,1,42624,0,1,14,0,26363,0,0,1,0,'','Kotonga SmartAI gossip select: teleport once Summit of Fate is taken, complete or rewarded'),
(22,1,42624,0,2,14,0,26367,0,0,1,0,'','Kotonga SmartAI gossip select: teleport once Ongo''longo''s Revenge is taken, complete or rewarded'),
(22,1,42624,0,3,14,0,26368,0,0,1,0,'','Kotonga SmartAI gossip select: teleport once Venomous Secrets is taken, complete or rewarded'),
(22,1,42624,0,4,14,0,26369,0,0,1,0,'','Kotonga SmartAI gossip select: teleport once Hunt the Keeper is taken, complete or rewarded'),
(22,1,42624,0,5,14,0,26310,0,0,1,0,'','Kotonga SmartAI gossip select: teleport once All That Skitters is taken, complete or rewarded'),
(22,1,42624,0,6,14,0,26357,0,0,1,0,'','Kotonga SmartAI gossip select: teleport once Faces of Evil is taken, complete or rewarded'),
(22,1,204002,1,0,14,0,26308,0,0,1,0,'','Totem of Akil''darah SmartAI gossip select: teleport once It''s Ours Now is taken, complete or rewarded'),
(22,1,204002,1,1,14,0,26363,0,0,1,0,'','Totem of Akil''darah SmartAI gossip select: teleport once Summit of Fate is taken, complete or rewarded'),
(22,1,204002,1,2,14,0,26367,0,0,1,0,'','Totem of Akil''darah SmartAI gossip select: teleport once Ongo''longo''s Revenge is taken, complete or rewarded'),
(22,1,204002,1,3,14,0,26368,0,0,1,0,'','Totem of Akil''darah SmartAI gossip select: teleport once Venomous Secrets is taken, complete or rewarded'),
(22,1,204002,1,4,14,0,26369,0,0,1,0,'','Totem of Akil''darah SmartAI gossip select: teleport once Hunt the Keeper is taken, complete or rewarded'),
(22,1,204002,1,5,14,0,26310,0,0,1,0,'','Totem of Akil''darah SmartAI gossip select: teleport once All That Skitters is taken, complete or rewarded'),
(22,1,204002,1,6,14,0,26357,0,0,1,0,'','Totem of Akil''darah SmartAI gossip select: teleport once Faces of Evil is taken, complete or rewarded');

UPDATE `creature_template` SET `gossip_menu_id`=11649, `AIName`='SmartAI', `ScriptName`='' WHERE `entry`=42624;
UPDATE `gameobject_template` SET `AIName`='SmartGameObjectAI', `ScriptName`='' WHERE `entry`=204002;

DELETE FROM `smart_scripts` WHERE `entryorguid`=42624 AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=204002 AND `source_type`=1;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(42624,0,0,1,'',62,0,100,0,11649,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kotonga - On Gossip Option 0 Selected - Close Gossip'),
(42624,0,1,0,'',61,0,100,0,0,0,0,0,0,85,79486,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kotonga - Linked - Invoker Cast Wings of Akil''darah (to the totem)'),
(204002,1,0,1,'',62,0,100,0,11648,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Totem of Akil''darah - On Gossip Option 0 Selected - Close Gossip'),
(204002,1,1,0,'',61,0,100,0,0,0,0,0,0,85,79496,2,0,0,0,0,7,0,0,0,0,0,0,0,0,'Totem of Akil''darah - Linked - Invoker Cast Wings of Akil''darah (back to Kotonga)');
