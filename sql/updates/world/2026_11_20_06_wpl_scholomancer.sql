-- Western Plaguelands, Scholomancer (26924 Horde / 27162 Alliance): at half health Darkmaster Gandling lifts the players fighting him
-- into a Shadow Prison ("Your life is forfeit."), Koltira and Thassarian come running ("For the Horde!" / "For the Alliance!") and
-- strike him, he leaves ("Enough of this. The Cult of the Damned doesn't need Andorhal..."), and the two death knights talk and swear
-- the player to silence before they teleport away. Thassarian and Koltira say "Gandling is strong, but do not worry..." when they give
-- the quest.
-- Legion before: Gandling 44323 had no AI (the generic AI cast Shadow Bolt 79932, Shadow Prison 86780 and Shadow Eruption 86845 from
-- creature_template_spell) and simply died; the kill credited both quests (objective 44323), so both were completable. A Koltira
-- (137902) and a Thassarian (137903) stood beside him from the start as full quest givers (npcflag 3 from the template), a second
-- copy of each faction's quest NPC. Thassarian's accept line (creature_text 44453 group 3, BroadcastText 45516) was never said (his
-- SmartAI has no accept row); Koltira had none. The Shadow Prison 46558 had VehicleId 0 (a vehicle summon with VehicleId 0 seats
-- nobody in Legion).
-- Sourced: Wowhead 27162 "When you get Gandling to about 50% hp, he will lift you in the air, and Koltira and Thassarian will come and
-- finish him off, after he teleports away, Koltira and Thassarian will have the following conversation" (the conversation quoted in
-- full; "After Gandling disappears, Thassarian whispered me"), 26924 "You do get help from Koltira Deathweaver"; BroadcastText
-- 45042-45056 hold the battle cries and the conversation in that order, 45044 / 45281 / 46677 Gandling's lines, 45516 the accept line
-- (hotfixes_legion.broadcast_text has them all); 7.3.5 DB2 86797 summons 46558 (15 s), 86826 Ride Vehicle, 86780 the stun (15 s),
-- Vehicle 1204 (the prison's, one seat); both TDBs have Koltira 328338 / Thassarian 328339 on the spots by Gandling (the scene's
-- end positions: Legion 137902 / 137903 are those rows). MoP 91afe209 + b9dc94ee.
-- Ours (as MoP): the scene's timings, heights and run-in spots, the laughs given to Koltira, credit at the moment of the prison, who
-- whispers whom (each side's commander), Koltira saying the accept line too. Kept from Legion: creature_text 44452 / 44453 group 0
-- (sniffed "For the Horde!" 143151 / "For the Alliance!" 146212, voiced 7.x lines, not this scene's silent 45043 / 45042) and 44453
-- group 3 (the accept line), Gandling's group 4 ("Your life is forfeit.", 46677, used by the scene).
-- Text groups taken here: 44452 1-8, 44453 1 and 4-10, 44323 5-6 (scope B: 44452 group 9 or above, 44453 group 11 or above). The
-- texts carry their BroadcastTextID: the frFR text comes from hotfixes_legion.broadcast_text_locale (all 18 present).
-- The prison hangs in the air: creature_template_movement Flight 1 (gravity off), or Creature::UpdateMovementFlags puts gravity
-- back on a creature without a flight row every update and the prison falls with its passenger.
-- Overwrites creature_template 44323 ScriptName '' -> 'npc_wpl_darkmaster_gandling', 46558 ScriptName '' -> 'npc_wpl_gandling_shadow_prison'
-- and VehicleId 0 -> 1204, 44452 AIName '' -> SmartAI. Removes creature 137902 (44452) and 137903 (44453) (no addon, formation,
-- pool, event or guid SmartAI rows). Inserts creature_text 44452 1-8, 44453 1 and 4-10, 44323 5-6, smart_scripts 44452 0 and
-- 44453 2 (44453 keeps its row 1), creature_template_movement 46558, spell_script_names 86780. Needs the C++ of the same commit.
DELETE FROM `creature` WHERE (`guid`,`id`) IN ((137902,44452),(137903,44453));
UPDATE `creature_template` SET `ScriptName` = 'npc_wpl_darkmaster_gandling' WHERE `entry` = 44323;
UPDATE `creature_template` SET `ScriptName` = 'npc_wpl_gandling_shadow_prison', `VehicleId` = 1204 WHERE `entry` = 46558;
DELETE FROM `creature_template_movement` WHERE `CreatureId` = 46558;
INSERT INTO `creature_template_movement` (`CreatureId`,`Ground`,`Swim`,`Flight`,`Rooted`,`Random`,`InteractionPauseTimer`) VALUES (46558,0,0,1,0,0,0);

DELETE FROM `creature_text` WHERE `CreatureID` = 44452 AND `GroupID` BETWEEN 1 AND 7;
DELETE FROM `creature_text` WHERE `CreatureID` = 44453 AND (`GroupID` = 1 OR `GroupID` BETWEEN 4 AND 10);
DELETE FROM `creature_text` WHERE `CreatureID` = 44323 AND `GroupID` BETWEEN 5 AND 6;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(44452,1,0,'For the Horde!',14,0,100,0,0,0,45043,0,0,0,'Koltira Deathweaver - Scholomancer, arriving at Gandling'),
(44452,2,0,'You heard correctly, Thassarian.  I wanted to give you a chance to kill me again.',12,0,100,0,0,0,45046,0,0,0,'Koltira Deathweaver - Scholomancer conversation'),
(44452,3,0,'%s laughs.',16,0,100,0,0,0,45047,0,0,0,'Koltira Deathweaver - Scholomancer conversation'),
(44452,4,0,'Yes, it may... but not today.  With the Scourge out of the way, I plan to pull my troops back and regroup.',12,0,100,0,0,0,45049,0,0,0,'Koltira Deathweaver - Scholomancer conversation'),
(44452,5,0,'Yes, I know.  And don''t think I''ll go easy on you.',12,0,100,0,0,0,45053,0,0,0,'Koltira Deathweaver - Scholomancer conversation'),
(44452,6,0,'%s laughs.',16,0,100,0,0,0,45054,0,0,0,'Koltira Deathweaver - Scholomancer conversation'),
(44452,7,0,'You are not to speak to ANYONE about the agreement that was made today, $n.  Consider this an order from your direct superior.',15,0,100,0,0,0,45056,0,0,0,'Koltira Deathweaver - Scholomancer, whispered to the Horde players'),
(44453,1,0,'For the Alliance!',14,0,100,0,0,0,45042,0,0,0,'Thassarian - Scholomancer, arriving at Gandling'),
(44453,4,0,'Koltira!  I had heard rumors that you were here in Lordaeron.',12,0,100,0,0,0,45045,0,0,0,'Thassarian - Scholomancer conversation'),
(44453,5,0,'It looks like it may have to come to that.',12,0,100,0,0,0,45048,0,0,0,'Thassarian - Scholomancer conversation'),
(44453,6,0,'I see.  Then I will do the same.',12,0,100,0,0,0,45050,0,0,0,'Thassarian - Scholomancer conversation'),
(44453,7,0,'But you must be aware, Koltira: we are brothers no longer.  You are a member of the Horde now, and I of the Alliance.',12,0,100,0,0,0,45051,0,0,0,'Thassarian - Scholomancer conversation'),
(44453,8,0,'Eventually, we will fight this battle for Andorhal, and only one of us can walk off of this battlefield victorious.',12,0,100,0,0,0,45052,0,0,0,'Thassarian - Scholomancer conversation'),
(44453,9,0,'Very well.  I look forward to it.',12,0,100,0,0,0,45055,0,0,0,'Thassarian - Scholomancer conversation'),
(44453,10,0,'You are not to speak to ANYONE about the agreement that was made today, $n.  Consider this an order from your direct superior.',15,0,100,0,0,0,45056,0,0,0,'Thassarian - Scholomancer, whispered to the Alliance players'),
(44323,5,0,'Prepare to die, $r!',12,0,100,0,0,0,45281,0,0,0,'Darkmaster Gandling - Scholomancer, aggro'),
(44323,6,0,'Enough of this.  The Cult of the Damned doesn''t need Andorhal.  This worthless city is yours to fight over.',12,0,100,5,0,0,45044,0,0,0,'Darkmaster Gandling - Scholomancer, leaving');

-- The accept line: Thassarian's sniffed group 3, and the same line for Koltira (ours)
DELETE FROM `creature_text` WHERE `CreatureID` = 44452 AND `GroupID` = 8;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(44452,8,0,'Gandling is strong, but do not worry.  I will join you shortly after you begin to fight him.',12,0,100,396,0,0,45516,0,0,0,'Koltira Deathweaver - Scholomancer accepted');
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 44452 AND `ScriptName` = '';
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44452 AND `source_type` = 0 AND `id` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 44453 AND `source_type` = 0 AND `id` = 2;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(44452,0,0,0,19,0,100,0,26924,0,0,0,0,1,8,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Koltira Deathweaver - On Scholomancer accepted - Say the promise'),
(44453,0,2,0,19,0,100,0,27162,0,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Thassarian - On Scholomancer accepted - Say the promise');

DELETE FROM `spell_script_names` WHERE `spell_id` = 86780 AND `ScriptName` = 'spell_wpl_gandling_shadow_prison';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (86780,'spell_wpl_gandling_shadow_prison');
