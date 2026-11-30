-- Mulgore, Bloodhoof Village: Krang Stonehoof's sparring show. Every 13-15 minutes Krang calls Hulfnar Stonetotem and Thontek
-- Rumblehoof out, the seated Novice Warriors stand and cheer, the two spar with War Stomps until one surrenders at 15 %, both
-- bow to each other and to Krang, walk back and the novices sit down again. Data part; the show is played by
-- npc_krang_stonehoof / npc_krang_sparring_partner in src/server/scripts/Kalimdor/Zones/zone_mulgore.cpp (event brief D-E1).
-- Legion today: none of it. Krang 3063 has no AI; Hulfnar 10599 (faction 104) and Thontek 10600 (faction 1606) have AIName ''
-- over one SmartAI row each (War Stomp in combat, never run) and stand on their TDB spots; the eight Novice Warriors 10721
-- stand; no creature_text for any of them.
-- Sourced: TDB 4.4.2 and TDB 12.1 (identical): templates 3063 / 10599 / 10600 faction 104 and unit_flags 512 (IMMUNE_TO_NPC),
-- 10599 / 10600 flags_extra 0x40000042 (civilian, no xp, knockback immunity: Legion reads 0x40000000,
-- SpellEffects.cpp:6918), Novice Warrior template addon StandState 1; creature_text 3063 groups 0-8, 10599 groups 0-1, 10600
-- group 0, language 3 Taurahe as the broadcast texts (BroadcastText 5966-5968, 6005-6100, all in hotfixes_legion.broadcast_text), moved to groups 10+ as MoP.
-- Not copied from MoP: its flags_extra 0x00200000 (NO_KNOCK_BACK in LoA, NO_PLAYER_DAMAGE_REQ in Legion).
-- Replaces Legion rows: smart_scripts 10599/0/0 and 10600/0/0 (War Stomp: dead under AIName '', the script casts it);
-- creature_template 10600 faction 1606 -> 104 (the script sets 1607 on Hulfnar and 1606 on Thontek for the fight only: the
-- TDB's 1606 on both makes them friends in Legion, same faction template), unit_flags 0 -> 512 and
-- flags_extra 2 -> 0x40000042 (unit_flags also on 3063), AIName/ScriptName on all three; creature_template_addon
-- 10721 bytes1 0 -> 1 (sit).
UPDATE `creature_template` SET `unit_flags`=512, `AIName`='', `ScriptName`='npc_krang_stonehoof' WHERE `entry`=3063;
UPDATE `creature_template` SET `faction`=104, `unit_flags`=512, `flags_extra`=1073741890, `AIName`='',
  `ScriptName`='npc_krang_sparring_partner' WHERE `entry` IN (10599,10600);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (10599,10600) AND `source_type`=0;

-- Novice Warrior: seated until Krang calls them up (bytes1 low byte = stand state 1)
UPDATE `creature_template_addon` SET `bytes1`=1 WHERE `entry`=10721;

DELETE FROM `creature_text` WHERE `CreatureID` IN (3063,10599,10600) AND `GroupID` BETWEEN 10 AND 18;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(3063,10,0,'Hulfnar!  Thontek!  Stand and address me.',12,3,100,1,0,0,6005,0,0,0,'Krang Stonehoof - sparring show start'),
(3063,11,0,'I want you both to demonstrate the techniques I have taught you for the benefit of the younger students here.  Ready...  begin!',12,3,100,1,0,0,6020,0,0,0,'Krang Stonehoof - sparring show'),
(3063,12,0,'Enough talk you two!  Commence fighting!',12,3,100,22,0,0,6025,0,0,0,'Krang Stonehoof - sparring show fight'),
(3063,13,0,'Now that''s a War Stomp!  Good job!',12,3,100,21,0,0,6072,0,0,0,'Krang Stonehoof - War Stomp praise'),
(3063,13,1,'That''s how it''s done class!  You better be paying attention!',12,3,100,21,0,0,6073,0,0,0,'Krang Stonehoof - War Stomp praise'),
(3063,13,2,'Now that''s putting your hoof down!',12,3,100,21,0,0,6074,0,0,0,'Krang Stonehoof - War Stomp praise'),
(3063,14,0,'Ish nu!  That''s enough!',12,3,100,1,0,0,6091,0,0,0,'Krang Stonehoof - sparring show surrender'),
(3063,15,0,'Well Done!',12,3,100,1,0,6575,6038,0,0,0,'Krang Stonehoof - sparring show end'),
(3063,16,0,'Good, good.  Now bow to each other.',12,3,100,1,0,0,6098,0,0,0,'Krang Stonehoof - sparring show end'),
(3063,17,0,'Now bow to me.',12,3,100,1,0,0,6099,0,0,0,'Krang Stonehoof - sparring show end'),
(3063,18,0,'Good job you two.  Now go have a seat.',12,3,100,1,0,0,6100,0,0,0,'Krang Stonehoof - sparring show end'),
(10599,10,0,'Start running!',12,3,100,25,0,6280,5966,0,0,0,'Hulfnar Stonetotem - sparring show taunt'),
(10599,11,0,'Bring it on!',12,3,100,22,0,6281,5967,0,0,0,'Hulfnar Stonetotem - sparring show taunt'),
(10600,10,0,'Do not push me, or I will impale you on my horns!',12,3,100,22,0,6277,5968,0,0,0,'Thontek Rumblehoof - sparring show taunt');
