-- Western Plaguelands, Andorhal: the battle against the Scourge (first battle) is its own stage. A player sees the Scourge army, its
-- bosses, the bone piles and the first battle's Deathguards and Defenders until Victory, For Now (26926 Horde / 27165 Alliance) is
-- handed in and no second-battle quest has been taken, or while any first-battle quest is still in the log; after that the town shows
-- only its camps and fires until the second battle (scope B, phase 261) begins.
-- Legion before: no phasing in Andorhal (phase_definitions zone 28: class artifact entries 1-6 and the base entry 7 only); every
-- player saw every state of the town at once (first-battle Scourge beside the second battle's 44447/44449/44450, the val'kyr layers
-- 45101/45239/45243, Lindsay and Sylvanas, both Lurids, the living and the dead townsfolk).
-- Sourced: Phase 259 "Andorhal 01 - Horde/Alliance vs. Scourge" (7.3.5 Phase DB2, flags 4; groups 517-519 list it with 261/268/272;
-- no spell or definition grants it in Legion or in either TDB, so it was a server-side area phase); the story order (warcraft.wiki.gg
-- Western Plaguelands storyline; Victory, For Now texts "we bide our time"; Wowhead 27085 "a temporary ceasefire ... travel to the
-- Bulwark ... before you are sent back"). MoP 27dcf8ec (2026_11_10_73) is the same design, play-tested there.
-- Ours: the keys (as MoP): definition zone 28 entry 10, phasemask 0 (server mask stays 1), phaseId 259, flags 16 as Legion's rows;
-- conditions source 23: else-group 0 = neither Victory, For Now rewarded and no second-battle quest ever taken (QUEST_NONE: never
-- taken and not rewarded), else-groups 1-24 = a first-battle quest in the log (QUESTTAKEN is incomplete only in Legion, so each
-- quest has a QUESTTAKEN and a QUEST_COMPLETE group). Zone-wide like MoP's phase_area 28, so the town looks the same from the road.
-- Legion phase rules (WorldObject::InSamePhaseId): a player without 259 does not see these spawns; they do not see unphased
-- creatures (the camp NPCs, the fire bunnies), so the Scourge can only fight what is in 259 with them.
-- Overwrites creature PhaseId '' -> '259' on every spawn of 44315 (40), 44316 (35), 44562 (32), 44360 (2), 1852, 44317, 44318,
-- 44323, 44326 (28), 44328 (28) in area 193 (169 rows; the 10 static Stickbone Berserkers 44329 go in 2026_11_20_04, the Araj's
-- Phylactery object 40266 in 2026_11_20_05, the Koltira/Thassarian at Gandling 137902/137903 in 2026_11_20_06) and gameobject
-- 40107/40130 (Scourge Bone Animus 204966) PhaseId '' -> '259'. Inserts phase_definitions (28,10) and its 42 conditions; removes none.
-- DEPENDS on scope B's 2026_11_20_20 (second-battle quest prerequisites: 27084-27086 have PrevQuestID 0 in Legion, so a Horde
-- player could take one during the first battle and lose 259 between first-battle quests), _27 (the second battle's spawns) and
-- _28 (the second-battle phases, entries 20-29: until they exist, players in 259 still see the unphased second-battle soldiers and
-- val'kyr layers). Land in the same build as those, and as C's 2026_11_20_51.
DELETE FROM `phase_definitions` WHERE `zoneId` = 28 AND `entry` = 10;
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(28,10,0,'259',0,0,0,16,'Western Plaguelands - Andorhal 01: the battle against the Scourge, until Victory, For Now or a second-battle quest');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 23 AND `SourceGroup` = 28 AND `SourceEntry` = 10;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,28,10,0,0,8,0,26926,0,0,1,0,'','Andorhal 01 - Victory, For Now (H) not rewarded'),
(23,28,10,0,0,8,0,27165,0,0,1,0,'','Andorhal 01 - Victory, For Now (A) not rewarded'),
(23,28,10,0,0,14,0,27083,0,0,0,0,'','Andorhal 01 - The Battle Resumes! (H) never taken'),
(23,28,10,0,0,14,0,27084,0,0,0,0,'','Andorhal 01 - The Farmers'' Militia never taken'),
(23,28,10,0,0,14,0,27085,0,0,0,0,'','Andorhal 01 - Supporting the Troops (H) never taken'),
(23,28,10,0,0,14,0,27086,0,0,0,0,'','Andorhal 01 - Ashes to Ashes (H) never taken'),
(23,28,10,0,0,14,0,27087,0,0,0,0,'','Andorhal 01 - Lindsay Ravensun, Revealed never taken'),
(23,28,10,0,0,14,0,27089,0,0,0,0,'','Andorhal 01 - Ace in the Hole never taken'),
(23,28,10,0,0,14,0,27090,0,0,0,0,'','Andorhal 01 - Andorhal, Once and For All never taken'),
(23,28,10,0,0,14,0,27144,0,0,0,0,'','Andorhal 01 - The Reckoning never taken'),
(23,28,10,0,0,14,0,27197,0,0,0,0,'','Andorhal 01 - The Battle Resumes! (A) never taken'),
(23,28,10,0,0,14,0,27198,0,0,0,0,'','Andorhal 01 - Supporting the Troops (A) never taken'),
(23,28,10,0,0,14,0,27199,0,0,0,0,'','Andorhal 01 - Ashes to Ashes (A) never taken'),
(23,28,10,0,0,14,0,27201,0,0,0,0,'','Andorhal 01 - Val''kyr Incursion never taken'),
(23,28,10,0,0,14,0,27202,0,0,0,0,'','Andorhal 01 - Brother Against Brother never taken'),
(23,28,10,0,0,14,0,27204,0,0,0,0,'','Andorhal 01 - Aradne never taken'),
(23,28,10,0,0,14,0,27205,0,0,0,0,'','Andorhal 01 - The Depravity of the Forsaken never taken'),
(23,28,10,0,0,14,0,27206,0,0,0,0,'','Andorhal 01 - Alas, Andorhal never taken'),
(23,28,10,0,1,9,0,26921,0,0,0,0,'','Andorhal 01 - Scourge First... Alliance Later in the log (incomplete)'),
(23,28,10,0,2,28,0,26921,0,0,0,0,'','Andorhal 01 - Scourge First... Alliance Later in the log (complete)'),
(23,28,10,0,3,9,0,26922,0,0,0,0,'','Andorhal 01 - The Endless Flow (H) in the log (incomplete)'),
(23,28,10,0,4,28,0,26922,0,0,0,0,'','Andorhal 01 - The Endless Flow (H) in the log (complete)'),
(23,28,10,0,5,9,0,26923,0,0,0,0,'','Andorhal 01 - War Machines (H) in the log (incomplete)'),
(23,28,10,0,6,28,0,26923,0,0,0,0,'','Andorhal 01 - War Machines (H) in the log (complete)'),
(23,28,10,0,7,9,0,26924,0,0,0,0,'','Andorhal 01 - Scholomancer (H) in the log (incomplete)'),
(23,28,10,0,8,28,0,26924,0,0,0,0,'','Andorhal 01 - Scholomancer (H) in the log (complete)'),
(23,28,10,0,9,9,0,26925,0,0,0,0,'','Andorhal 01 - Araj the Summoner (H) in the log (incomplete)'),
(23,28,10,0,10,28,0,26925,0,0,0,0,'','Andorhal 01 - Araj the Summoner (H) in the log (complete)'),
(23,28,10,0,11,9,0,27117,0,0,0,0,'','Andorhal 01 - Brute Strength (H) in the log (incomplete)'),
(23,28,10,0,12,28,0,27117,0,0,0,0,'','Andorhal 01 - Brute Strength (H) in the log (complete)'),
(23,28,10,0,13,9,0,27159,0,0,0,0,'','Andorhal 01 - Scourge First... Horde Later in the log (incomplete)'),
(23,28,10,0,14,28,0,27159,0,0,0,0,'','Andorhal 01 - Scourge First... Horde Later in the log (complete)'),
(23,28,10,0,15,9,0,27160,0,0,0,0,'','Andorhal 01 - War Machines (A) in the log (incomplete)'),
(23,28,10,0,16,28,0,27160,0,0,0,0,'','Andorhal 01 - War Machines (A) in the log (complete)'),
(23,28,10,0,17,9,0,27161,0,0,0,0,'','Andorhal 01 - The Endless Flow (A) in the log (incomplete)'),
(23,28,10,0,18,28,0,27161,0,0,0,0,'','Andorhal 01 - The Endless Flow (A) in the log (complete)'),
(23,28,10,0,19,9,0,27162,0,0,0,0,'','Andorhal 01 - Scholomancer (A) in the log (incomplete)'),
(23,28,10,0,20,28,0,27162,0,0,0,0,'','Andorhal 01 - Scholomancer (A) in the log (complete)'),
(23,28,10,0,21,9,0,27163,0,0,0,0,'','Andorhal 01 - Brute Strength (A) in the log (incomplete)'),
(23,28,10,0,22,28,0,27163,0,0,0,0,'','Andorhal 01 - Brute Strength (A) in the log (complete)'),
(23,28,10,0,23,9,0,27164,0,0,0,0,'','Andorhal 01 - Araj the Summoner (A) in the log (incomplete)'),
(23,28,10,0,24,28,0,27164,0,0,0,0,'','Andorhal 01 - Araj the Summoner (A) in the log (complete)');
-- The first battle's spawns (all in Andorhal, area 193; none of these entries has a spawn elsewhere in Legion)
UPDATE `creature` SET `PhaseId` = '259' WHERE `map` = 0 AND `zoneId` = 28 AND `areaId` = 193 AND `id` IN (44315,44316,44562,44360,1852,44317,44318,44323,44326,44328);
UPDATE `gameobject` SET `PhaseId` = '259' WHERE `map` = 0 AND `id` = 204966 AND `guid` IN (40107,40130);
