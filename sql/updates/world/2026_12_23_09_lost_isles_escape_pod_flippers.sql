-- The Lost Isles, 14474 Goblin Escape Pods (the female goblin's copy): she gets the Thermohydratic Flippers too.
-- Legion gave the flippers 68258 (+150 % swim speed; the quest text: "his thermohydratic flippers") and their visual 68256
-- only on 14001, the male copy (conditions 19 gender 0 / 1 split the two). Same rows for 14474, as MoP has them.
-- Sourced: quest texts 14001 / 14474. Idempotent: DELETE + INSERT on the full keys.
DELETE FROM `spell_area` WHERE `spell` IN (68256, 68258) AND `area` = 4720 AND `quest_start` = 14474;
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(68256,4720,14474,0,0,0,0,0,2,1,10,0),
(68258,4720,14474,0,0,0,0,0,2,1,10,0);
