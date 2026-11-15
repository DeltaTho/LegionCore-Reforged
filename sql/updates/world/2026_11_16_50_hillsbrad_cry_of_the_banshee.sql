-- Hillsbrad Foothills: Cry of the Banshee can be completed. The Banshee Mirror on a weakened SI:7 agent counts it at once, holds it
-- in the Banshee's gaze, and the Banshee it calls lifts the agent and flies off with it towards Tarren Mill. Each agent counts once.
-- Goes with npc_hillsbrad_banshee, npc_hillsbrad_si7_agent and spell_hillsbrad_carried_by_banshee (zone_hillsbrad_headland.cpp).
--
-- Legion before this file: the Banshee's only SmartAI row (credit to every player within 25 yd, 1-2 s after she appears) never ran
-- (48752 has no AIName: a creature without it ignores its rows), so Cry of the Banshee gave no credit and Melisara's whole chain
-- (Decimation, Infiltration, Domination) stopped there; the Banshee had no lines and no vehicle.
-- Replaces Legion's smart_scripts 48752 id 0 (that credit, which never ran): the credit now comes from the agent the mirror hit, for
-- the caster and their group (as MoP's SmartAI credit), once per agent. The agents keep Legion's generic AI (their script derives
-- from AggressorAI, so their creature_template_spell abilities stay) and get no SmartAI rows.
-- Sourced: Gaze of the Banshee 90903, Carried by Banshee 90874/90873, Call of the Banshee 90976/90871 (7.3.5 DB2 = 5.4.8), the lines
-- (broadcast 48962-48965 and the hint 48975, frFR in hotfixes_legion; wiki and a Wowhead comment on 48752), credit "as soon as the
-- cast gets off" and the agent carried off while ranged players can still kill and loot it (Wowhead comments on 28538). Ours:
-- VehicleId 1348 (no source gives her one; MoP 5.4.8 659c720c), the hint's trigger, and that the mirror works once on each agent.
UPDATE `creature_template` SET `VehicleId`=1348,`AIName`='',`ScriptName`='npc_hillsbrad_banshee' WHERE `entry`=48752;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48752 AND `source_type`=0 AND `id`=0;

DELETE FROM `creature_text` WHERE `CreatureID`=48752;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48752,0,0,'You are mine!',12,0,100,0,0,0,48962,0,0,0,'Banshee - Cry of the Banshee'),
(48752,0,1,'The Banshee Queen has plans for you, human.',12,0,100,0,0,0,48963,0,0,0,'Banshee - Cry of the Banshee'),
(48752,0,2,'Nowhere to run!',12,0,100,0,0,0,48964,0,0,0,'Banshee - Cry of the Banshee'),
(48752,0,3,'Death is only the beginning.',12,0,100,0,0,0,48965,0,0,0,'Banshee - Cry of the Banshee');

UPDATE `creature_template` SET `ScriptName`='npc_hillsbrad_si7_agent' WHERE `entry` IN (48741,48742);

DELETE FROM `creature_text` WHERE `CreatureID` IN (48741,48742) AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48741,0,0,'Call in a Banshee with the Banshee Mirror!',42,0,100,0,0,0,48975,0,0,0,'SI:7 Operative - Cry of the Banshee hint'),
(48742,0,0,'Call in a Banshee with the Banshee Mirror!',42,0,100,0,0,0,48975,0,0,0,'SI:7 Assassin - Cry of the Banshee hint');

-- The mirror only on an agent not already held (Gaze of the Banshee): one credit per agent.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry`=90976;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,90976,0,0,31,1,3,48741,0,0,0,'','Call of the Banshee - SI:7 Operative'),
(17,0,90976,0,0,1,1,90903,0,0,1,0,'','Call of the Banshee - not already held by the gaze'),
(17,0,90976,0,1,31,1,3,48742,0,0,0,'','Call of the Banshee - SI:7 Assassin'),
(17,0,90976,0,1,1,1,90903,0,0,1,0,'','Call of the Banshee - not already held by the gaze');

DELETE FROM `spell_script_names` WHERE `spell_id`=90874 AND `ScriptName`='spell_hillsbrad_carried_by_banshee';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (90874,'spell_hillsbrad_carried_by_banshee');
