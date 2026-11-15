-- Hillsbrad Foothills: Lilith comes with the player through Infiltration and Deception and Trickery and disguises them as an SI:7
-- Operative, so the Stormpike Guard on the Headland takes them for one of its own; she gives and takes Deception and Trickery in the
-- field. Domination needs both quests, and Stormpike Apocalypse both Domination and Breaking the Hand. Goes with npc_hillsbrad_lilith
-- and spell_hillsbrad_lilith_summon_controller (zone_hillsbrad_headland.cpp) and the core change "a disguise's forced reaction
-- decides who a player can talk to" (08d64511).
--
-- Legion before this file: Deception and Trickery had no giver in any state (its only starter and ender, Lilith 49035, was not
-- spawned and nothing summoned her), so Domination (which needs it) and Stormpike Apocalypse could never be reached in order;
-- Domination came after Infiltration alone, and Stormpike Apocalypse was offered from the start.
--
-- Infiltration 28603, Deception and Trickery 28604: Lilith. Sourced: 91391 (dummy + force reaction Stormpike Guard 730 friendly, area
-- group 2822 = zone 267), 91393 (SummonProperties 3081, personal ally), 91396 -> 91395 (7.3.5 DB2 = 5.4.8); no TDB spawns 49035; she
-- comes when 28603 is accepted and the disguise holds through the zone (Wowhead comments on 28603/28604). Ours: the keeping state
-- (28603 rewarded, 28604 not taken: she stays as its giver), and Melisara as a second giver of 28604 for a player without her.
-- Legion re-checks spell_area on a quest status change, but only the rows keyed on that quest (Player::SetQuestUpdate looks up
-- the rows whose quest_start or quest_end is the changed quest; if none of those fits the spell goes, even if a row keyed on the
-- other quest still fits). So each in-the-log row also names the other quest as quest_end with every status allowed (107 = NONE,
-- COMPLETE, INCOMPLETE, FAILED, REWARDED: no restriction): every status change of either quest then consults all the rows. Handing
-- in or abandoning one quest while the other is in the log keeps her; she goes only when neither is in the log and the keeping
-- state does not hold. This replaces MoP's quest script (quest_hillsbrad_lilith_disguise), which did the same in C++.
-- The keeping rows have autocast 0, so they only keep a controller already on (a relog there leaves 28604 to Melisara). They cannot
-- name the controller itself as aura_spell (Legion's loader rejects that: "aura spell requirement for itself", SpellMgr.cpp), and the
-- primary key would clash with the first row: so the state is written twice, once per gender, which together cover every player.
DELETE FROM `spell_area` WHERE `spell`=91391;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(91391,267,28603,28604,0,0,0,0,2,1,10,107), -- Infiltration incomplete or complete (also checked on 28604's changes)
(91391,267,28604,28603,0,0,0,0,2,1,10,107), -- Deception and Trickery incomplete or complete (also checked on 28603's changes)
(91391,267,28603,28604,0,0,0,0,0,0,64,1),   -- Infiltration rewarded, Deception and Trickery never taken: keep her (male players)
(91391,267,28603,28604,0,0,0,0,1,0,64,1);   -- the same (female players)
DELETE FROM `spell_script_names` WHERE `spell_id`=91391 AND `ScriptName`='spell_hillsbrad_lilith_summon_controller';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (91391,'spell_hillsbrad_lilith_summon_controller');
UPDATE `creature_template` SET `AIName`='',`ScriptName`='npc_hillsbrad_lilith' WHERE `entry`=49035;

DELETE FROM `creature_queststarter` WHERE `id`=2278 AND `quest`=28604;
INSERT INTO `creature_queststarter` (`id`,`quest`) VALUES (2278,28604);

-- Links (MoP 5.4.8 b179e298 986_68): 28603 and 28604 both follow Decimation and are both needed for Domination; 28556 and 28605 are
-- both needed for Stormpike Apocalypse. Sourced: TDB 4.4.2 prev 28566; wiki "Previous" of Domination and Stormpike Apocalypse;
-- Wowhead comments on 28616 ("you have to have completed this chain ... and ... Melisara"). The negative groups are ours (a positive
-- group would lock the second quest out while the first is in the log). Legion's PrevQuestID 28603 on 28605 stays: with group
-- -28603 it already requires 28604 as well (SatisfyQuestPreviousQuest).
UPDATE `quest_template_addon` SET `PrevQuestID`=28566,`NextQuestID`=28605,`ExclusiveGroup`=-28603 WHERE `ID` IN (28603,28604);
UPDATE `quest_template_addon` SET `NextQuestID`=28616,`ExclusiveGroup`=-28556 WHERE `ID` IN (28556,28605);
