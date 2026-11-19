-- Western Plaguelands, Andorhal: the second battle by stage, both factions, and its end with each faction's chain.
--   261 the second battle: from The Battle Resumes! (27083 Horde / 27197 Alliance) until Ace in the Hole 27089 / Alas, Andorhal
--       27206 is handed in, and while any second-battle quest is in the log (Supporting the Troops 27085 can be taken late);
--   268 the Horde's val'kyr layer (Frightened Provincial Minutemen; the phase areatrigger 6235 needs): Lindsay Ravensun, Revealed
--       27087 handed in, Ace in the Hole not yet;
--   272 the Alliance's val'kyr layer (Lesser Val'kyr, Forsaken Troopers, Aradne): The Depravity of the Forsaken 27205 handed in,
--       Alas, Andorhal not yet;
--   179 the Alliance's second camp: once any second-battle quest was taken, until the Horde takes Ace in the Hole / Andorhal, Once and
--       For All or the Alliance hands in Alas, Andorhal;
--   180 Lurid's corpse (27089's ender) and the townsfolk's bodies: from Ace in the Hole or Andorhal, Once and For All taken, or Alas,
--       Andorhal handed in;
--   181 Lady Sylvanas: from Lindsay Ravensun, Revealed handed in (or a later Horde quest taken), not during The Reckoning's scene
--       (aura 84252: the scene summons its own Sylvanas on her spot);
--   182 Lindsay Ravensun in the basement while 27087 is in the log;
--   171 Koltira at the Forsaken camp until The Reckoning 27144 is complete, not during its scene;
--   185 the living Alliance townsfolk (Ginny Goodwin's flight point, the three vendors) until Ace in the Hole is taken / Alas, Andorhal
--       is handed in;
--   192 the town after the battle (four Deathguards on the sniffed spots inside the Alliance camp): Ace in the Hole handed in (unless
--       Supporting the Troops is in the log), or Alas, Andorhal handed in.
-- Legion before: no Andorhal phasing (zone 28 definitions 1-7: class artifact phases and the base entry); every state at once.
-- Sourced: Phase DB2 261/268/272 and AreaTrigger 6235's PhaseID 268; Wowhead comments: 27087 "a new phase with the whole camp empty",
-- 27206 "Completing this quest phases out the flight path for alliance", Lurid 45129 "after the final quests (27206/27090) in
-- Andorhal, the Horde will take over the town, and Lurid's corpse, among other Alliance corpses, will be found near the Inn",
-- Thassarian 44453 "Andorhal is taken by the Forsaken. All NPCs are dead"; the end of the battle with each faction's chain
-- confirmed by the user from a retail video (MoP b2e1cbfe).
-- Ours: the keys and phase ids 170-192 (Phase DB2 generic "Quest Zone-Specific" ids, unused in world_legion; 192 for the town after
-- the battle: MoP reused 191, which Silverpine's zone 130 already uses in Legion); definitions zone 28 entries 20-29, phasemask 0, flags 16 (scope A's model: entries 10-19 hold the first
-- battle 259, the first-battle camp 172 and Lindsay's camp spot 170). QUEST_NONE (14) stands for "never taken", QUESTTAKEN (9) +
-- QUEST_COMPLETE (28) for "in the log". An aura condition does not re-evaluate a definition when the aura changes:
-- spell_wpl_reckoning_force_phase updates the player's phases when 84252 comes and goes.
DELETE FROM `phase_definitions` WHERE `zoneId`=28 AND `entry` BETWEEN 20 AND 29;
INSERT INTO `phase_definitions` (`zoneId`,`entry`,`phasemask`,`phaseId`,`PreloadMapID`,`VisibleMapID`,`UiWorldMapAreaID`,`flags`,`comment`) VALUES
(28,20,0,'261',0,0,0,16,'Western Plaguelands - Andorhal 03: Horde vs. Alliance, from The Battle Resumes! to the end of the faction''s chain'),
(28,21,0,'268',0,0,0,16,'Western Plaguelands - Andorhal 04H: Val''kyr attack (Horde), from Lindsay Ravensun, Revealed until Ace in the Hole is handed in'),
(28,22,0,'272',0,0,0,16,'Western Plaguelands - Andorhal 04A: Val''kyr attack (Alliance), from The Depravity of the Forsaken until Alas, Andorhal is handed in'),
(28,24,0,'179',0,0,0,16,'Western Plaguelands - the Alliance camp in Andorhal for the second battle, until Ace in the Hole / Alas, Andorhal'),
(28,25,0,'180',0,0,0,16,'Western Plaguelands - Lurid''s corpse and the Alliance townsfolk''s bodies, from Ace in the Hole or Alas, Andorhal'),
(28,26,0,'181',0,0,0,16,'Western Plaguelands - Lady Sylvanas in Andorhal from Lindsay Ravensun, Revealed, not during The Reckoning''s scene'),
(28,27,0,'182',0,0,0,16,'Western Plaguelands - Lindsay Ravensun in the basement during Lindsay Ravensun, Revealed'),
(28,23,0,'171',0,0,0,16,'Western Plaguelands - Koltira at the Forsaken camp until The Reckoning, not during its scene'),
(28,28,0,'185',0,0,0,16,'Western Plaguelands - the Alliance townsfolk of Andorhal until Ace in the Hole is taken / Alas, Andorhal is handed in'),
(28,29,0,'192',0,0,0,16,'Western Plaguelands - Andorhal held by the Forsaken, after Ace in the Hole / Alas, Andorhal');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=23 AND `SourceGroup`=28 AND `SourceEntry` BETWEEN 20 AND 29;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(23,28,20,0,0,8,0,27083,0,0,0,0,'','Andorhal 03 - The Battle Resumes! (H) rewarded'),
(23,28,20,0,0,8,0,27089,0,0,1,0,'','Andorhal 03 - and Ace in the Hole not rewarded'),
(23,28,20,0,1,8,0,27197,0,0,0,0,'','Andorhal 03 - The Battle Resumes! (A) rewarded'),
(23,28,20,0,1,8,0,27206,0,0,1,0,'','Andorhal 03 - and Alas, Andorhal not rewarded'),
(23,28,20,0,2,9,0,27083,0,0,0,0,'','Andorhal 03 - The Battle Resumes! (H) in the log (incomplete)'),
(23,28,20,0,3,28,0,27083,0,0,0,0,'','Andorhal 03 - The Battle Resumes! (H) in the log (complete)'),
(23,28,20,0,4,9,0,27084,0,0,0,0,'','Andorhal 03 - The Farmers'' Militia in the log (incomplete)'),
(23,28,20,0,5,28,0,27084,0,0,0,0,'','Andorhal 03 - The Farmers'' Militia in the log (complete)'),
(23,28,20,0,6,9,0,27085,0,0,0,0,'','Andorhal 03 - Supporting the Troops (H) in the log (incomplete)'),
(23,28,20,0,7,28,0,27085,0,0,0,0,'','Andorhal 03 - Supporting the Troops (H) in the log (complete)'),
(23,28,20,0,8,9,0,27086,0,0,0,0,'','Andorhal 03 - Ashes to Ashes (H) in the log (incomplete)'),
(23,28,20,0,9,28,0,27086,0,0,0,0,'','Andorhal 03 - Ashes to Ashes (H) in the log (complete)'),
(23,28,20,0,10,9,0,27087,0,0,0,0,'','Andorhal 03 - Lindsay Ravensun, Revealed in the log (incomplete)'),
(23,28,20,0,11,28,0,27087,0,0,0,0,'','Andorhal 03 - Lindsay Ravensun, Revealed in the log (complete)'),
(23,28,20,0,12,9,0,27089,0,0,0,0,'','Andorhal 03 - Ace in the Hole in the log (incomplete)'),
(23,28,20,0,13,28,0,27089,0,0,0,0,'','Andorhal 03 - Ace in the Hole in the log (complete)'),
(23,28,20,0,14,9,0,27197,0,0,0,0,'','Andorhal 03 - The Battle Resumes! (A) in the log (incomplete)'),
(23,28,20,0,15,28,0,27197,0,0,0,0,'','Andorhal 03 - The Battle Resumes! (A) in the log (complete)'),
(23,28,20,0,16,9,0,27198,0,0,0,0,'','Andorhal 03 - Supporting the Troops (A) in the log (incomplete)'),
(23,28,20,0,17,28,0,27198,0,0,0,0,'','Andorhal 03 - Supporting the Troops (A) in the log (complete)'),
(23,28,20,0,18,9,0,27199,0,0,0,0,'','Andorhal 03 - Ashes to Ashes (A) in the log (incomplete)'),
(23,28,20,0,19,28,0,27199,0,0,0,0,'','Andorhal 03 - Ashes to Ashes (A) in the log (complete)'),
(23,28,20,0,20,9,0,27205,0,0,0,0,'','Andorhal 03 - The Depravity of the Forsaken in the log (incomplete)'),
(23,28,20,0,21,28,0,27205,0,0,0,0,'','Andorhal 03 - The Depravity of the Forsaken in the log (complete)'),
(23,28,20,0,22,9,0,27201,0,0,0,0,'','Andorhal 03 - Val''kyr Incursion in the log (incomplete)'),
(23,28,20,0,23,28,0,27201,0,0,0,0,'','Andorhal 03 - Val''kyr Incursion in the log (complete)'),
(23,28,20,0,24,9,0,27202,0,0,0,0,'','Andorhal 03 - Brother Against Brother in the log (incomplete)'),
(23,28,20,0,25,28,0,27202,0,0,0,0,'','Andorhal 03 - Brother Against Brother in the log (complete)'),
(23,28,20,0,26,9,0,27204,0,0,0,0,'','Andorhal 03 - Aradne in the log (incomplete)'),
(23,28,20,0,27,28,0,27204,0,0,0,0,'','Andorhal 03 - Aradne in the log (complete)'),
(23,28,20,0,28,9,0,27206,0,0,0,0,'','Andorhal 03 - Alas, Andorhal in the log (incomplete)'),
(23,28,20,0,29,28,0,27206,0,0,0,0,'','Andorhal 03 - Alas, Andorhal in the log (complete)'),
(23,28,21,0,0,8,0,27087,0,0,0,0,'','Andorhal 04H - Lindsay Ravensun, Revealed rewarded'),
(23,28,21,0,0,8,0,27089,0,0,1,0,'','Andorhal 04H - and Ace in the Hole not rewarded'),
(23,28,22,0,0,8,0,27205,0,0,0,0,'','Andorhal 04A - The Depravity of the Forsaken rewarded'),
(23,28,22,0,0,8,0,27206,0,0,1,0,'','Andorhal 04A - and Alas, Andorhal not rewarded'),
(23,28,24,0,0,14,0,27083,0,0,1,0,'','Alliance camp (second battle) - The Battle Resumes! (H) taken once'),
(23,28,24,0,0,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,0,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,0,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,24,0,1,14,0,27084,0,0,1,0,'','Alliance camp (second battle) - The Farmers'' Militia taken once'),
(23,28,24,0,1,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,1,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,1,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,24,0,2,14,0,27085,0,0,1,0,'','Alliance camp (second battle) - Supporting the Troops (H) taken once'),
(23,28,24,0,2,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,2,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,2,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,24,0,3,14,0,27086,0,0,1,0,'','Alliance camp (second battle) - Ashes to Ashes (H) taken once'),
(23,28,24,0,3,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,3,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,3,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,24,0,4,14,0,27087,0,0,1,0,'','Alliance camp (second battle) - Lindsay Ravensun, Revealed taken once'),
(23,28,24,0,4,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,4,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,4,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,24,0,5,14,0,27197,0,0,1,0,'','Alliance camp (second battle) - The Battle Resumes! (A) taken once'),
(23,28,24,0,5,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,5,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,5,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,24,0,6,14,0,27198,0,0,1,0,'','Alliance camp (second battle) - Supporting the Troops (A) taken once'),
(23,28,24,0,6,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,6,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,6,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,24,0,7,14,0,27199,0,0,1,0,'','Alliance camp (second battle) - Ashes to Ashes (A) taken once'),
(23,28,24,0,7,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,7,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,7,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,24,0,8,14,0,27205,0,0,1,0,'','Alliance camp (second battle) - The Depravity of the Forsaken taken once'),
(23,28,24,0,8,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,8,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,8,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,24,0,9,14,0,27201,0,0,1,0,'','Alliance camp (second battle) - Val''kyr Incursion taken once'),
(23,28,24,0,9,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,9,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,9,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,24,0,10,14,0,27202,0,0,1,0,'','Alliance camp (second battle) - Brother Against Brother taken once'),
(23,28,24,0,10,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,10,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,10,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,24,0,11,14,0,27204,0,0,1,0,'','Alliance camp (second battle) - Aradne taken once'),
(23,28,24,0,11,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,11,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,11,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,24,0,12,14,0,27206,0,0,1,0,'','Alliance camp (second battle) - Alas, Andorhal taken once'),
(23,28,24,0,12,14,0,27089,0,0,0,0,'','Alliance camp (second battle) - and Ace in the Hole never taken'),
(23,28,24,0,12,14,0,27090,0,0,0,0,'','Alliance camp (second battle) - and Andorhal, Once and For All never taken'),
(23,28,24,0,12,8,0,27206,0,0,1,0,'','Alliance camp (second battle) - and Alas, Andorhal not rewarded'),
(23,28,25,0,0,14,0,27089,0,0,1,0,'','Lurid''s corpse - Ace in the Hole taken once'),
(23,28,25,0,1,14,0,27090,0,0,1,0,'','Lurid''s corpse - Andorhal, Once and For All taken once'),
(23,28,25,0,2,8,0,27206,0,0,0,0,'','Lurid''s corpse - Alas, Andorhal rewarded'),
(23,28,26,0,0,8,0,27087,0,0,0,0,'','Lady Sylvanas - Lindsay Ravensun, Revealed rewarded'),
(23,28,26,0,0,1,0,84252,0,0,1,0,'','Lady Sylvanas - not in The Reckoning scene'),
(23,28,26,0,1,14,0,27089,0,0,1,0,'','Lady Sylvanas - Ace in the Hole taken once'),
(23,28,26,0,1,1,0,84252,0,0,1,0,'','Lady Sylvanas - not in The Reckoning scene'),
(23,28,26,0,2,14,0,27090,0,0,1,0,'','Lady Sylvanas - Andorhal, Once and For All taken once'),
(23,28,26,0,2,1,0,84252,0,0,1,0,'','Lady Sylvanas - not in The Reckoning scene'),
(23,28,26,0,3,14,0,27144,0,0,1,0,'','Lady Sylvanas - The Reckoning taken once'),
(23,28,26,0,3,1,0,84252,0,0,1,0,'','Lady Sylvanas - not in The Reckoning scene'),
(23,28,27,0,0,9,0,27087,0,0,0,0,'','Lindsay Ravensun (basement) - Lindsay Ravensun, Revealed in the log (incomplete)'),
(23,28,27,0,1,28,0,27087,0,0,0,0,'','Lindsay Ravensun (basement) - Lindsay Ravensun, Revealed in the log (complete)'),
(23,28,23,0,0,28,0,27144,0,0,1,0,'','Koltira (camp) - The Reckoning not complete'),
(23,28,23,0,0,8,0,27144,0,0,1,0,'','Koltira (camp) - and The Reckoning not rewarded'),
(23,28,23,0,0,1,0,84252,0,0,1,0,'','Koltira (camp) - and not in The Reckoning scene'),
(23,28,28,0,0,14,0,27089,0,0,0,0,'','Alliance townsfolk - Ace in the Hole never taken'),
(23,28,28,0,0,8,0,27206,0,0,1,0,'','Alliance townsfolk - and Alas, Andorhal not rewarded'),
(23,28,29,0,0,8,0,27089,0,0,0,0,'','Andorhal held by the Forsaken - Ace in the Hole rewarded'),
(23,28,29,0,0,9,0,27085,0,0,1,0,'','Andorhal held by the Forsaken - and Supporting the Troops (H) not in the log (incomplete)'),
(23,28,29,0,0,28,0,27085,0,0,1,0,'','Andorhal held by the Forsaken - and Supporting the Troops (H) not in the log (complete)'),
(23,28,29,0,1,8,0,27206,0,0,0,0,'','Andorhal held by the Forsaken - Alas, Andorhal rewarded');

