-- Reward scenes, conversations and spells played twice on quest turn-in: the reward spell plays it (retail), and the
-- ender's SmartAI starts the same thing again on reward (event 20).
-- Legion: the player (QUEST_FLAGS_PLAYER_CAST_ON_COMPLETE 0x200000, Player.cpp:19793-19811) or the quest giver casts each
-- quest's RewardSpell on reward; these event-20 rows then invoker-cast the same spell or summon the same conversation
-- (7.3.5 DB2 SpellEffect: 181404 -> conversation 346, 240930 -> 4908, 240931 -> 4909, 250343 -> 5706, 205789 -> 1457,
-- 229017 -> 3890, 229073 -> 3899; 161760 / 192268 scene auras 695 / 1092; 170101 Kimzee Transition; 204287 teaches 193759
-- Teleport: Hall of the Guardian).
-- Sourced: TDB 12.1 quest_template RewardSpell of every quest below is the same spell, and TDB 12.1 has no smart_scripts at
-- all for any ender below (91403 120533 120722 120744 71502 81773 93805 102700 114909, gameobject 247694); TrinityCore's
-- RewardQuest casts the reward spell, nothing else. TDB 12.1 Flags of 40391 / 40632 Take Me To Your Leader = 35651592
-- (0x2200008, player-cast on complete); Legion's 33570824 lacks 0x200000, so today the quest giver 114909 (or 100301) casts
-- the conversation spell from its own position, visible to everyone around, while the SmartAI plays a personal copy.
-- Legion rows removed (each standalone: link 0 and no row links to it; the enders' other rows stay):
-- - smart_scripts (91403,0,0) 37470 The Head of the Snake, (120533,0,4) 46834 Khazaduum, First of His Name,
--   (120722,0,2) 46343 The Trail of Ban-Lu, (120744,0,0) 46344 Smelly's Luckydo,
--   (71502,0,0) 33813 In Need of a Hero, (81773,0,1) 35082 Getting the Crew Back Together, (93805,0,0) 42104 The Underking
--   Comes, (102700,0,4) 41036 The Dreadlord's Prize, (114909,0,0) 40632 and (114909,0,1) 40391 Take Me To Your Leader,
--   (247694,1,0) 40326 Scattered Memories.
-- Legion rows overwritten: quest_template.Flags of 40391 and 40632 33570824 -> 35667208 (+0x200000 from TDB 12.1; Legion's
-- other bits, incl. 0x4000, kept), so the player casts the conversation as on retail.
-- Not touched (same scan, not doubles): 98945 ids 0-5 and 109227 ids 0-5 (43058/43060/43061, 42928-42930 Give Supplies): the
-- reward spell is a kill credit with BasePoints 5 and Legion's KilledMonsterCredit gives 1, so the four SmartAI casts make up
-- the other four credits toward 42436/43054/43832 (100 needed); removing them would cut each delivery from 5 to 1.
-- 60880 ids 7-8 (30793 Mists' Opportunity): the NPC casts the dummy 117941 on itself (no script, nothing shows) and despawns.
DELETE FROM `smart_scripts` WHERE `source_type`=0 AND `event_type`=20 AND (
  (`entryorguid`=91403 AND `id`=0 AND `event_param1`=37470) OR
  (`entryorguid`=120533 AND `id`=4 AND `event_param1`=46834) OR
  (`entryorguid`=120722 AND `id`=2 AND `event_param1`=46343) OR
  (`entryorguid`=120744 AND `id`=0 AND `event_param1`=46344) OR
  (`entryorguid`=71502 AND `id`=0 AND `event_param1`=33813) OR
  (`entryorguid`=81773 AND `id`=1 AND `event_param1`=35082) OR
  (`entryorguid`=93805 AND `id`=0 AND `event_param1`=42104) OR
  (`entryorguid`=102700 AND `id`=4 AND `event_param1`=41036) OR
  (`entryorguid`=114909 AND `id`=0 AND `event_param1`=40632) OR
  (`entryorguid`=114909 AND `id`=1 AND `event_param1`=40391));
DELETE FROM `smart_scripts` WHERE `source_type`=1 AND `event_type`=20 AND `entryorguid`=247694 AND `id`=0 AND `event_param1`=40326;
UPDATE `quest_template` SET `Flags`=`Flags`|0x200000 WHERE `ID` IN (40391,40632);
