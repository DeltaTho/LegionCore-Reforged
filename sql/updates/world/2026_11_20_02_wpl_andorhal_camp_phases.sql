-- Western Plaguelands, Andorhal: the Alliance camp of the first battle (Thassarian, Lang Loosegrip and the living Lurid at
-- 1347,-1349) and Lindsay Ravensun at the Forsaken camp each get their own state, so the second battle's camp (scope B: phase 179)
-- and Lindsay's later spots (scope C: the Charred Outpost, phase 188; scope B: the greathall basement, phase 182, and Lady Sylvanas,
-- phase 181) never stand beside them.
-- Legion before: one Thassarian 137461, Lang 137459 and Lurid 137460 at the first-battle camp for every state; Lindsay Ravensun
-- twice (camp 137912 and the Charred Outpost 369015) and Lady Sylvanas 138105 all visible together from the first visit.
-- Sourced: warcraft.wiki.gg (Battle for Andorhal: Lindsay is Sylvanas in disguise); Wowhead 27087 "Upon accepting it, I couldn't find
-- Lindsay anywhere ... a new phase with the whole camp empty"; MoP 27dcf8ec / a0df4e3b (phases 170 and 172, play-tested there).
-- Ours: the keys (as MoP): entry 11 = phase 172 while no second-battle quest was ever taken, or while an Alliance first-battle quest
-- is in the log; entry 12 = phase 170 while neither Lindsay Ravensun, Revealed 27087 nor Strange New Faces 26979 was ever taken, or
-- once Combat Training 26938 is rewarded (she is back from the Charred Outpost) and 27087 never taken, or while War Machines 26923
-- (hers to give and end) is in the log and 27087 is not. Phase ids 170/172 are Phase.dbc's generic "Quest Zone-Specific" ids, unused
-- anywhere in world_legion.
-- DEPENDS on scope B's 2026_11_20_20 (second-battle quest prerequisites: Legion has PrevQuestID 0 on 27198 / 27199 / 27205, so
-- without it an Alliance player who takes 27198 from Lang or 27199 / 27205 from Thassarian during the first battle loses this
-- camp between first-battle quests: Lang, Thassarian and Lurid vanish and the chain is stuck until he abandons it), _27 (the
-- second battle's spawns) and _28 (entries 24 / 26 / 27: the second-battle camp 179 with Thassarian and Lang, Lady Sylvanas 181,
-- the basement Lindsay 182), and on C's 2026_11_20_51 (the Charred Outpost Lindsay 188): without them this file hides the camp
-- NPCs with nothing to replace them. Land it only in the same build as all of those.
-- Overwrites creature PhaseId '' -> '172' on 137461 (Thassarian 44453), 137459 (Lang Loosegrip 44467), 137460 (Lurid 44471) and
-- '' -> '170' on 137912 (Lindsay Ravensun 44466). Inserts phase_definitions (28,11), (28,12) and their conditions; removes none.
DELETE FROM `phase_definitions` WHERE `zoneId` = 28 AND `entry` IN (11,12);
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(28,11,0,'172',0,0,0,16,'Western Plaguelands - the Alliance camp in Andorhal for the first battle (Thassarian, Lang Loosegrip, Lurid)'),
(28,12,0,'170',0,0,0,16,'Western Plaguelands - Lindsay Ravensun at the Forsaken camp in Andorhal until Lindsay Ravensun, Revealed');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 28 AND `SourceEntry` IN (11,12);
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,28,11,0,0,14,0,27083,0,0,0,0,'','Alliance camp (first battle) - The Battle Resumes! (H) never taken'),
(23,28,11,0,0,14,0,27084,0,0,0,0,'','Alliance camp (first battle) - The Farmers'' Militia never taken'),
(23,28,11,0,0,14,0,27085,0,0,0,0,'','Alliance camp (first battle) - Supporting the Troops (H) never taken'),
(23,28,11,0,0,14,0,27086,0,0,0,0,'','Alliance camp (first battle) - Ashes to Ashes (H) never taken'),
(23,28,11,0,0,14,0,27087,0,0,0,0,'','Alliance camp (first battle) - Lindsay Ravensun, Revealed never taken'),
(23,28,11,0,0,14,0,27089,0,0,0,0,'','Alliance camp (first battle) - Ace in the Hole never taken'),
(23,28,11,0,0,14,0,27090,0,0,0,0,'','Alliance camp (first battle) - Andorhal, Once and For All never taken'),
(23,28,11,0,0,14,0,27144,0,0,0,0,'','Alliance camp (first battle) - The Reckoning never taken'),
(23,28,11,0,0,14,0,27197,0,0,0,0,'','Alliance camp (first battle) - The Battle Resumes! (A) never taken'),
(23,28,11,0,0,14,0,27198,0,0,0,0,'','Alliance camp (first battle) - Supporting the Troops (A) never taken'),
(23,28,11,0,0,14,0,27199,0,0,0,0,'','Alliance camp (first battle) - Ashes to Ashes (A) never taken'),
(23,28,11,0,0,14,0,27201,0,0,0,0,'','Alliance camp (first battle) - Val''kyr Incursion never taken'),
(23,28,11,0,0,14,0,27202,0,0,0,0,'','Alliance camp (first battle) - Brother Against Brother never taken'),
(23,28,11,0,0,14,0,27204,0,0,0,0,'','Alliance camp (first battle) - Aradne never taken'),
(23,28,11,0,0,14,0,27205,0,0,0,0,'','Alliance camp (first battle) - The Depravity of the Forsaken never taken'),
(23,28,11,0,0,14,0,27206,0,0,0,0,'','Alliance camp (first battle) - Alas, Andorhal never taken'),
(23,28,11,0,1,9,0,27159,0,0,0,0,'','Alliance camp (first battle) - Scourge First... Horde Later in the log (incomplete)'),
(23,28,11,0,2,28,0,27159,0,0,0,0,'','Alliance camp (first battle) - Scourge First... Horde Later in the log (complete)'),
(23,28,11,0,3,9,0,27160,0,0,0,0,'','Alliance camp (first battle) - War Machines (A) in the log (incomplete)'),
(23,28,11,0,4,28,0,27160,0,0,0,0,'','Alliance camp (first battle) - War Machines (A) in the log (complete)'),
(23,28,11,0,5,9,0,27161,0,0,0,0,'','Alliance camp (first battle) - The Endless Flow (A) in the log (incomplete)'),
(23,28,11,0,6,28,0,27161,0,0,0,0,'','Alliance camp (first battle) - The Endless Flow (A) in the log (complete)'),
(23,28,11,0,7,9,0,27162,0,0,0,0,'','Alliance camp (first battle) - Scholomancer (A) in the log (incomplete)'),
(23,28,11,0,8,28,0,27162,0,0,0,0,'','Alliance camp (first battle) - Scholomancer (A) in the log (complete)'),
(23,28,11,0,9,9,0,27163,0,0,0,0,'','Alliance camp (first battle) - Brute Strength (A) in the log (incomplete)'),
(23,28,11,0,10,28,0,27163,0,0,0,0,'','Alliance camp (first battle) - Brute Strength (A) in the log (complete)'),
(23,28,11,0,11,9,0,27164,0,0,0,0,'','Alliance camp (first battle) - Araj the Summoner (A) in the log (incomplete)'),
(23,28,11,0,12,28,0,27164,0,0,0,0,'','Alliance camp (first battle) - Araj the Summoner (A) in the log (complete)'),
(23,28,12,0,0,14,0,27087,0,0,0,0,'','Lindsay Ravensun (camp) - Lindsay Ravensun, Revealed never taken'),
(23,28,12,0,0,14,0,26979,0,0,0,0,'','Lindsay Ravensun (camp) - Strange New Faces never taken'),
(23,28,12,0,1,8,0,26938,0,0,0,0,'','Lindsay Ravensun (camp) - Combat Training (H) rewarded'),
(23,28,12,0,1,14,0,27087,0,0,0,0,'','Lindsay Ravensun (camp) - and Lindsay Ravensun, Revealed never taken'),
(23,28,12,0,2,9,0,26923,0,0,0,0,'','Lindsay Ravensun (camp) - War Machines (H) in the log (incomplete)'),
(23,28,12,0,2,9,0,27087,0,0,1,0,'','Lindsay Ravensun (camp) - and Lindsay Ravensun, Revealed not in the log (incomplete)'),
(23,28,12,0,2,28,0,27087,0,0,1,0,'','Lindsay Ravensun (camp) - and Lindsay Ravensun, Revealed not in the log (complete)'),
(23,28,12,0,3,28,0,26923,0,0,0,0,'','Lindsay Ravensun (camp) - War Machines (H) in the log (complete)'),
(23,28,12,0,3,9,0,27087,0,0,1,0,'','Lindsay Ravensun (camp) - and Lindsay Ravensun, Revealed not in the log (incomplete)'),
(23,28,12,0,3,28,0,27087,0,0,1,0,'','Lindsay Ravensun (camp) - and Lindsay Ravensun, Revealed not in the log (complete)');
UPDATE `creature` SET `PhaseId` = '172' WHERE `map` = 0 AND (`guid`,`id`) IN ((137461,44453),(137459,44467),(137460,44471));
UPDATE `creature` SET `PhaseId` = '170' WHERE `map` = 0 AND `guid` = 137912 AND `id` = 44466;
