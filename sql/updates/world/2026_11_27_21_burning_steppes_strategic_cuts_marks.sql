-- Burning Steppes, Strategic Cuts 28246 / 28434: the three marks of the Razor-Sharp Scorpid Barb 89447 get their death scenes, and
-- are Blackrock again.
--
-- Before: a barb hit gave the credit, one yell and an instant death (smart_scripts 9176 / 48099 / 48100 ids 0-2: Gorlop anywhere on
-- his 7 yd wander, Othana and Timan where they stand); the marks were faction 35 (friendly to everyone, gossip + quest-giver flags
-- with nothing behind them), so an undisguised player could not kill them for the credit, and Timan cast none of his spells
-- (SmartAI with no combat rows; his creature_template_spell list is ignored under SmartAI).
-- Now (C++ zone_burning_steppes_hovel.cpp: npc_burning_steppes_voodooist_timan / _worgmistress_othana / _gorlop and the barb's
-- spell_burning_steppes_scorpid_barb; event brief in the B dossier, section 3): Timan yells "OW, MON!", hexes the stabber, yells
-- "HEX YOU! HEX YOU! HEX YOU!" and falls off the Pillar of Ash; Othana berates her worgs out of combat, is paralysed by the barb
-- and eaten by them (three lines); Gorlop runs between the two lava pools ("This lava hot." / "Gorlop wonder if other lava
-- hot?"), the barb works on him only at a pool ("Invalid target" otherwise), he yells and jumps into the lava. Credit for the
-- stabber and his group (wiki 28246 notes; 28434 [+9], [+7]; 48100 [+8]; 48099 [+11]; 9176 2011-02-06 [+19], reply [+5]).
-- Faction 40 (Blackrock: friendly in the disguise, hostile without) and npcflag 0 for all three: both TDBs say faction 40;
-- Gorlop's TDB quest-giver flag is the sniff of the Strategic Cuts push (no quest starts from him), so 0 (ours).
-- Removed: the nine smart_scripts rows above (the C++ gives the same credit and the same yells, plus the scenes). Kept: Legion's
-- creature_text groups 1 (48330 / 48327 / 48328) and the barb's source-13 target conditions (the three entries).
-- Gorlop's spawn (Legion's only one, guid 95020 at the TDB west pool; matched by entry and position) stops wandering: the script
-- walks him between the pools.
-- Ships with the C++ commit (the ScriptNames), never before it.
-- Ported-From: MoP 5.4.8 b099f035.

DELETE FROM `smart_scripts` WHERE `entryorguid` IN (9176,48099,48100) AND `source_type`=0 AND `id` IN (0,1,2);
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_burning_steppes_voodooist_timan', `faction`=40, `npcflag`=0 WHERE `entry`=48100;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_burning_steppes_worgmistress_othana', `faction`=40, `npcflag`=0 WHERE `entry`=48099;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_burning_steppes_gorlop', `faction`=40, `npcflag`=0 WHERE `entry`=9176;
UPDATE `creature` SET `MovementType`=0, `spawndist`=0 WHERE `id`=9176 AND `map`=0 AND ABS(`position_x` - -8258.11) < 0.5 AND ABS(`position_y` - -1727.39) < 0.5;

-- Lines (Legion's groups 1 stay; the script uses: Timan 1 = 48328, 2 = 48329; Othana 0 = whip lines, 1 = 48327, 2 = 48325,
-- 3 = 48326; Gorlop 0 = 48334, 1 = 48330, 2 = 48335)
DELETE FROM `creature_text` WHERE (`CreatureID`=48100 AND `GroupID`=2) OR (`CreatureID`=48099 AND `GroupID` IN (0,2,3)) OR (`CreatureID`=9176 AND `GroupID` IN (0,2));
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48100,2,0,'HEX YOU!  HEX YOU!  HEX YOU!',14,0,100,0,0,0,48329,0,0,0,'Voodooist Timan - Strategic Cuts - hexes the stabber'),
(48099,0,0,'You stupid mongrels!  I ought to whip you all to death!',12,0,100,0,0,0,48319,0,0,0,'Worgmistress Othana - berates her worgs'),
(48099,0,1,'You wolves are worthless!  Worthless!',12,0,100,0,0,0,48320,0,0,0,'Worgmistress Othana - berates her worgs'),
(48099,0,2,'You stinking curs had better enjoy the taste of my whip!',12,0,100,0,0,0,48321,0,0,0,'Worgmistress Othana - berates her worgs'),
(48099,0,3,'I''ll make you bleed, you weak little sacks of bones!',12,0,100,0,0,0,48322,0,0,0,'Worgmistress Othana - berates her worgs'),
(48099,0,4,'Quit your whining, you worthless wolves!',12,0,100,0,0,0,48323,0,0,0,'Worgmistress Othana - berates her worgs'),
(48099,2,0,'Ahh!  I... I can''t move!',12,0,100,0,0,0,48325,0,0,0,'Worgmistress Othana - Strategic Cuts - stabbed'),
(48099,3,0,'No... no... get them away from me!',12,0,100,0,0,0,48326,0,0,0,'Worgmistress Othana - Strategic Cuts - worgs close in'),
(9176,0,0,'This lava hot.',12,0,100,0,0,0,48334,0,0,0,'Gorlop - at a lava pool'),
(9176,2,0,'Gorlop wonder if other lava hot?',12,0,100,0,0,0,48335,0,0,0,'Gorlop - leaves for the other pool');

DELETE FROM `spell_script_names` WHERE `spell_id`=89447;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (89447,'spell_burning_steppes_scorpid_barb');
