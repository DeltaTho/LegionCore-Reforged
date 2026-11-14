-- On Whose Orders? (27364) starts by itself (Wowhead, warcraft.wiki.gg): it comes over the F.C.D. once Captain Rutsak has sent
-- the player to avenge his men, and taking on Master Sergeant Pietro Zaren, who carries the orders, starts it too. 7.3.5 has
-- Start Quest: Master Sergeant Zaren (84870, effect 150 QUEST_START on the caster), which nothing cast; Legion only had
-- Forward Commander Onslaught offer it. Legion's own flags already make it auto-accept and auto-complete (134807552; MoP had
-- to set 589824), and Legion's EffectQuestStart already shows the quest window (or, with Quests.IgnoreAutoAccept, offers it),
-- so MoP's spell script for 84870 is not needed. The quest's prerequisite (Rutsak's Guard, 2026_11_14_30) still applies.
-- When the player casts it (taking Vengeance for Our Soldiers, handing it in, or pulling Zaren) is ours, as on MoP
-- (986_48, 986_58).
-- Zaren's abilities: without AIName he fought with Legion's generic AI, which casts creature_template_spell (Divine Storm 79970,
-- Hammer of Wrath 79971, Retribution Aura 79976, Blessing of Might 79977); SmartAI ignores that list, so his four spells become
-- rows 0-2 and 4. No sniff has his timers: rows 0-2 are MoP's (d012613c, ours there), row 4 (Blessing of Might) is ours.
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry` IN (45389, 45405);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45389 AND `source_type`=0 AND `id` IN (0, 1);
DELETE FROM `smart_scripts` WHERE `entryorguid`=45405 AND `source_type`=0 AND `id` BETWEEN 0 AND 4;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(45389, 0, 0, 0, '', 19, 0, 100, 0, 27360, 0, 0, 0, 0, 85, 84870, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Rutsak - On Quest ''Vengeance for Our Soldiers'' Taken - Invoker Cast ''Start Quest: Master Sergeant Zaren'''),
(45389, 0, 1, 0, '', 20, 0, 100, 0, 27360, 0, 0, 0, 0, 85, 84870, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Captain Rutsak - On Quest ''Vengeance for Our Soldiers'' Rewarded - Invoker Cast ''Start Quest: Master Sergeant Zaren'''),
(45405, 0, 3, 0, '', 4, 0, 100, 0, 0, 0, 0, 0, 0, 85, 84870, 2, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 'Master Sergeant Pietro Zaren - On Aggro - Invoker Cast ''Start Quest: Master Sergeant Zaren'''),
(45405, 0, 0, 0, '', 9, 0, 100, 0, 0, 8, 12000, 18000, 0, 11, 79970, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Master Sergeant Pietro Zaren - Within 0-8 Range - Cast ''Divine Storm'''),
(45405, 0, 1, 0, '', 0, 0, 100, 0, 4000, 6000, 12000, 15000, 0, 11, 79971, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 'Master Sergeant Pietro Zaren - In Combat - Cast ''Hammer of Wrath'''),
(45405, 0, 2, 0, '', 1, 0, 100, 0, 1000, 2000, 30000, 30000, 0, 11, 79976, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Master Sergeant Pietro Zaren - Out of Combat - Cast ''Retribution Aura'''),
(45405, 0, 4, 0, '', 1, 0, 100, 0, 1500, 2500, 30000, 30000, 0, 11, 79977, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 'Master Sergeant Pietro Zaren - Out of Combat - Cast ''Blessing of Might''');
