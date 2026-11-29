-- Durotar: Loss Reduction (25179). A rescued Injured Razor Hill Grunt (39270) thanks the player, follows for a while, says
-- goodbye and runs off toward Razor Hill; lying grunts call for help with the right lines.
--
-- Legion before this file (UWOW, kept where it is right): the grunts lie in Permanent Feign Death 29266 (template addon +
-- cast on respawn), the quest starts from the starter row (the "!" and the questgiver window), and with the quest in the
-- log a spellclick (npc_spellclick_spells 73705; both TDBs give 39270 npcflag SPELLCLICK, the retail interaction) removes
-- 29266 (the grunt stands up), credits the clicker, says a line and follows him; the grunt despawned after 160 s without a
-- farewell or the run-off. Faults fixed here:
--  * creature_text: group 0 (rescue) held the farewell "I feel much better now" (39303); group 1 (cries) held the farewell
--    "It was an honor to watch you fight" (39305) and three cries with BroadcastTextID 39328, which creature_text sends
--    instead of the row text, so "Somebody... anybody..." and "I can't fight any longer..." both said "I'll never see my
--    wife/husband again...". Now group 0 = 39299-39302, group 1 = 39327-39330, group 2 (new) = 39303-39306 (broadcast_text,
--    hotfixes_legion). Emote 64 (EMOTE_STATE_STUN) on the rescue lines dropped: neither TDB nor a source has an emote there.
--  * no farewell and no run-off: after 15-20 s the grunt says a group 2 line, runs toward Razor Hill and despawns 10 s later
--    (sourced: comment 2010-11-25 [+10] lines and order; wiki Loss_Reduction "follow the player around for a while", "they
--    will then run off"). Ours, as on MoP 0d19e50c: 15-20 s, the run-to point (256.624,-4831.34,11.1914, east side of Razor
--    Hill), the 10 s despawn.
--  * a following grunt kept its npcflags (another player could click it), and 29266's AuraScript sets REACT_AGGRESSIVE on
--    removal (spell_creature_permanent_feign_death -> InitializeReactState): it could start a fight, and an evade re-applies
--    the template addon aura (LoadCreaturesAddon), so it would lie down mid-follow. Now: passive, npcflags QUESTGIVER and
--    SPELLCLICK removed, IMMUNE_TO_NPC set while it follows; respawn restores the template npcflag (setDeathState
--    JUST_RESPAWNED) but not runtime unit_flags, so On Respawn removes IMMUNE_TO_NPC.
--  * follow distance/angle 0/0 put the grunt in front of the player; now 2 yd at angle 3 (behind). Follow speed: Legion's
--    FollowMovementGenerator walks only while the target walks.
--  * the OFFER_QUEST on spellclick used directAdd 1, which adds 25179 without any prerequisite (AddQuestAndCheckCompletion):
--    a player who had not handed in From Bad to Worse (no "!", so the client sends the spellclick) got the quest. Now
--    directAdd 0: the quest window opens only when CanTakeQuest passes (PrevQuestID 25173).
--  * the cries: TDB timers (both: repeat 6-25 s) on Legion's HAS_AURA 29266 event (cries only while lying), not 45-55 s.
-- Replaces all 10 Legion creature_text rows of 39270 (reasons above) and all 8 Legion smart_scripts rows of 39270: ids 0, 1
-- and 5 are re-inserted unchanged, id 6 with the TDB timers, id 7 with directAdd 0; ids 2-4 (talk, follow 0/0, despawn
-- 160 s) are replaced by the chain 2-4, 8-11 and action list 3927000. The conditions 22/1 (QUESTTAKEN, id 0) and 22/8
-- (QUEST_NONE, id 7) are Legion's and stay: the ids they key on are unchanged.
DELETE FROM `creature_text` WHERE `CreatureID` = 39270;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(39270,0,0,'Thank you, $r... I was close to death.  May I stay by your side for a moment?',12,0,100,0,0,0,39299,0,0,0,'Injured Razor Hill Grunt - rescued'),
(39270,0,1,'I was supposed to die in battle... ah well, another day.  I will follow you until I recover.',12,0,100,0,0,0,39300,0,0,0,'Injured Razor Hill Grunt - rescued'),
(39270,0,2,'You''ve saved my life, $c.  Protect me for a few more moments while I recover.',12,0,100,0,0,0,39301,0,0,0,'Injured Razor Hill Grunt - rescued'),
(39270,0,3,'For the Warchief!  You lead, I will follow.',12,0,100,0,0,0,39302,0,0,0,'Injured Razor Hill Grunt - rescued'),
(39270,1,0,'Somebody... anybody...',12,0,100,0,0,0,39327,0,0,0,'Injured Razor Hill Grunt - cry'),
(39270,1,1,'I''ll never see my $gwife:husband; again...',12,0,100,0,0,0,39328,0,0,0,'Injured Razor Hill Grunt - cry'),
(39270,1,2,'H-help me!',12,0,100,0,0,0,39329,0,0,0,'Injured Razor Hill Grunt - cry'),
(39270,1,3,'I can''t fight any longer...',12,0,100,0,0,0,39330,0,0,0,'Injured Razor Hill Grunt - cry'),
(39270,2,0,'I feel much better now.  For the Horde!',12,0,100,0,0,0,39303,0,0,0,'Injured Razor Hill Grunt - leaves'),
(39270,2,1,'Thank you again.  I will return to Razor Hill now.',12,0,100,0,0,0,39304,0,0,0,'Injured Razor Hill Grunt - leaves'),
(39270,2,2,'It was an honor to watch you fight, $n.',12,0,100,0,0,0,39305,0,0,0,'Injured Razor Hill Grunt - leaves'),
(39270,2,3,'You fight well.  I will leave you now.  Lok''tar ogar!',12,0,100,0,0,0,39306,0,0,0,'Injured Razor Hill Grunt - leaves');

UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 39270 AND `ScriptName` = '';
-- A following grunt must survive an evade. CreatureAI::_EnterEvadeMode removes all auras and reloads the template addon, so
-- with 29266 on the addon a grunt that evaded mid-follow lay down again while still following (and SmartAI::EnterEvadeMode ends
-- in OnReset, which would also have dropped IMMUNE_TO_NPC). The pose now comes only from Legion's own On Respawn cast (id 5;
-- SMART_EVENT_RESPAWN fires from InitializeAI when the spawn enters the world and from JustRespawned), the addon keeps no aura,
-- and IMMUNE_TO_NPC is cleared on respawn (id 12) instead of on every reset. Ours.
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 39270;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 39270 AND `source_type` = 0;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 3927000 AND `source_type` = 9;
INSERT INTO `smart_scripts` (`entryorguid`, `source_type`, `id`, `link`, `Difficulties`, `event_type`, `event_phase_mask`, `event_chance`, `event_flags`, `event_param1`, `event_param2`, `event_param3`, `event_param4`, `event_param5`, `action_type`, `action_param1`, `action_param2`, `action_param3`, `action_param4`, `action_param5`, `action_param6`, `target_type`, `target_param1`, `target_param2`, `target_param3`, `target_param4`, `target_x`, `target_y`, `target_z`, `target_o`, `comment`) VALUES
(39270,0,0,1,'',73,0,100,0,180000,180000,0,0,0,28,29266,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Spellclick (25179 incomplete) - Remove Aura Permanent Feign Death'),
(39270,0,1,2,'',61,0,100,0,0,0,0,0,0,33,39270,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Linked - Quest Credit'),
(39270,0,2,3,'',61,0,100,0,0,0,0,0,0,8,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Linked - Set React State Passive'),
(39270,0,3,4,'',61,0,100,0,0,0,0,0,0,83,16777218,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Linked - Remove Npc Flags Questgiver, Spellclick'),
(39270,0,4,8,'',61,0,100,0,0,0,0,0,0,18,512,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Linked - Set Unit Flag Immune To NPC'),
(39270,0,5,0,'',11,0,100,0,0,0,0,0,0,11,29266,6,0,0,0,0,1,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Respawn - Cast Permanent Feign Death'),
(39270,0,6,0,'',23,0,100,0,29266,1,6000,25000,0,1,1,0,0,0,0,0,21,40,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Has Aura Permanent Feign Death - Say Line 1 (cry)'),
(39270,0,7,0,'',73,0,100,0,0,0,0,0,0,7,25179,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Spellclick (25179 not taken) - Offer Quest Loss Reduction'),
(39270,0,8,9,'',61,0,100,0,0,0,0,0,0,64,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Linked - Store Invoker'),
(39270,0,9,10,'',61,0,100,0,0,0,0,0,0,1,0,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Linked - Say Line 0 (rescued)'),
(39270,0,10,11,'',61,0,100,0,0,0,0,0,0,29,2,3,0,0,0,0,7,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Linked - Follow Invoker (2 yd, behind)'),
(39270,0,11,0,'',61,0,100,0,0,0,0,0,0,80,3927000,2,0,0,0,0,1,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Linked - Run Action List (leave)'),
(39270,0,12,0,'',11,0,100,0,0,0,0,0,0,19,512,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - On Respawn - Remove Unit Flag Immune To NPC'),
(3927000,9,0,0,'',0,0,100,0,15000,20000,0,0,0,1,2,0,0,0,0,0,12,1,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Action List - Say Line 2 (leaves)'),
(3927000,9,1,0,'',0,0,100,0,0,0,0,0,0,59,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Action List - Set Run'),
(3927000,9,2,0,'',0,0,100,0,0,0,0,0,0,69,1,0,0,0,0,0,8,0,0,0,0,256.624,-4831.34,11.1914,0,'Injured Razor Hill Grunt - Action List - Run Toward Razor Hill'),
(3927000,9,3,0,'',0,0,100,0,0,0,0,0,0,41,10000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Injured Razor Hill Grunt - Action List - Despawn In 10 s');
