-- Burning Steppes, Assault on Dreadmaul Rock 28320 (A) / 28454 (H): the war council cutscene on accept and the Obsidian-Cloaked
-- Dragon (data side of zone_burning_steppes_assault.cpp, scope E event brief E1).
-- Before: taking the quest gave the Horn of the Callers and nothing else (no start spell; the AODR Event Camera 48373 had VehicleId 0,
-- so no summon of it could seat anyone; no lines, no actor positions: 89916/89919/89921/89977/90081 are DEST_DB spells without a
-- spell_target_position row, which land on the caster). The horn's dragon 48434 flew with Fiery Breath on its bar (Legion's own
-- vehicle 1327, spell1 90067, creature_template_movement Flight 2, kept), but the breath hit every enemy in 15 yd, nothing kept the
-- rider in the battle area and getting off in the air dropped him 100 yd.
-- Sourced: the start spell 89947 (summons 48373 + PHASE 341, 7.3.5 DB2); vehicle 1324 for the camera (Vehicle DB2: seats 9099 / 9103,
-- the AODR camera modes 120 / 119; Legion and TDB have 0, MoP 1324); the actors' spots (TDB 4.4.2 and 12.1 spell_target_position of
-- 89916 / 89919 / 89921 / 89977 / 90081; orientations from MoP); the lines (broadcast texts 48535-48546, 48548-48550, 48653, 48656,
-- 48658, all in hotfixes_legion.broadcast_text; speakers and order: wiki notes and comments 2011-02-09 [+22], 2011-01-08 [+37]; 48545
-- is Demonic, LanguageID 8); Fiery Breath only on Blackrock Invaders (DBC tooltip "to all Blackrock Invaders in a 15 yard radius").
-- Ours: SourceSpellID as the mechanism (no TDB has one on these quests); 93898 / 93900 spots 3-4 yd in front of Colonel Troteman /
-- Eitrigg (no source has them; MoP's rows, kept by MoP's user test); the text types and emotes. The lines are sent to the scene's player
-- only by the script (TalkToPlayer, zone_hillsbrad_scene.h): Legion's creature_text has no personal range.

UPDATE `quest_template_addon` SET `SourceSpellID`=89947 WHERE `ID` IN (28320,28454);

