-- Azshara, Shattered Strand: Halo Drops (24436). The Sanctified Flaregun works only at a downed Wounded Soldier: a priest
-- floats down beside him, raises him, the flare's user (and group) get the credit, and the soldier runs off.
-- Legion adaptation of MoP (ledger row 132), dossier B4 row 7. Needs the C++ of the same commit (zone_azshara.cpp:
-- npc_azshara_airborne_priest, spell_azshara_summon_airborne_priest).
-- UWOW's version: the priest appeared on the ground at the player's selected unit or the nearest object, cast the
-- player spell 35599 at the nearest unit, told the soldier, and the soldier credited every player within 10 yd and
-- vanished at once; one of the priest's five lines was the text "Airborne Priest".

-- 1. Where he lands and whom he raises: a Wounded Soldier that is still down (Legion and TDB 12.1 use 29266
--    Permanent Feign Death, MoP 114371). With a condition Legion fails the flare by itself when no such soldier is
--    in range: MoP's CheckCast is not needed. The spell script only lifts the summon point 20 yd so that he drops in.
DELETE FROM `spell_script_names` WHERE `spell_id` = 69624;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (69624,'spell_azshara_summon_airborne_priest');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` IN (69624, 69640);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,3,69624,0,0,31,0,3,36922,0,0,0,'','Summon Airborne Priest lands at a Wounded Soldier'),
(13,3,69624,0,0,1,0,29266,0,0,0,0,'','Summon Airborne Priest: the soldier is still down (Permanent Feign Death)'),
(13,1,69640,0,0,31,0,3,36922,0,0,0,'','Resurrection targets a Wounded Soldier'),
(13,1,69640,0,0,1,0,29266,0,0,0,0,'','Resurrection: the soldier is still down (Permanent Feign Death)');

-- 2. The soldier: Resurrection 69640 takes the feign death off (its AuraScript clears the dead look; the template's
--    flag 0x20000000 is cleared here and set again at respawn, runtime flags survive a respawn in this core), tells
--    the priest that raised it, and leaves after 5 s. The priest credits his summoner.
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36922;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36922 AND `source_type` = 0;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(36922,0,0,1,8,0,100,0,69640,0,0,0,28,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wounded Soldier - On Spellhit Resurrection - Remove Permanent Feign Death'),
(36922,0,1,2,61,0,100,0,0,0,0,0,19,536870912,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wounded Soldier - Linked - Remove the feign death unit flag'),
(36922,0,2,3,61,0,100,0,0,0,0,0,45,1,1,0,0,0,0,7,0,0,0,0,0,0,0,'Wounded Soldier - Linked - Set Data 1 1 on the priest that raised it (credits its summoner)'),
(36922,0,3,0,61,0,100,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wounded Soldier - Linked - Despawn after 5 s'),
(36922,0,4,0,11,0,100,0,0,0,0,0,18,536870912,0,0,0,0,0,1,0,0,0,0,0,0,0,'Wounded Soldier - On Respawn - Set the feign death unit flag again');

-- 3. The priest: C++. Faction 2159 as TDB 12.1 and MoP (Legion had 35).
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_azshara_airborne_priest', `faction` = 2159 WHERE `entry` = 36937;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 36937 AND `source_type` = 0;
DELETE FROM `creature_text` WHERE `CreatureID` = 36937;
-- the old French copy of line 0/0 was the creature's name ("Pretre aeroporte"); the new lines carry broadcast texts, whose locales win
DELETE FROM `creature_text_locale` WHERE `CreatureID` = 36937 AND `GroupID` = 0 AND `ID` = 0 AND `Locale` = 'frFR';
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`comment`) VALUES
(36937,0,0,'Your salvation has arrived... and it''s affordably priced!',12,0,100,0,0,0,36793,'Airborne Priest - landing'),
(36937,0,1,'Have I got a heal for you!',12,0,100,0,0,0,36796,'Airborne Priest - landing'),
(36937,0,2,'I''ve got the best heals, anywhere!',12,0,100,0,0,0,36797,'Airborne Priest - landing'),
(36937,0,3,'Health from above!',12,0,100,0,0,0,36798,'Airborne Priest - landing'),
(36937,0,4,'I love the smell of salvation in the morning.',12,0,100,0,0,0,36799,'Airborne Priest - landing'),
(36937,0,5,'I''ve got what you need!',12,0,100,0,0,0,36800,'Airborne Priest - landing'),
(36937,0,6,'Light is money, friend.',12,0,100,0,0,0,36801,'Airborne Priest - landing'),
(36937,0,7,'Rez incoming!',12,0,100,0,0,0,36802,'Airborne Priest - landing'),
(36937,1,0,'I''ll take my fee out of your paycheck.',12,0,100,0,0,0,36794,'Airborne Priest - after the revive'),
(36937,1,1,'Back to work!',12,0,100,0,0,0,36805,'Airborne Priest - after the revive'),
(36937,1,2,'You didn''t even make it 20 more feet that time.',12,0,100,0,0,0,36809,'Airborne Priest - after the revive'),
(36937,1,3,'No more lying down on the job.',12,0,100,0,0,0,36803,'Airborne Priest - after the revive'),
(36937,1,4,'Not getting out of your debts that easy.',12,0,100,0,0,0,36804,'Airborne Priest - after the revive'),
(36937,1,5,'Walk it off.',12,0,100,0,0,0,36806,'Airborne Priest - after the revive'),
(36937,1,6,'That''s 3 for you, buddy. One more and my fee goes up.',12,0,100,0,0,0,36807,'Airborne Priest - after the revive'),
(36937,1,7,'I''m charging you for hazard pay on this one, pal.',12,0,100,0,0,0,36808,'Airborne Priest - after the revive');

-- quest-checks T4: both TDB dumps have the gendered text
UPDATE `quest_offer_reward` SET `RewardText` = 'Fine job there, $G bud:gal;. We''ll have this beach cleaned up in no time.' WHERE `ID` = 24436;
