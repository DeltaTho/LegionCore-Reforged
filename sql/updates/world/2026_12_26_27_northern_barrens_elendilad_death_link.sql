-- Northern Barrens / Ashenvale border: Gorat's Vengeance (13621) - Captain Elendilad no longer sends Gorat's spirit away as
-- soon as he is in combat; he fights the player, and the spirit stands by.
-- Legion before: (33302,0,4) was an UPDATE_IC row with timers 0/0 (SET_DATA 1 1 to every 33304 within 30 yd), not the
-- event-61 link its death row (33302,0,3) points at (SmartScript.cpp runs a link only when the linked row is SMART_EVENT_LINK).
-- It fired on every update in combat, the spirit's DATA_SET row (33304,0,5) despawned it after 1 s, and the captain, who
-- attacks the spirit, lost his target and evaded to his island (walk W1, Wrong W1).
-- Now: row 4 is the link of the death row: when the captain dies he says his death line and sends Data 1 1 to his summoner
-- (the spirit that cast 62814), which then leaves after 1 s. The captain attacks the player, not the spirit, and the spirit
-- takes no part in the fight (Wowhead 2010-07-09 "leap over to the shore where you are and engage you in combat";
-- 2010-12-07 "Gorat's ghost doesn't help you fight ... He just stands there"; MoP dossier A row 10).
-- Removed / overwritten Legion rows (reason):
--   smart_scripts (33302,0,4) event_type 0 -> 61 (the link its death row names), target 11 (33304 within 30 yd) -> 23
--   (owner or summoner: his own spirit, never another player's spirit fighting its own captain nearby).
--   smart_scripts (33302,9,2) "Attack Invoker": target 7 (the invoker of JUST_SUMMONED, i.e. his summoner the spirit) ->
--   21 CLOSEST_PLAYER within 50 yd (Creature::SelectNearestPlayer: nearest living player; the captain lands ~9 yd from the
--   spirit's last waypoint, where the quester stands). UWOW's own row; neither TDB has it.
--   creature_template 33304 unit_flags 0 -> |0x200 UNIT_FLAG_IMMUNE_TO_NPC: the spirit (a personal summon, no spawns) is
--   never attacked by the captain or by Ashenvale mobs on its walk and never fights them.
--   smart_scripts (33304,0,8) added, linked after Legion's row 4 (the 62814 summon; its link 0 -> 8): the spirit despawns
--   2 minutes after he calls the captain (as MoP's 2-minute life). With row 4 fixed he is no longer sent away 1 s into the
--   fight, and his summon (62772, DurationIndex 21) never ends by itself, so without this a spirit whose captain
--   despawned unkilled would stand at the shore for good and keep his player's next Imbued Blood refused. The captain's
--   death still sends him away 1 s after (row 5 resets the despawn timer to 1 s).
-- Kept: every other row of 33302 and 33304 (Bladestorm, Commanding Shout, the jump list, the death line, the despawn).
-- Only (33302,0,3) links to row 4.

UPDATE `smart_scripts` SET `event_type`=61,`event_param1`=0,`event_param2`=0,`event_param3`=0,`event_param4`=0,`event_param5`=0,
`target_type`=23,`target_param1`=0,`target_param2`=0,`target_param3`=0,`comment`='Captain Elendilad - Linked (death) - Set Data 1 1 on his summoner (Spirit of Gorat)'
WHERE `entryorguid`=33302 AND `source_type`=0 AND `id`=4;

UPDATE `smart_scripts` SET `target_type`=21,`target_param1`=50,`target_param2`=0,`target_param3`=0,`comment`='Captain Elendilad - Attack the closest player (not Gorat''s spirit)'
WHERE `entryorguid`=33302 AND `source_type`=9 AND `id`=2;

UPDATE `creature_template` SET `unit_flags`=`unit_flags`|512 WHERE `entry`=33304;

DELETE FROM `smart_scripts` WHERE `entryorguid`=33304 AND `source_type`=0 AND `id` IN (7,8);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33304,0,8,0,'',61,0,100,0,0,0,0,0,0,41,120000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spirit of Gorat - Linked (captain called) - Despawn in 2 minutes');

UPDATE `smart_scripts` SET `link`=8 WHERE `entryorguid`=33304 AND `source_type`=0 AND `id`=4;
