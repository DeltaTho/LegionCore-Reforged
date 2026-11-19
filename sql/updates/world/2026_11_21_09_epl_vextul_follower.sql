-- Eastern Plaguelands, Out of the Ziggurat 27481 / Into the Flames 27482: Vex'tul fights beside the player in Zul'Mashar, leaves
-- with his quest, and walks into the bonfire when his master burns Thresh'jin's body. DATA HALF of npc_epl_vextul_follower /
-- spell_epl_destroy_threshjin_body (zone_eastern_plaguelands_caravan.cpp); ships with scope C's 2026_11_21_43 (27482 handed in
-- from the log, 45741 no longer a quest NPC).
--
--  * Before (Legion): Vex'tul 45741 (summoned by Legion's spell_area row 85334@2273, kept) was a plain aggressive guardian whose
--    only SmartAI row despawned him on a 27482 reward given by him; with the log hand-in he would follow the player until
--    logout. He had no lines.
--  * Sourced: the farewell lines (wiki notes of 27482; broadcast 45810 / 45811, frFR from the client data), Vex'tul Death 85337
--    (7.3.5, the quest's id block).
--  * Kept from Legion: the bonfire bunny 45738's SmartAI credit of the thrower (smart_scripts 45738 id 0) and 85334's spell_area
--    row (scope C).
--  * Removed Legion rows: smart_scripts 45741 id 0 ("on 27482 rewarded: despawn": the script lets him go with his aura);
--    conditions (17, 85334) "no 45741 within 35 yd" (it refused a second player his own Vex'tul while another player's stood
--    near; the summon script keeps one per player itself).

UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_epl_vextul_follower' WHERE `entry`=45741;
DELETE FROM `smart_scripts` WHERE `entryorguid`=45741 AND `source_type`=0 AND `id`=0;
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceGroup`=0 AND `SourceEntry`=85334 AND `ConditionTypeOrReference`=29 AND `ConditionValue1`=45741;

DELETE FROM `spell_script_names` WHERE (`spell_id`=85334 AND `ScriptName` IN ('spell_epl_follower_summon','spell_epl_follower_aura'))
  OR (`spell_id`=85327 AND `ScriptName`='spell_epl_destroy_threshjin_body');
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES
(85334,'spell_epl_follower_summon'),(85334,'spell_epl_follower_aura'),(85327,'spell_epl_destroy_threshjin_body');

DELETE FROM `creature_text` WHERE `CreatureID`=45741;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(45741,0,0,'I will be goin'' now.  I have no reason to remain here.  I may be undead, but my will is my own.',12,0,100,0,0,0,45810,0,0,0,'Vex''tul - farewell at the bonfire'),
(45741,1,0,'I will see you in green fields on the other side, $n.',12,0,100,0,0,0,45811,0,0,0,'Vex''tul - farewell at the bonfire');
