-- Burning Steppes, Golem Training (28227): talk to a Chiseled Golem ("I'm here to help you with your combat training, golem."), it
-- fights its trainee alone; at each of its first two defeats it says a defeat line, stands for a 5 s repair, says "Self-training
-- complete!" and fights on with a new ability (Heave, then Flame Blast); at the third it says "Training level sufficient.
-- Returning to guard duty. Thank you.", credits the trainee and leaves 4 s later (back idle at its 120 s respawn). A golem whose
-- trainee dies, leaves or logs out is gone the same way.
-- Legion before [V]: SmartAI rows 48037 ids 0-10 (custom gossip menu 48037 with one option "Start" and no npc_text, gated by
-- condition 15/48037/0 QUESTTAKEN 28227; on select: faction 14, attack; invincible at 1 %; Heave at 90/70 %, Flame Blast at
-- 40/20 %; a random group-0 line at 50 %; at 5 % a random group-1 line (any of "Self-training complete!", the final line or a
-- defeat line), credit, faction 1474). One fight, no repairs, no despawn; aggressive while training (passers-by could be
-- pulled); a second player could select the option again. The sniffed menu 12381 (npc_text 17405, option BroadcastText 48291,
-- frFR locale) was unused.
-- Now: C++ AI npc_burning_steppes_chiseled_golem (zone_burning_steppes_flamestar.cpp); the sniffed menu 12381, its option shown
-- only with Golem Training in progress (the AI checks the quest again: the AI's gossip select runs before the menu check).
-- Sourced: warcraft.wiki.gg 28227; Wowhead 2010-11-26, 2010-11-27 (+ reply), 2010-12-18; menu 12381 / npc_text 17405 (sniffed
-- gossip rows, VerifiedBuild 25961; no creature_template_gossip row binds them, so 48037 -> 12381 is inferred from them). Texts: Legion's six sniffed rows (BroadcastText 48286-48289,
-- 48294, 48295), regrouped. Ours (as MoP dd587b8f / 7ce63bf2): the grouping (0 = 48288 / 48289 first defeat, 1 = 48294 after a
-- repair, 2 = 48287 / 48286 second defeat, 3 = 48295 the end), timings, trainee-only.
-- Legion rows removed or overwritten: creature_template 48037 AIName 'SmartAI' -> '', ScriptName '' -> the C++ AI, gossip_menu_id
-- 48037 -> 12381; smart_scripts 48037 ids 0-10 (the one-fight version above, not as the sources); gossip_menu_option 48037/0
-- ("Start") and its frFR locale row ("Commencer"); condition 15/48037/0 QUESTTAKEN 28227 (moved to menu 12381); creature_text 48037
-- groups 0/1 (six rows, re-inserted as groups 0-3 with the same texts and BroadcastTextIDs, Probability 0 -> 100). Menu 48037 has
-- no gossip_menu row and no other user.
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_burning_steppes_chiseled_golem', `gossip_menu_id`=12381 WHERE `entry`=48037;
DELETE FROM `smart_scripts` WHERE `entryorguid`=48037 AND `source_type`=0 AND `id` BETWEEN 0 AND 10;
DELETE FROM `gossip_menu_option` WHERE `MenuID`=48037 AND `OptionID`=0;
DELETE FROM `gossip_menu_option_locale` WHERE `MenuID`=48037 AND `OptionID`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=15 AND `SourceGroup` IN (48037,12381) AND `SourceEntry`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(15,12381,0,0,0,9,0,28227,0,0,0,0,'','Chiseled Golem - training option only with Golem Training in progress');
DELETE FROM `creature_text` WHERE `CreatureID`=48037;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(48037,0,0,'Battle result: embarrassing failure. Incorporating new methods into battle regimen.',12,0,100,1,0,0,48288,0,0,0,'Chiseled Golem - first defeat'),
(48037,0,1,'Defeated. Shame level: High. Adjusting strategy for future battles.',12,0,100,1,0,0,48289,0,0,0,'Chiseled Golem - first defeat'),
(48037,1,0,'Self-training complete!',12,0,100,1,0,0,48294,0,0,0,'Chiseled Golem - repaired'),
(48037,2,0,'Pummeling received. Adjusting battle parameters...',12,0,100,1,0,0,48287,0,0,0,'Chiseled Golem - second defeat'),
(48037,2,1,'Beatdown received. Optimizing strategy for next battle...',12,0,100,1,0,0,48286,0,0,0,'Chiseled Golem - second defeat'),
(48037,3,0,'Training level sufficient. Returning to guard duty. Thank you.',12,0,100,1,0,0,48295,0,0,0,'Chiseled Golem - training complete');
