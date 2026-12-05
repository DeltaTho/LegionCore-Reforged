-- Northern Barrens / Ashenvale border: Gorat's Vengeance (13621) - Captain Elendilad no longer sends Gorat's spirit away as
-- soon as he is in combat.
-- Legion before: (33302,0,4) was an UPDATE_IC row with timers 0/0 (SET_DATA 1 1 to every 33304 within 30 yd), not the
-- event-61 link its death row (33302,0,3) points at (SmartScript.cpp runs a link only when the linked row is SMART_EVENT_LINK).
-- It fired on every update in combat, the spirit's DATA_SET row (33304,0,5) despawned it after 1 s, and the captain, who
-- attacks the spirit, lost his target and evaded to his island (walk W1, Wrong W1).
-- Now: row 4 is the link of the death row: when the captain dies he says his death line and sends Data 1 1 to his summoner
-- (the spirit that cast 62814), which then leaves after 1 s. The spirit fights beside the player until then.
-- Removed / overwritten Legion rows (reason):
--   smart_scripts (33302,0,4) event_type 0 -> 61 (the link its death row names), target 11 (33304 within 30 yd) -> 23
--   (owner or summoner: his own spirit, never another player's spirit fighting its own captain nearby).
--   smart_scripts (33304,0,7) added: once the captain is called, the spirit leaves 1 s after he evades. With row 4 fixed he
--   outlives the start of the fight; his summon (62772, DurationIndex 21) never ends by itself, so without this a spirit
--   whose captain despawned (10-minute summon) or evaded would stand at the shore for good and keep his player's next
--   Imbued Blood refused. Row 7 runs in event phase 1 only, set by the new link row (33304,0,8) after Legion's row 4
--   (the 62814 summon; its link 0 -> 8), so a fight on the walk (an attacker on the way) still ends with the usual evade
--   and the walk goes on.
-- Kept: every other row of 33302 and 33304 (Bladestorm, Commanding Shout, the jump list, the death line, the despawn).
-- Only (33302,0,3) links to row 4.

UPDATE `smart_scripts` SET `event_type`=61,`event_param1`=0,`event_param2`=0,`event_param3`=0,`event_param4`=0,`event_param5`=0,
`target_type`=23,`target_param1`=0,`target_param2`=0,`target_param3`=0,`comment`='Captain Elendilad - Linked (death) - Set Data 1 1 on his summoner (Spirit of Gorat)'
WHERE `entryorguid`=33302 AND `source_type`=0 AND `id`=4;

DELETE FROM `smart_scripts` WHERE `entryorguid`=33304 AND `source_type`=0 AND `id` IN (7,8);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(33304,0,7,0,'',7,1,100,0,0,0,0,0,0,41,1000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spirit of Gorat - On Evade (phase 1, captain called) - Despawn'),
(33304,0,8,0,'',61,0,100,0,0,0,0,0,0,22,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Spirit of Gorat - Linked (captain called) - Set Event Phase 1');

UPDATE `smart_scripts` SET `link`=8 WHERE `entryorguid`=33304 AND `source_type`=0 AND `id`=4;
