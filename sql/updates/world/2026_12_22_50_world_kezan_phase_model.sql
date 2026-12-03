-- Kezan (4737) phase model on Legion, scope KP (internal notes KP-kezan-phasing-and-spawn-layout.md, "Phase rules").
--
-- Legion today: no phase_definitions for 4737; three Blizzard phase auras by spell_area (aura 261, misc A = mask, misc B = phase id):
-- 59073 mask 2 / phase 170 in area 4765 while 14113/14153 are taken (status 10), 59074 mask 4 / 171 zone-wide while 14115 is
-- taken, 59087 mask 8 / 172 zone-wide from 14116 taken on (status 74: incomplete, complete, rewarded). So mask 8 is one layer
-- for retail chapters 381-384 (TDB 12.1 / 4.4.2 Kezan PhaseIds 378-384): the heist crowd (383) stays through 447 and Life
-- Savings, and the 447 / yacht layer (384) shows during the party aftermath and the heist.
-- These definitions add three bits on top of the auras (PhaseMgr ORs definition and aura masks; the player already lacks
-- bit 1 whenever one of them is active, because each needs 14116, which brings 59087):
--   bit 64 = retail 381/382 (14116 taken .. 14120 rewarded), bit 16 = retail 383 (14120 rewarded, a heist quest open),
--   bit 32 = retail 384 (all four heist quests rewarded, or 447 taken: Legion lets 447 be taken after any one of them),
--   bit 256 = retail 381 alone (14116 in progress; entry 7 = 1|256 from 14115 rewarded until 14116 is taken, keeping the
--   chapter-1 world Legion shows there), bit 512 = retail 382 alone (14116 rewarded, 14120 not),
--   bit 128 = 447 complete or rewarded (finer than retail, which shows the after-explosion fire in all of 384; as MoP).
-- Spawns move into the bits in 2026_12_22_51/52/54. Without them these rows change nothing a player sees (no Kezan spawn has
-- bit 16, 32 or 64 today). Mask-only definitions (no phase id): flags 0. Conditions: only types PhaseMgr accepts (8, 9, 14, 28).
-- Sourced: retail chapter boundaries (TDB 12.1 conditions source 26 for 381-384). Ours: the 447-taken arm of bit 32.
DELETE FROM `phase_definitions` WHERE `zoneId`=4737 AND `entry` IN (1,2,3,4,5,6,7);
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(4737,1,64,'',0,0,0,0,'Kezan chapters 4-5 (retail 381/382): The Uninvited Guest taken until A Bazillion Macaroons rewarded'),
(4737,2,16,'',0,0,0,0,'Kezan chapter 6 (retail 383): A Bazillion Macaroons rewarded, a heist quest not rewarded'),
(4737,3,32,'',0,0,0,0,'Kezan chapter 7 (retail 384): the four heist quests rewarded, or 447 taken'),
(4737,4,128,'',0,0,0,0,'Kezan after 447 is complete: KTC HQ burns (447 Fire, Claims Adjuster''s shredder)'),
(4737,5,256,'',0,0,0,0,'Kezan chapter 4 (retail 381): The Uninvited Guest in progress - the party aftermath'),
(4737,6,512,'',0,0,0,0,'Kezan chapter 5 (retail 382): The Uninvited Guest rewarded, A Bazillion Macaroons not rewarded'),
(4737,7,257,'',0,0,0,0,'Kezan between Pirate Party Crashers and The Uninvited Guest: chapter-1 world plus the aftermath (no 59087 yet, keep bit 1)');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=4737 AND `SourceEntry` IN (1,2,3,4,5,6,7);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,4737,1,0,0,9,0,14116,0,0,0,0,'','Kezan 381/382: The Uninvited Guest in progress'),
(23,4737,1,0,1,28,0,14116,0,0,0,0,'','Kezan 381/382: The Uninvited Guest complete'),
(23,4737,1,0,2,8,0,14116,0,0,0,0,'','Kezan 381/382: The Uninvited Guest rewarded'),
(23,4737,1,0,2,8,0,14120,0,0,1,0,'','Kezan 381/382: A Bazillion Macaroons not rewarded'),
(23,4737,2,0,0,8,0,14120,0,0,0,0,'','Kezan 383: A Bazillion Macaroons rewarded'),
(23,4737,2,0,0,8,0,14121,0,0,1,0,'','Kezan 383: Robbing Hoods not rewarded'),
(23,4737,2,0,1,8,0,14120,0,0,0,0,'','Kezan 383: A Bazillion Macaroons rewarded'),
(23,4737,2,0,1,8,0,14122,0,0,1,0,'','Kezan 383: The Great Bank Heist not rewarded'),
(23,4737,2,0,2,8,0,14120,0,0,0,0,'','Kezan 383: A Bazillion Macaroons rewarded'),
(23,4737,2,0,2,8,0,14123,0,0,1,0,'','Kezan 383: Waltz Right In not rewarded'),
(23,4737,2,0,3,8,0,14120,0,0,0,0,'','Kezan 383: A Bazillion Macaroons rewarded'),
(23,4737,2,0,3,8,0,14124,0,0,1,0,'','Kezan 383: Liberate the Kaja''mite not rewarded'),
(23,4737,3,0,0,8,0,14121,0,0,0,0,'','Kezan 384: Robbing Hoods rewarded'),
(23,4737,3,0,0,8,0,14122,0,0,0,0,'','Kezan 384: The Great Bank Heist rewarded'),
(23,4737,3,0,0,8,0,14123,0,0,0,0,'','Kezan 384: Waltz Right In rewarded'),
(23,4737,3,0,0,8,0,14124,0,0,0,0,'','Kezan 384: Liberate the Kaja''mite rewarded'),
(23,4737,3,0,1,9,0,14125,0,0,0,0,'','Kezan 384: 447 in progress'),
(23,4737,3,0,2,28,0,14125,0,0,0,0,'','Kezan 384: 447 complete'),
(23,4737,3,0,3,8,0,14125,0,0,0,0,'','Kezan 384: 447 rewarded'),
(23,4737,4,0,0,28,0,14125,0,0,0,0,'','Kezan 447 done: 447 complete'),
(23,4737,4,0,1,8,0,14125,0,0,0,0,'','Kezan 447 done: 447 rewarded'),
(23,4737,5,0,0,9,0,14116,0,0,0,0,'','Kezan 381: The Uninvited Guest in progress'),
(23,4737,5,0,1,28,0,14116,0,0,0,0,'','Kezan 381: The Uninvited Guest complete'),
(23,4737,6,0,0,8,0,14116,0,0,0,0,'','Kezan 382: The Uninvited Guest rewarded'),
(23,4737,6,0,0,8,0,14120,0,0,1,0,'','Kezan 382: A Bazillion Macaroons not rewarded'),
(23,4737,7,0,0,8,0,14115,0,0,0,0,'','Kezan 381 gap: Pirate Party Crashers rewarded'),
(23,4737,7,0,0,14,0,14116,0,0,0,0,'','Kezan 381 gap: The Uninvited Guest not taken');
