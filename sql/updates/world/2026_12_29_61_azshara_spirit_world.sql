-- Azshara: Wasn't It Obvious? 14389 / Easy is Boring 14390 / Turning the Tables 14391 - the fall from Ambitious Reach ends
-- in the spirit world, where Anara and the Spirit of Azuregos wait.
-- Ships with the C++ in zone_azshara.cpp (spell_azshara_fall_to_death_portal, spell_azshara_fall_to_death_aura,
-- npc_azshara_dead_player, player_azshara_spirit_world): neither half works without the other.
-- Legion today (UWOW's stand-in): Anara and the Spirit stand in every phase (65535) with Ghost 9036 + Shroud of Death
-- 10848, i.e. seen by really dead players only; Anara is a spirit healer (menu 83); Ambitious Reach teleports in place;
-- the Spirit credits 14389 to any player within 50 yd, alive or dead.
-- The 7.3.5 data has the real mechanism (69814 -> 68744 -> 75404 -> 69812 Death?: phase mask 4 / phase 171, 94606).

-- 0. Ambitious Reach 196474: a spellcaster casting 69814 on its user, as both TDBs have it (4.4.2 and 12.1: type 22, Data0
--    69814, allowMounted 1). UWOW's row is a type 10 goober from a 5.1 cache (VerifiedBuild 16357) that locked itself
--    for 60 s after each use (GameObject::Use, GO_FLAG_IN_USE): the same hack S-B2a reverted on the portal stones.
UPDATE `gameobject_template` SET `type` = 22, `Data0` = 69814, `Data2` = 0, `Data3` = 1, `Data10` = 0 WHERE `entry` = 196474 AND `type` = 10;

-- 1. The fall: destination of 68744 (MoP's point: 6 yd from the sniffed Dead Player spot, inside areatrigger 5610).
DELETE FROM `spell_target_position` WHERE `id` = 68744;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(68744,1,3880.52,-4902.86,180.0,0.88);

-- 2. Who may use Ambitious Reach: the user casts 69814 on himself (spellcaster, step 0), so the conditions are on the caster.
--    14389 in the log, complete or rewarded, and 14391 not rewarded (MoP's rule; QUESTSTATE 47 does not exist in Legion).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceGroup` = 0 AND `SourceEntry` = 69814;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,69814,0,0,9,0,14389,0,0,0,0,'','Ambitious Reach - Wasn''t It Obvious? taken'),
(17,0,69814,0,0,8,0,14391,0,0,1,0,'','Ambitious Reach - Turning the Tables not rewarded'),
(17,0,69814,0,1,28,0,14389,0,0,0,0,'','Ambitious Reach - Wasn''t It Obvious? complete'),
(17,0,69814,0,1,8,0,14391,0,0,1,0,'','Ambitious Reach - Turning the Tables not rewarded'),
(17,0,69814,0,2,8,0,14389,0,0,0,0,'','Ambitious Reach - Wasn''t It Obvious? rewarded'),
(17,0,69814,0,2,8,0,14391,0,0,1,0,'','Ambitious Reach - Turning the Tables not rewarded');

-- 3. Spell scripts and the body.
DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_azshara_fall_to_death_portal','spell_azshara_fall_to_death_aura');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(68744,'spell_azshara_fall_to_death_portal'),
(75404,'spell_azshara_fall_to_death_aura');
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_dead_player' WHERE `entry` = 37053;

-- 5. Anara 37040 and the Spirit of Azuregos 36436 live in the spirit world: phase mask 4 and phase 171 (69812 misc A/B).
--    Removed: UWOW's Ghost + Shroud of Death (TDB 12.1 and 4.4.2: no auras) and Anara's spirit-healer flag and menu 83.
UPDATE `creature` SET `phaseMask` = 4, `PhaseId` = '171' WHERE `guid` = 250501 AND `id` = 36436;
UPDATE `creature` SET `phaseMask` = 4, `PhaseId` = '171' WHERE `guid` = 146771564 AND `id` = 37040;
UPDATE `creature_template_addon` SET `auras` = '49414' WHERE `entry` = 36436;   -- was '9036 10848'; 49414: step 9
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 37040;        -- was '9036 10848'
UPDATE `creature_template` SET `npcflag` = 1, `gossip_menu_id` = 10874, `AIName` = 'SmartAI' WHERE `entry` = 37040;   -- was 16385, 83, ''

-- 6. Anara's menu (retail id 10874, MoP's rows): greeting 36895, "Return me to life." for a player under Death?.
DELETE FROM `npc_text` WHERE `ID` = 15097;
INSERT INTO `npc_text` (`ID`,`Probability0`,`BroadcastTextID0`) VALUES (15097,1,36895);
DELETE FROM `gossip_menu` WHERE `MenuID` = 10874;
INSERT INTO `gossip_menu` (`MenuID`,`TextID`) VALUES (10874,15097);
DELETE FROM `gossip_menu_option` WHERE `MenuID` = 10874;
INSERT INTO `gossip_menu_option` (`MenuID`,`OptionID`,`OptionNpc`,`OptionText`,`OptionBroadcastTextID`,`ActionMenuID`,`ActionPoiID`,`BoxCoded`,`BoxMoney`,`BoxText`,`BoxBroadcastTextID`) VALUES
(10874,0,0,'Return me to life.',2547,0,0,0,0,'',0);
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (10874,36436);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,10874,0,0,0,1,0,69812,0,0,0,0,'','Anara - Return me to life: only under Death?'),
(15,36436,0,0,0,9,0,14390,0,0,0,0,'','Spirit of Azuregos - Kalecgos sent me: Easy is Boring taken');
DELETE FROM `smart_scripts` WHERE `entryorguid` = 37040 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(37040,0,0,1,62,0,100,0,10874,0,0,0,28,69812,0,0,0,0,0,7,0,0,0,0,0,0,0,'Anara - On Gossip Select - Remove Death? From Invoker'),
(37040,0,1,0,61,0,100,0,0,0,0,0,72,0,0,0,0,0,0,7,0,0,0,0,0,0,0,'Anara - Linked - Close Gossip');

-- 7. The Spirit's dialogue is Legion's own menu chain 36436 -> 36859 .. 36879 (kept). Its last page had probability 0,
--    and the ten follow-up options had no broadcast id (no locale): 36859 .. 36877, the odd ids between his replies.
UPDATE `npc_text` SET `Probability0` = 1 WHERE `ID` = 368790 AND `BroadcastTextID0` = 36878;
UPDATE `gossip_menu_option` SET `OptionBroadcastTextID` = `MenuID` WHERE `MenuID` IN (36859,36861,36863,36865,36867,36869,36871,36873,36875,36877) AND `OptionID` = 0 AND `OptionBroadcastTextID` = 0;

-- 8. 14389's objective as retail has it (TDB 12.1 quest_objectives 266011: type 10, object -1). The credit stays
--    Legion's 36436/0/0 (every 5 s, players within 50 yd): with the Spirit in mask 4 its search reaches only players
--    under Death? (the searcher goes by phase mask), where before it credited any living player who walked in.
DELETE FROM `quest_objectives` WHERE `ID` = 266011;
INSERT INTO `quest_objectives` (`ID`,`QuestID`,`Type`,`StorageIndex`,`ObjectID`,`Amount`) VALUES (266011,14389,10,0,-1,0);

-- 9. The Spirit leaves the spirit world once Turning the Tables is rewarded (MoP 2026_12_15_48, its own rule):
--    49414 (type 7) on the entry (step 5), See Quest Invis 1 in Bear's Head until then, only under Death? (aura_spell
--    69812: Legion's own 7.2 actors 115394 / 115835 by Joanna are hidden by 65050, type 7, and must stay hidden).
DELETE FROM `spell_area` WHERE `spell` = 68653 AND `area` = 1224;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(68653,1224,0,14391,69812,0,0,0,2,1,0,11);
