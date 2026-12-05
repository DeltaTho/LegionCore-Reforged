-- Northern Barrens: the Razormane Raiders on Halga's caravan road (34487) and the Burning Blade Raiders on Rocco's (34594) go back
-- into hiding after a fight.
-- Legion before: both wait invisible (template addon aura 65050 Quest Invisibility 1, faction 35) and, when a caravan's pack kodo
-- 34432 / lead kodo 34577 passes within 30 yd, take faction 109 and drop the aura (their SmartAI ids 0-1 / 1-2). After an evade the
-- addon aura came back (CreatureAI::_EnterEvadeMode -> LoadCreaturesAddon) but faction 109 stayed until the next respawn
-- (SmartAI::JustRespawned is the only RestoreFaction): an invisible raider hostile to both factions, able to start a fight with a
-- player who cannot see or target it (legion_lint L14).
-- Now: on evade they take their template faction back (SET_FACTION 0 = 35), as Legion's own raiders of Nagala's ride already do
-- (345940 / 52386 ids 4-5: on evade faction 35 + the aura). The next caravan reveals them again as before.
-- Adds rows only (34487 id 2, 34594 id 3); keeps every Legion row of both entries, their spawns, the reveal and the wolf mount.
DELETE FROM `smart_scripts` WHERE `entryorguid`=34487 AND `source_type`=0 AND `id`=2;
DELETE FROM `smart_scripts` WHERE `entryorguid`=34594 AND `source_type`=0 AND `id`=3;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(34487,0,2,0,'',7,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Razormane Raider - On evade - Template faction again (hidden by its addon aura)'),
(34594,0,3,0,'',7,0,100,0,0,0,0,0,0,2,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Burning Blade Raider - On evade - Template faction again (hidden by its addon aura)');
