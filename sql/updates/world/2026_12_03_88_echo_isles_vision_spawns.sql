-- Echo Isles, Darkspear Hold: Vol'jin's visions. When a More Than Expected is handed in to Vol'jin (and from his gossip
-- "Can you tell me of the time when the Darkspear left Orgrimmar, Vol'jin?") he raises the vision of Garrosh Hellscream and
-- of himself in the brazier's smoke; when An Ancient Enemy is handed in (and from "You spoke of communing with Thrall? Did I
-- miss it?") he speaks with the vision of Thrall. Between scenes the figures are hidden; Legion showed Garrosh's and
-- Vol'jin's figures in the hut at all times and had no vision at all (Vol'jin 38966 had no AI, menu 11126 without options,
-- no Thrall figure).
-- Sourced (TDB 12.1.0, TrinityCore master zone_durotar.cpp npc_voljin_garrosh_vision / npc_voljin_thrall_vision, the retail
-- scripts; ported to Legion in zone_echo_isles.cpp npc_echo_isles_voljin_vision, needs that worldserver build):
-- * Two Vol'jins on one spot, by layer: Legion's 80874 takes Generic Quest Invisibility 1 (49414, the TDB 309032 copy: Garrosh
--   vision, menu 11112), a new copy 49415 (TDB 397122: Thrall vision, menu 11127). See Quest Invis 1 (73147) shows the first in
--   Darkspear Hold's areas 4865/4866/4875 while 24814 is not taken; See Quest Invis 2 (73148) the second from 24814 complete.
--   While 24814 is in progress neither stands in the hut (he is on the hill above Spitescale Cove then). Both copies keep every
--   quest of 38966: 25064 and the More Than Expected turn-ins are only possible before 24814 (first copy), the 24814 turn-in and
--   25073 after it (second copy).
-- * The smoke bunny likewise: Legion's 240749 takes 49414, a new bunny on the same spot 49415 (TDB 309030 / 397120).
-- * The figures: template addons 38938 / 38953 / 38939 aura 78718 Generic Quest Invisibility 8 (type 16; nothing detects it)
--   as TDB; the scene shows them with 49414 / 49415 and hides them again. Legion's sniffed figure spawns 80877 (38938) and 80876
--   (38953) stay; the Thrall figure gets the TDB 397121 spot. Their Flight rows (hanging in the smoke above the brazier, the MoP
--   user report of 2026-11-24) are 2026_12_03_87.
-- * Texts from TDB 12.1.0 (broadcast ids, sounds, emotes); Vol'jin's 15 lines go to groups 4-18 because Legion keeps its own
--   group 3 row on 38966 (a timer row no AI plays). Menu 11112's option from TDB 12.1.0 (Legion had the menu, not the option;
--   the client shows broadcast text 38911 in its own locale).
-- Replay options gated as TDB 12.1.0 (conditions below).
-- Ours (as MoP d4ed8fea / e9571ab6): racemask 0 on 73147 / 73148 where the TDB has 128 (troll): every Horde race does this
-- chain, and with 128 a non-troll would never see Vol'jin in his hut (no 25064, no turn-ins). Gameobjects cannot be made
-- invisible in Legion: both braziers (202434 for the Garrosh scene, 202444 for Thrall's) stay on their shared spot and the
-- scene lights its own.
-- Overwrites: creature_template_addon 38938 / 38953 auras '' -> '78718' (bytes kept); creature_template 38966 ScriptName ''.
-- New: creature_addon 80874 / 240749 (their template addon columns plus the layer aura), spawns 146975700-146975702.
UPDATE `creature_template_addon` SET `auras` = '78718' WHERE `entry` IN (38938, 38953);
DELETE FROM `creature_template_addon` WHERE `entry` = 38939;
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(38939, 0, 0, 65536, 1, 0, '78718');

UPDATE `creature_template` SET `ScriptName` = 'npc_echo_isles_voljin_vision' WHERE `entry` = 38966;

DELETE FROM `creature` WHERE `guid` IN (146975700, 146975701, 146975702);
INSERT INTO `creature` (`guid`, `id`, `map`, `zoneId`, `areaId`, `spawnMask`, `phaseMask`, `PhaseId`, `modelid`, `equipment_id`, `position_x`, `position_y`, `position_z`, `orientation`, `spawntimesecs`, `spawndist`, `MovementType`) VALUES
(146975700, 38966, 1, 6453, 4866, 1, 1, '', 0, 0, -1318.08, -5603.77, 23.8027, 3.97935, 120, 0, 0),
(146975701, 38003, 1, 6453, 4866, 1, 1, '', 0, 0, -1322.48, -5608.93, 25.0355, 3.97935, 120, 0, 0),
(146975702, 38939, 1, 6453, 4866, 1, 1, '', 0, 0, -1323.31, -5609.90, 25.3050, 0.925025, 120, 0, 0);

DELETE FROM `creature_addon` WHERE `guid` IN (80874, 146975700, 240749, 146975701);
INSERT INTO `creature_addon` (`guid`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(80874, 0, 0, 65536, 1, 0, '49414'),
(146975700, 0, 0, 65536, 1, 0, '49415'),
(240749, 0, 0, 0, 1, 0, '49414'),
(146975701, 0, 0, 0, 1, 0, '49415');

DELETE FROM `spell_area` WHERE `spell` IN (73147, 73148) AND `area` IN (4865, 4866, 4875);
INSERT INTO `spell_area` (`spell`, `area`, `quest_start`, `quest_end`, `aura_spell`, `racemask`, `classmask`, `active_event`, `gender`, `autocast`, `quest_start_status`, `quest_end_status`) VALUES
(73147, 4865, 0, 24814, 0, 0, 0, 0, 2, 1, 0, 1),
(73147, 4866, 0, 24814, 0, 0, 0, 0, 2, 1, 0, 1),
(73147, 4875, 0, 24814, 0, 0, 0, 0, 2, 1, 0, 1),
(73148, 4865, 24814, 0, 0, 0, 0, 0, 2, 1, 66, 0),
(73148, 4866, 24814, 0, 0, 0, 0, 0, 2, 1, 66, 0),
(73148, 4875, 24814, 0, 0, 0, 0, 0, 2, 1, 66, 0);

DELETE FROM `gossip_menu_option` WHERE `MenuID` = 11112 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(11112, 0, 0, 'Can you tell me of the time when the Darkspear left Orgrimmar, Vol\'jin?  I need to see Garrosh\'s actions for myself.', 38911, 0, 0, 0, 0, '', 0, 0);

-- The replay options as TDB 12.1.0: 11112/0 once any More Than Expected is rewarded (nine OR groups), 11127/0 once 24814 is
-- rewarded, so the hand-in scene can't be pre-empted. TDB writes them as QUESTSTATE 47 mask 64; Legion's 47 is TERRAIN_SWAP,
-- so they are CONDITION_QUESTREWARDED (8). Legion had no conditions on either menu.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` IN (11112, 11127) AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11112, 0, 0, 0, 8, 0, 24643, 0, 0, 0, 0, '', 'Vol''jin - Garrosh vision replay once a More Than Expected is rewarded'),
(15, 11112, 0, 0, 1, 8, 0, 24755, 0, 0, 0, 0, '', 'Vol''jin - Garrosh vision replay once a More Than Expected is rewarded'),
(15, 11112, 0, 0, 2, 8, 0, 24763, 0, 0, 0, 0, '', 'Vol''jin - Garrosh vision replay once a More Than Expected is rewarded'),
(15, 11112, 0, 0, 3, 8, 0, 24775, 0, 0, 0, 0, '', 'Vol''jin - Garrosh vision replay once a More Than Expected is rewarded'),
(15, 11112, 0, 0, 4, 8, 0, 24781, 0, 0, 0, 0, '', 'Vol''jin - Garrosh vision replay once a More Than Expected is rewarded'),
(15, 11112, 0, 0, 5, 8, 0, 24787, 0, 0, 0, 0, '', 'Vol''jin - Garrosh vision replay once a More Than Expected is rewarded'),
(15, 11112, 0, 0, 6, 8, 0, 24769, 0, 0, 0, 0, '', 'Vol''jin - Garrosh vision replay once a More Than Expected is rewarded'),
(15, 11112, 0, 0, 7, 8, 0, 26277, 0, 0, 0, 0, '', 'Vol''jin - Garrosh vision replay once a More Than Expected is rewarded'),
(15, 11112, 0, 0, 8, 8, 0, 31163, 0, 0, 0, 0, '', 'Vol''jin - Garrosh vision replay once a More Than Expected is rewarded'),
(15, 11127, 0, 0, 0, 8, 0, 24814, 0, 0, 0, 0, '', 'Vol''jin - Thrall vision replay once An Ancient Enemy is rewarded');

DELETE FROM `creature_text` WHERE `CreatureID` = 38966 AND `GroupID` BETWEEN 4 AND 18;
DELETE FROM `creature_text` WHERE `CreatureID` IN (38938, 38953, 38939);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(38938, 0, 0, 'Don\'t talk back to me, troll.  You know who was left in charge here.  Haven\'t you stopped to ask yourself why Thrall chose me instead of you?', 12, 0, 100, 25, 0, 20508, 38897, 0, 0, 0, 'Vision of Garrosh Hellscream - Garrosh vision'),
(38938, 1, 0, 'You are lucky that I don\'t gut you right here, whelp.  You are foolish to think that you can speak to your Warchief in such ways.', 12, 0, 100, 5, 0, 20512, 38903, 0, 0, 0, 'Vision of Garrosh Hellscream - Garrosh vision'),
(38938, 2, 0, 'And what exactly do you think that you are going to do about it?  Your threats are hollow.  Go slink away with the rest of your kind to the slums, I will endure your filth in my throne room no longer.', 12, 0, 100, 1, 0, 20509, 38904, 0, 0, 0, 'Vision of Garrosh Hellscream - Garrosh vision'),
(38938, 3, 0, 'You have sealed your fate, troll.', 12, 0, 100, 1, 0, 20510, 38901, 0, 0, 0, 'Vision of Garrosh Hellscream - Garrosh vision'),
(38938, 4, 0, '%s spits at Vol\'jin\'s feet.', 16, 0, 100, 0, 0, 0, 38906, 0, 0, 0, 'Vision of Garrosh Hellscream - Garrosh vision'),
(38939, 0, 0, 'Vol\'jin.  It\'s good to see you, brother.', 12, 0, 100, 1, 0, 20133, 42871, 0, 0, 0, 'Vision of Thrall - Thrall vision'),
(38939, 1, 0, 'Indeed.  Someone did try to kill me, but that is not my greatest concern at this moment.  The world itself calls for my aid.', 12, 0, 100, 1, 0, 20134, 38879, 0, 0, 0, 'Vision of Thrall - Thrall vision'),
(38939, 2, 0, 'Vol\'jin, I chose Garrosh because he has the strength to lead our people in these trying times. ', 12, 0, 100, 1, 0, 20135, 38881, 0, 0, 0, 'Vision of Thrall - Thrall vision'),
(38939, 3, 0, 'For all my supposed wisdom, there have been moments that I\'ve barely been able to hold the Horde together. The Wrath Gate and Undercity displayed that clearly enough.', 12, 0, 100, 1, 0, 20136, 38883, 0, 0, 0, 'Vision of Thrall - Thrall vision'),
(38939, 4, 0, 'The Horde cries for a hero of old. An orc of true blood that will bow to no human and bear no betrayal. A warrior that will make our people proud again. Garrosh can be that hero.', 12, 0, 100, 1, 0, 20137, 38884, 0, 0, 0, 'Vision of Thrall - Thrall vision'),
(38939, 5, 0, 'I did not make this decision lightly, Vol\'jin. I know our alliances will suffer for it. I know the Horde will be irreversibly changed. But I made this choice with confidence that Garrosh is exactly what the Horde needs.', 12, 0, 100, 1, 0, 20138, 43775, 0, 0, 0, 'Vision of Thrall - Thrall vision'),
(38939, 6, 0, 'I\'m trusting you and the other leaders to not let this divide our people. You are stronger than that.', 12, 0, 100, 1, 0, 20139, 43776, 0, 0, 0, 'Vision of Thrall - Thrall vision'),
(38939, 7, 0, 'Throm\'ka, old friend.', 12, 0, 100, 66, 0, 20147, 38888, 0, 0, 0, 'Vision of Thrall - Thrall vision'),
(38953, 0, 0, 'Dere be no question why, Garrosh.  He gave ya tha title because ya be Grom\'s son and because tha people be wantin\' a war hero.', 12, 0, 100, 5, 0, 20098, 38898, 0, 0, 0, 'Vision of Vol\'jin - Garrosh vision'),
(38953, 1, 0, 'I tink ya be even more like ya father den ya thought, even witout da demon blood.', 12, 0, 100, 1, 0, 20099, 43773, 0, 0, 0, 'Vision of Vol\'jin - Garrosh vision'),
(38953, 2, 0, 'Ya be no Warchief of mine.  Ya not earned my respect and I\'ll not be seein\' tha Horde destroyed by ya foolish thirst for war.', 12, 0, 100, 1, 0, 20100, 38899, 0, 0, 0, 'Vision of Vol\'jin - Garrosh vision'),
(38953, 3, 0, 'I know exactly what I\'ll be doin\' about it, son of Hellscream.  I\'ll watch and wait as ya people slowly become aware of ya ineptitude.  I\'ll laugh as dey grow ta despise ya as I do.', 12, 0, 100, 1, 0, 20101, 38900, 0, 0, 0, 'Vision of Vol\'jin - Garrosh vision'),
(38953, 4, 0, 'And when tha time comes dat ya failure is complete and ya \"power\" is meaningless, I will be dere to end ya rule swiftly and silently.', 12, 0, 100, 1, 0, 20102, 38905, 0, 0, 0, 'Vision of Vol\'jin - Garrosh vision'),
(38953, 5, 0, 'Ya will spend ya reign glancin\' over ya shoulda and fearin\' tha shadows, for when tha time comes and ya blood be slowly drainin\' out, ya will know exactly who fired tha arrow dat pierced ya black heart.\n', 12, 0, 100, 1, 0, 20103, 38944, 0, 0, 0, 'Vision of Vol\'jin - Garrosh vision'),
(38953, 6, 0, 'And you yours, \"Warchief.\"', 12, 0, 100, 1, 0, 20104, 38947, 0, 0, 0, 'Vision of Vol\'jin - Garrosh vision'),
(38966, 4, 0, 'I have sometin\' to show ya. It be easier to understand if ya see it yourself.', 12, 0, 100, 1, 0, 20097, 38892, 0, 0, 0, 'Vol\'jin - Garrosh vision'),
(38966, 5, 0, 'Tha Darkspear are \'ere because I led dem here.  Orgrimmar be no home as long as it be under Hellscream\'s hand. ', 12, 0, 100, 1, 0, 20105, 42869, 0, 0, 0, 'Vol\'jin - Garrosh vision'),
(38966, 6, 0, 'Still, I fear I was lettin\' my temper drive me ta bein\' rash. Thrall devoted himself to makin\' the Horde what it is, so I\'ve no eagerness to be leavin\' it on a whim.  Dis will be needin\' much more thought.', 12, 0, 100, 1, 0, 20106, 42870, 0, 0, 0, 'Vol\'jin - Garrosh vision'),
(38966, 7, 0, 'But dese be worries for older minds.  Ya still have much to learn.  Go help tha people of tha Darkspear.  I am sure we\'ll be speakin\' again real soon.', 12, 0, 100, 1, 0, 20107, 43774, 0, 0, 0, 'Vol\'jin - Garrosh vision'),
(38966, 8, 0, 'Tha Sea Witch is dead, our home is reclaimed, but our future still be uncertain.', 12, 0, 100, 1, 0, 20108, 38876, 0, 0, 0, 'Vol\'jin - Thrall vision'),
(38966, 9, 0, 'I\'ve no love for Garrosh, dat much is sure, but leavin\' tha Horde is not a decision I be takin\' lightly.', 12, 0, 100, 1, 0, 20109, 38878, 0, 0, 0, 'Vol\'jin - Thrall vision'),
(38966, 10, 0, 'Dere\'s only one with tha answers I seek. Ya can stay and watch if ya like.', 12, 0, 100, 1, 0, 20110, 38877, 0, 0, 0, 'Vol\'jin - Thrall vision'),
(38966, 11, 0, 'Thrall!  I am glad ya be well.  Dere were rumors otherwise.', 12, 0, 100, 1, 0, 20111, 38880, 0, 0, 0, 'Vol\'jin - Thrall vision'),
(38966, 12, 0, 'I must beg ya council, my friend.  I can\'t be standin\' by Garrosh while he be turnin\' our people against each other for tha sake of war.  My respect for you does not extend to dis new Horde... I am tinkin\' of leadin\' my people away.', 12, 0, 100, 1, 0, 20112, 38882, 0, 0, 0, 'Vol\'jin - Thrall vision'),
(38966, 13, 0, 'I understand, brotha. I will tink on this and be troublin\' ya no furtha. You have a world to be savin\'.', 12, 0, 100, 6, 0, 20113, 38885, 0, 0, 0, 'Vol\'jin - Thrall vision'),
(38966, 14, 0, 'Ya be strong and proud, youngblood.  Tha Darkspear will be honored ta have you fight beside d\'em.', 12, 0, 100, 1, 0, 20114, 38887, 0, 0, 0, 'Vol\'jin - Thrall vision'),
(38966, 15, 0, 'Dese be dark times, but our people will be stayin\' with tha Horde for tha good of all.  ', 12, 0, 100, 1, 0, 20115, 38889, 0, 0, 0, 'Vol\'jin - Thrall vision'),
(38966, 16, 0, 'Thrall\'s words be true. Dey always be. The Horde is much more den a few old, stubborn leaders and a handful of heroes from Northrend. The people be cryin\' Garrosh\'s name... at least for now.', 12, 0, 100, 1, 0, 20116, 38890, 0, 0, 0, 'Vol\'jin - Thrall vision'),
(38966, 17, 0, 'Still, I be hopin\' Thrall will return to us one day. Tha future right now be lookin\' very grim... and very bloody.', 12, 0, 100, 1, 0, 20117, 43777, 0, 0, 0, 'Vol\'jin - Thrall vision'),
(38966, 18, 0, 'Go now. Make tha Darkspear proud. Dere are many wars ahead of us, an\' I\'m sure ya be havin\' a part to play in all of dem.', 12, 0, 100, 1, 0, 20118, 43778, 0, 0, 0, 'Vol\'jin - Thrall vision');
