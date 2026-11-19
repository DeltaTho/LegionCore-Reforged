-- Western Plaguelands, Hearthglen, It's About Time! (27156): a Hearthglen Trainee who yields counts once, then leaves and comes
-- back at its spawn.
-- Before (Legion): the trainee's SmartAI (45162 ids 3-6) gave the credit below 10 % health, attacked the invoker again and turned
-- friendly (faction 35); it evaded, healed and kept its menu, so one trainee could be challenged again at once, seven times for the
-- quest's seven duels. The HEALTH_PCT row (repeat 0) could also fire again on a later tick of the same fight.
-- Sourced: MoP 03ff12f2 (play-tested there): the yielded trainee gives the credit once, says its line, loses its menu and leaves
-- (despawn after 5 s, back after its respawn time); "duel again after respawn". Legion's respawn (Creature::Respawn -> UpdateEntry)
-- restores the template's faction and npcflag, so no respawn row is needed (MoP's flag rows worked around LoA).
-- Ours: the Legion form: id 3 NOT_REPEATABLE; id 4 "attack start" -> say line 1; id 5 set faction 35; id 6 remove the gossip flag;
-- new id 7 despawn after 5 s. Kept: id 0 (invincibility 5 %), ids 1-2 (challenge: line 0, faction 14), the credit (id 3, its target).
-- Legion rows replaced: smart_scripts 45162 ids 3-6 (3: event_flags 0 -> 1; 4: ATTACK_START -> TALK 1; 5: TALK 1 -> SET_FACTION 35;
-- 6: SET_FACTION 35 -> REMOVE_NPC_FLAG 1, link 0 -> 7). New: id 7.
DELETE FROM `smart_scripts` WHERE `entryorguid`=45162 AND `source_type`=0 AND `id` IN (3,4,5,6,7);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(45162,0,3,4,'',2,0,100,1,1,10,0,0,0,33,45162,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Hearthglen Trainee - Between 1-10% HP (once) - Kill Credit'),
(45162,0,4,5,'',61,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hearthglen Trainee - Linked - Say Line 1'),
(45162,0,5,6,'',61,0,100,0,0,0,0,0,0,2,35,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hearthglen Trainee - Linked - Set Faction 35'),
(45162,0,6,7,'',61,0,100,0,0,0,0,0,0,83,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hearthglen Trainee - Linked - Remove Gossip Flag'),
(45162,0,7,0,'',61,0,100,0,0,0,0,0,0,41,5000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Hearthglen Trainee - Linked - Despawn after 5 s');
UPDATE `creature_template` SET `AIName`='SmartAI' WHERE `entry`=45162;
