-- Hillsbrad Foothills, Coastal Delicacies! (28146): the Hungry Mine Creeper eats the murlocs its player killed.
-- Legion: Spider-Handler Sarus's SmartAI (47551 id 0) cast Hungry Mine Creeper 88762 once on accept; a relog, a death or a lost
-- spider left the quest without one. Only Muckdwellers and Coastrunners (2374/2375 id 0) told a spider within 10 yd of their
-- death to give its owner the credit - anyone's kill counted, Oracles and Tidehunters never did, and the spider walked to the
-- corpse and stopped following for good (SmartAI does not resume a follow after MOVE_TO_POS).
-- Now: spell_area keeps 88762 on the player in Hillsbrad while the quest is in the log (MoP 2026_10_28_41/2026_11_01_00; spell_area
-- auras are not saved, so a login casts it again), npc_hillsbrad_hungry_mine_creeper (C++) walks to each Torn Fin corpse its
-- player tapped within 30 yd, casts Devour Murloc 88898 on it and gives the Murloc Eaten Proxy credit (Wowhead 4.0.3 comments: no
-- killing blow needed, others' kills don't count; 30 yd, the walk and the give-up time are ours), and
-- spell_hillsbrad_hungry_mine_creeper keeps one spider: a dead or expired one is replaced 2 s later, and the spider goes when the
-- aura goes for good (the quest closed, Hillsbrad left; ours).
-- Removes Legion rows: smart_scripts 47551 id 0 (spell_area replaces the accept cast; both together would summon two spiders),
-- 47662 ids 0-2 (replaced by the C++ AI) and 2374/2375 id 0 (the death-range credit the C++ replaces). Section F's ids 20-23 of
-- 2374/2375 stay. 47551 keeps AIName SmartAI with no rows left (harmless).
DELETE FROM `spell_area` WHERE `spell`=88762 AND `area`=267;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(88762,267,28146,28146,0,0,0,0,2,1,74,11);

DELETE FROM `spell_script_names` WHERE `spell_id`=88762 AND `ScriptName`='spell_hillsbrad_hungry_mine_creeper';
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(88762,'spell_hillsbrad_hungry_mine_creeper');

DELETE FROM `smart_scripts` WHERE `entryorguid`=47551 AND `source_type`=0 AND `id`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid`=47662 AND `source_type`=0 AND `id` IN (0,1,2);
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (2374,2375) AND `source_type`=0 AND `id`=0;
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_hillsbrad_hungry_mine_creeper' WHERE `entry`=47662;
