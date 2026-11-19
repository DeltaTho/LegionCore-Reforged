-- Eastern Plaguelands, Beat it Out of Them (27522): the Scourge Siege Engineers say a dying line, and the engineer kills
-- give "Discover Gidwin's location" and "Discover Gidwin's captor". Before this nothing in Legion credited 45845 / 45846
-- (no script, SmartAI, spell or areatrigger names them): the quest could not be completed and the main chain (27524-27527)
-- stopped there.
-- SHIPS WITH the C++ npc_scourge_siege_engineer (event brief in dossiers\C-east-hubs.md, row 85).
-- Sourced: the six lines (broadcast 45873-45879, both TDBs' creature_text 17878 groups 0 x4, 1, 2), "say" (wiki Notes; no
--   sniff of the type), credits from kills (comments 2010-12-03 [+22], 709838, Lovestar, 733583).
-- Replaces: nothing (Legion 17878 has no creature_text, no AIName, no ScriptName: the generic AI cast 86087 / 86088 from
--   creature_template_spell; the script casts 86088 itself, which triggers 86087).
DELETE FROM `creature_text` WHERE `CreatureID`=17878;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(17878,0,0,'I do not fear death at your hands, $r!',12,0,100,0,0,0,45874,0,0,0,'Scourge Siege Engineer - death, nothing told'),
(17878,0,1,'I will tell you nothing, $r-pig!',12,0,100,0,0,0,45873,0,0,0,'Scourge Siege Engineer - death, nothing told'),
(17878,0,2,'She will never return the dwarf to you!',12,0,100,0,0,0,45878,0,0,0,'Scourge Siege Engineer - death, nothing told'),
(17878,0,3,'The dwarf belongs to our kind now!  Not yours!',12,0,100,0,0,0,45875,0,0,0,'Scourge Siege Engineer - death, nothing told'),
(17878,1,0,'The Plaguewood is too big!  Your friend is gone!  You will never find him!',12,0,100,0,0,0,45877,0,0,0,'Scourge Siege Engineer - death, Gidwin''s location'),
(17878,2,0,'Foolish $r!  You seek the dwarf?  Baroness Anastari has hidden him well!',12,0,100,0,0,0,45879,0,0,0,'Scourge Siege Engineer - death, Gidwin''s captor');
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_scourge_siege_engineer' WHERE `entry`=17878;