UPDATE `creature_template` SET `VehicleId`=1324, `ScriptName`='npc_bs_aodr_camera' WHERE `entry`=48373;
UPDATE `creature_template` SET `ScriptName`='npc_bs_aodr_actor' WHERE `entry` IN (48370,48371,48372,48409);
-- The dragon's level: TDB 4.4.2 55 (Legion 1; a vehicle summon keeps its template level, TempSummon::InitStats takes the
-- owner's level only for triggers): the breath's caster level
UPDATE `creature_template` SET `ScriptName`='npc_bs_obsidian_cloaked_dragon', `minlevel`=55, `maxlevel`=55 WHERE `entry`=48434;
-- Its second seat stays empty (MoP's user ruling Q3): UWOW's two spellclick rows let any player board a rider's dragon, and
-- seat 9107 has no CAN_ENTER_OR_EXIT, so that passenger was trapped and dropped from the air when the owner's Minion despawned.
-- No TDB (4.4.2, 12.1) has them; the owner is seated by the summon spells (90069, 90079), not by a click.
DELETE FROM `npc_spellclick_spells` WHERE `npc_entry`=48434 AND `spell_id` IN (46598,52196);

DELETE FROM `spell_target_position` WHERE `id` IN (89916,89919,89921,89977,90081,93898,93900);
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(89916,0,-7939.7,-2561.91,221.497,2.01233),
(89919,0,-7928.45,-2554.93,222.717,3.44961),
(89921,0,-7942.4,-2561.74,221.099,1.55287),
(89977,0,-7956.91,-2442.87,129.61,4.82168),
(90081,0,-8030.47,-2471.34,240.559,5.4514),
(93898,0,-8393.3,-2784.0,194.9,3.73),
(93900,0,-7503.4,-2187.0,165.6,5.87);

DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=13 AND `SourceEntry`=90068;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(13,1,90068,0,0,31,0,3,48432,0,0,0,'','Fiery Breath (Obsidian-Cloaked Dragon) - only Blackrock Invaders 48432');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (93901,90068) AND `ScriptName` IN ('spell_bs_aodr_teleport_back_master','spell_bs_aodr_fiery_breath');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(93901,'spell_bs_aodr_teleport_back_master'),
(90068,'spell_bs_aodr_fiery_breath');

DELETE FROM `creature_text` WHERE `CreatureID` IN (48370,48371,48372,48373,48434);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48370,0,0,'We are nearly prepared to start this battle, brothers.  Thorg''izog, what is the matter?  Why are you covering your butt like that?',12,0,100,6,0,0,48535,0,0,0,'High Warlock Xi''lun - AODR council 1'),
(48370,1,0,'Can you still lead your troops?  Do you need to promote one of your sergeants?',12,0,100,6,0,0,48537,0,0,0,'High Warlock Xi''lun - AODR council 3'),
(48370,2,0,'I see.  Well, do the best you can.  And Neeralak, why are you all black and smoky?',12,0,100,6,0,0,48539,0,0,0,'High Warlock Xi''lun - AODR council 5'),
(48370,3,0,'Delivered?  Woke up?  What are you even talking about?  Were you attacked by flamekin?',12,0,100,6,0,0,48541,0,0,0,'High Warlock Xi''lun - AODR council 7'),
(48370,4,0,'You''re both failures.  But it doesn''t matter: with a pit lord on our side, we won''t need foot soldiers OR dragons.  Behold!',12,0,100,5,0,0,48544,0,0,0,'High Warlock Xi''lun - AODR council 10, Behold'),
(48370,5,0,'One, two, three, four, I declare a thumb war!',12,8,100,0,0,0,48545,0,0,0,'High Warlock Xi''lun - AODR ritual (Demonic; channel state by script)'),
(48370,6,0,'And now to quickly use the Orb of Domination, before the pit lord turns on us.',12,0,100,0,0,0,48546,0,0,0,'High Warlock Xi''lun - AODR the orb (cast emote by script)'),
(48371,0,0,'Those imps you had delivered... they woke up and started shooting fireballs at everybody!  It was chaos!',12,0,100,5,0,0,48540,0,0,0,'Dragon-Lord Neeralak - AODR council 6'),
(48371,1,0,'Imps, flamekin, whatever!  I don''t know warlock crap.  Demons all look the same to me!',12,0,100,1,0,0,48542,0,0,0,'Dragon-Lord Neeralak - AODR council 8'),
(48371,2,0,'Besides, I''ve been busy dealing with other issues.  Dozens of my dragons died when those two enemies swept through the front lines.',12,0,100,1,0,0,48543,0,0,0,'Dragon-Lord Neeralak - AODR council 9'),
(48371,3,0,'I never called any dragons...',12,0,100,1,0,0,48550,0,0,0,'Dragon-Lord Neeralak - AODR after the dragon reveal'),
(48372,0,0,'WHAT?  No reason... it''s just... something is very wrong with my stomach.  I think it''s something I ate.',12,0,100,5,0,0,48536,0,0,0,'General Thorg''izog - AODR council 2'),
(48372,1,0,'Timan fell from the Pillar of Ash.  Othana was eaten by wolves.  Gorlop fell in lava.  And most of my sergeants were killed in a freak cudgelling accident.',12,0,100,1,0,0,48538,0,0,0,'General Thorg''izog - AODR council 4'),
(48372,2,0,'The pit lord''s loose!  We''re doomed!  Retreat!',12,0,100,0,0,0,48548,0,0,0,'General Thorg''izog - AODR retreat (exclamation by script)'),
(48372,3,0,'Quickly, everyone run toward those dragons!  All troops, towards the dragons!  The dragons will save us!',12,0,100,5,0,0,48549,0,0,0,'General Thorg''izog - AODR after the dragon reveal'),
(48373,0,0,'Meanwhile, atop Dreadmaul Rock...',41,0,100,0,0,0,48658,0,0,0,'AODR Event Camera - cutscene start'),
(48434,0,0,'The Blackrock forces are panicking!  Strike at them now!',41,0,100,0,0,0,48656,0,0,0,'Obsidian-Cloaked Dragon - after the AODR cutscene'),
(48434,1,0,'Return to Dreadmaul Rock, or you will be dropped!',42,0,100,0,0,0,48653,0,0,0,'Obsidian-Cloaked Dragon - leash, outside the battle area');
