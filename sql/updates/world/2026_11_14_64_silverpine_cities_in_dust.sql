-- Silverpine Forest, Cities in Dust (27601): march with Sylvanas across the Battlefront to the Greymane Wall.
-- Its objective, Cities in Dust Quest Credit (46019), is given only by the spell Cities in Dust (85952), which nothing cast, and
-- Sylvanas at the Forsaken Front (45617) had no gossip menu at all (gossip_menu_id 0, menu 11823 without options), no AI and no
-- script in Legion, so the quest could not be completed and Empire of Dirt behind it neither.
-- Her menu 11823 now offers broadcast_text 46257 ("Accompany Lady Sylvanas Windrunner across the Battlefront.") while the quest is in
-- progress; Legion's DB2Manager::GetBroadcastTextValue falls back to the female-only text for male players and gives the frFR text, so
-- the option keeps its broadcast id (MoP wrote the text without it). Choosing it starts the march (npc_silverpine_sylvanas_forsaken_
-- front_finale casts Summon Sylvanas, 85864): her actor 46026 (npc_silverpine_sylvanas_cities_in_dust) brings Cromush and the three
-- val'kyr, sings Song of Sylvanas (85874) and marches with the player to the wall, where the finale of broadcast_text 46139-46227
-- plays (speakers as on warcraft.wiki.gg; the route, spots, timings and played fight are MoP's own, nothing was sniffed) and the
-- player is credited. Texts carry their broadcast ids, so their frFR versions come from broadcast_text_locale.
-- Godfrey's actor (46028) gets vehicle 1170 (one seat, in the 7.3.5 Vehicle data; MoP's template has it, Legion's had 0) to carry
-- Lorna. The val'kyr hover (anim tier 2 in bytes1 byte 3, as MoP's template addons;
-- Ambermill's val'kyr use the same).
-- Replaced Legion row: smart_scripts 46034 id 0 (Agatha, on being summoned the summoner casts Death Walk 85451: UWOW used this Cities
-- in Dust Agatha as the Agatha of Rise, Forsaken, whose Death Walk lets the player walk on Lordamere Lake; that quest's own Agatha is
-- the Rear Guard port's, and Death Walk has nothing to do with this scene); the actor script replaces her AI.
-- Raise Forsaken (85950) gets its own script here (picks the val'kyr's own player's Sylvanas); Rise, Godfrey's Raise Forsaken (85197)
-- is bound by the Forward Command port.
-- Not ported from MoP: spell_target_position and spell_script_names of the actor summons 85877, 85878, 85925-85927 (Legion's
-- SpellScript has no OnDestinationTargetSelect hook, so the script summons those actors itself, on the ground), and MoP's deletes of
-- its static finale spawns (guid-keyed; Legion has no spawn of 46027, 46029, 46030 or 46036, and Legion's creature_addon rows
-- 373751/373753-373755 belong to unrelated spawns) and of Walden 46029's SmartAI (Legion has none).
UPDATE `creature_template` SET `gossip_menu_id` = 11823, `AIName` = '', `ScriptName` = 'npc_silverpine_sylvanas_forsaken_front_finale' WHERE `entry` = 45617;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_sylvanas_cities_in_dust' WHERE `entry` = 46026;
UPDATE `creature_template` SET `AIName` = '', `ScriptName` = 'npc_silverpine_cities_in_dust_actor' WHERE `entry` IN (46027, 46028, 46029, 46030, 46031, 46032, 46033, 46034, 46035, 46036);
UPDATE `creature_template` SET `VehicleId` = 1170 WHERE `entry` = 46028;
DELETE FROM `smart_scripts` WHERE `entryorguid` = 46034 AND `source_type` = 0 AND `id` = 0;

DELETE FROM `gossip_menu_option` WHERE `MenuID` = 11823 AND `OptionID` = 0;
INSERT INTO `gossip_menu_option` (`MenuID`, `OptionID`, `OptionNpc`, `OptionText`, `OptionBroadcastTextID`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`, `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`) VALUES
(11823, 0, 0, 'Accompany Lady Sylvanas Windrunner across the Battlefront.', 46257, 0, 0, 0, 0, '', 0, 0);

-- MoP's QUESTSTATE 27601 mask 8 (incomplete) is Legion's CONDITION_QUESTTAKEN (9, status INCOMPLETE)
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 15 AND `SourceGroup` = 11823 AND `SourceEntry` = 0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`, `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`, `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(15, 11823, 0, 0, 0, 9, 0, 27601, 0, 0, 0, 0, '', 'Lady Sylvanas Windrunner - march option while Cities in Dust is in progress'),
(15, 11823, 0, 0, 0, 31, 1, 3, 45617, 0, 0, 0, '', 'Lady Sylvanas Windrunner - march option only on the Sylvanas after Rise, Godfrey (menu 11823 is shared on MoP)');

DELETE FROM `spell_script_names` WHERE `spell_id` IN (85874, 85944, 85950);
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(85874, 'spell_silverpine_song_of_sylvanas'),
(85944, 'spell_silverpine_execution'),
(85950, 'spell_silverpine_raise_forsaken_cities_in_dust');

DELETE FROM `creature_template_addon` WHERE `entry` IN (46032, 46033, 46034);
INSERT INTO `creature_template_addon` (`entry`, `path_id`, `mount`, `bytes1`, `bytes2`, `emote`, `auras`) VALUES
(46032, 0, 0, 33554432, 1, 0, ''),
(46033, 0, 0, 33554432, 1, 0, ''),
(46034, 0, 0, 33554432, 1, 0, '');

DELETE FROM `creature_text` WHERE `CreatureID` IN (46026, 46028, 46031, 46032, 46033, 46034, 46035, 46036);
INSERT INTO `creature_text` (`CreatureID`, `GroupID`, `ID`, `Text`, `Type`, `Language`, `Probability`, `Emote`, `Duration`, `Sound`, `BroadcastTextID`, `MinTimer`, `MaxTimer`, `SpellID`, `comment`) VALUES
(46026, 0, 0, 'Onward, $n! We will beat back the Alliance dogs and secure Lordaeron for the Forsaken! For the Horde!', 12, 0, 100, 0, 0, 0, 46139, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 1, 0, 'I will leave your cities in dust and your lives in ruin!', 14, 0, 100, 0, 0, 0, 46141, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 2, 0, 'Lay down your arms and surrender!', 14, 0, 100, 0, 0, 0, 46142, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 3, 0, 'Look at them, $p. They scurry like rats, veering headlong to their doom. Surely Crowley and Bloodfang can see the futility in this!', 12, 0, 100, 0, 0, 0, 46143, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 4, 0, 'To the Greymane Wall! We will force their hand.', 12, 0, 100, 0, 0, 0, 46144, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 5, 0, 'Crowley, your forces have fallen before my mighty army. You have lost!', 14, 0, 100, 0, 0, 0, 46188, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 6, 0, 'You frivolously throw away the lives of your people while your own king sits atop his throne of lies, nary lifting a finger to help.', 12, 0, 100, 0, 0, 0, 46190, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 7, 0, 'Is Gilneas worth the lives that have been lost? The lives that will be lost? You cannot win.', 12, 0, 100, 0, 0, 0, 46191, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 8, 0, 'And your daughter? You could have saved her... You could have offered her your blood, yet you did not. Why?', 12, 0, 100, 0, 0, 0, 46194, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 9, 0, 'Nothing, yet...', 12, 0, 100, 0, 0, 0, 46196, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 10, 0, 'I now present you with a choice - a choice that I was never given.', 12, 0, 100, 0, 0, 0, 46197, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 11, 0, 'I offer you the life of Lorna for your unconditional surrender.', 12, 0, 100, 0, 0, 0, 46198, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 12, 0, 'Choose your next words wisely, Crowley. Deny me and she will serve me in undeath - forever.', 12, 0, 100, 0, 0, 0, 46199, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 13, 0, 'Bring her, Godfrey!', 14, 0, 100, 0, 0, 0, 46200, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 14, 0, 'Release her, Godfrey.', 12, 0, 100, 0, 0, 0, 46206, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 15, 0, 'Now leave here, Crowley, and never return.', 12, 0, 100, 0, 0, 0, 46208, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 16, 0, 'Lordaeron belongs to the Forsaken.', 12, 0, 100, 0, 0, 0, 46209, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 17, 0, 'SOLDIERS OF THE HORDE! WE ARE VICTORIOUS! LORDAERON IS W...', 14, 0, 100, 0, 0, 0, 46211, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 18, 0, '%s dies.', 16, 0, 100, 0, 0, 0, 46212, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 19, 0, 'I saw... only darkness.', 12, 0, 100, 0, 0, 0, 46224, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 20, 0, 'And as I drifted towards nothingness, a brilliant light appeared, then another, and another... My dear val''kyr.', 12, 0, 100, 0, 0, 0, 46225, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 21, 0, 'I know now - beyond a shadow of a doubt - that the val''kyr are our future.', 12, 0, 100, 0, 0, 0, 46226, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46026, 22, 0, 'We will never stop fighting for Lordaeron. Never...', 12, 0, 100, 0, 0, 0, 46227, 0, 0, 0, 'Lady Sylvanas Windrunner - Cities in Dust'),
(46036, 0, 0, 'It''s not over, Sylvanas. Not yet.', 12, 0, 100, 0, 0, 0, 46189, 0, 0, 0, 'Lord Darius Crowley - Cities in Dust'),
(46036, 1, 0, 'We will die trying!', 12, 0, 100, 0, 0, 0, 46193, 0, 0, 0, 'Lord Darius Crowley - Cities in Dust'),
(46036, 2, 0, 'LORNA? What... Where is she!? What have you done to her!?', 12, 0, 100, 0, 0, 0, 46195, 0, 0, 0, 'Lord Darius Crowley - Cities in Dust'),
(46036, 3, 0, 'GODFREY! You deceitful maggot!', 12, 0, 100, 0, 0, 0, 46203, 0, 0, 0, 'Lord Darius Crowley - Cities in Dust'),
(46036, 4, 0, 'Lorna... I... Release her. I will sound the retreat.', 12, 0, 100, 0, 0, 0, 46204, 0, 0, 0, 'Lord Darius Crowley - Cities in Dust'),
(46036, 5, 0, 'Forgive me, daughter...', 12, 0, 100, 0, 0, 0, 46210, 0, 0, 0, 'Lord Darius Crowley - Cities in Dust'),
(46035, 0, 0, 'You can''t be serious, Crowley. You miserable bastard!', 12, 0, 100, 0, 0, 0, 46205, 0, 0, 0, 'Packleader Ivar Bloodfang - Cities in Dust'),
(46028, 0, 0, 'Hello, old friend!', 12, 0, 100, 0, 0, 0, 46202, 0, 0, 0, 'Lord Godfrey - Cities in Dust'),
(46028, 1, 0, 'Of course, mistress.', 12, 0, 100, 0, 0, 0, 46207, 0, 0, 0, 'Lord Godfrey - Cities in Dust'),
(46028, 2, 0, 'Something that should have been done a long time ago, you filthy animal.', 12, 0, 100, 0, 0, 0, 46214, 0, 0, 0, 'Lord Godfrey - Cities in Dust'),
(46028, 3, 0, 'Gilneas belongs to me, and so soon will the rest of Lordaeron!', 12, 0, 100, 0, 0, 0, 46215, 0, 0, 0, 'Lord Godfrey - Cities in Dust'),
(46028, 4, 0, 'NOW JOIN YOUR MISTRESS IN DEATH!', 12, 0, 100, 0, 0, 0, 46216, 0, 0, 0, 'Lord Godfrey - Cities in Dust'),
(46028, 5, 0, 'FALL BACK, BROTHERS! TO SHADOWFANG!', 14, 0, 100, 0, 0, 0, 46217, 0, 0, 0, 'Lord Godfrey - Cities in Dust'),
(46028, 6, 0, 'This land will quiver and shake in the wake of our destruction!', 14, 0, 100, 0, 0, 0, 46218, 0, 0, 0, 'Lord Godfrey - Cities in Dust'),
(46031, 0, 0, 'WHAT HAVE YOU DONE, GODFREY!', 12, 0, 100, 0, 0, 0, 46213, 0, 0, 0, 'High Warlord Cromush - Cities in Dust'),
(46031, 1, 0, 'Fix her... FIX HER!', 12, 0, 100, 0, 0, 0, 46219, 0, 0, 0, 'High Warlord Cromush - Cities in Dust'),
(46034, 0, 0, 'We are bound to her, sisters...', 12, 0, 100, 0, 0, 0, 46220, 0, 0, 0, 'Agatha - Cities in Dust'),
(46032, 0, 0, 'It will destroy us, sister...', 12, 0, 100, 0, 0, 0, 46221, 0, 0, 0, 'Arthura - Cities in Dust'),
(46032, 1, 0, 'Then let it be done.', 12, 0, 100, 0, 0, 0, 46223, 0, 0, 0, 'Arthura - Cities in Dust'),
(46033, 0, 0, 'It is our sacred duty. The pact was sealed, the bargain made...', 12, 0, 100, 0, 0, 0, 46222, 0, 0, 0, 'Daschla - Cities in Dust');
