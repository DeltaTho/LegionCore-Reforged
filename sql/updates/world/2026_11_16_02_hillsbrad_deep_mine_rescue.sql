-- Hillsbrad Foothills, Deep Mine Rescue (28156): Dumass follows the player out of the Azurelode Mine to Captain Keyton.
-- Legion: the quest has no objectives and SpecialFlags 0, so it completed on accept (Player::CanCompleteQuest: no objective to
-- miss) and Dumass stayed webbed and silent.
-- Now (MoP 2026_11_02_00, npc_hillsbrad_dumass): accepting summons a freed Dumass who follows the player, goes for webbed humans
-- (his first hit breaks their Paralytic Poison), and completes the quest at Captain Keyton; the webbed spawn stays the giver and
-- gives a new Dumass to a player whose escort was lost while the quest stayed open. SpecialFlags 2 (exploration or event): only
-- the script completes it.
-- Sourced: the story (warcraft.wiki.gg, 4.0.3), every line (BroadcastText 48057-48075, 48061; their frFR texts are in
-- broadcast_text_locale). Ours: the script, which line goes when (except the accept lines and the Keyton scene), timings, ranges,
-- failing the quest.
-- The web (Paralytic Poison 87969) moves from the template addon to the spawn's addon (Legion guid 130919, the only Dumass,
-- matched by entry and position -794.3,68.8), so the summoned escort (same entry) is not webbed and an evade (which reloads the
-- template addon) does not web him again. Legion had no addon row for 130919; the template row keeps its other values.
UPDATE `creature_template` SET `AIName`='', `ScriptName`='npc_hillsbrad_dumass' WHERE `entry`=47681;

UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=47681;
DELETE FROM `creature_addon` WHERE `guid`=130919;
INSERT INTO `creature_addon` (`guid`,`path_id`,`mount`,`bytes1`,`bytes2`,`emote`,`auras`)
SELECT 130919,0,0,0,1,0,'87969' FROM `creature` WHERE `guid`=130919 AND `id`=47681;

UPDATE `quest_template_addon` SET `SpecialFlags`=2 WHERE `ID`=28156;

DELETE FROM `creature_text` WHERE `CreatureID`=47681 AND `GroupID` BETWEEN 0 AND 6;
DELETE FROM `creature_text` WHERE `CreatureID`=47554 AND `GroupID`=0;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(47681,0,0,'THANKS! HI! LET''S ROUND UP SOME HUMANS FOR THE CAPTAIN!',12,0,100,0,0,0,48057,0,0,0,'Dumass - Deep Mine Rescue, accepted'),
(47681,1,0,'Escort Dumass out of the mine safely. Keep Dumass away from webbed humans.',42,0,100,0,0,0,48058,0,0,0,'Dumass - Deep Mine Rescue, accepted (to the player)'),
(47681,2,0,'THIS IS EASY! YES!',12,0,100,0,0,0,48064,0,0,0,'Dumass - Deep Mine Rescue, following'),
(47681,2,1,'HOW DID ALL THESE PEOPLE GET IN HERE?!?',12,0,100,0,0,0,48066,0,0,0,'Dumass - Deep Mine Rescue, following'),
(47681,2,2,'I USED TO BE A FARMER!',12,0,100,0,0,0,48069,0,0,0,'Dumass - Deep Mine Rescue, following'),
(47681,2,3,'THESE HUMANS LOOK DANGEROUS!',12,0,100,0,0,0,48071,0,0,0,'Dumass - Deep Mine Rescue, following'),
(47681,2,4,'THANKS FOR RESCUING ME!',12,0,100,0,0,0,48072,0,0,0,'Dumass - Deep Mine Rescue, following'),
(47681,2,5,'WHEN I WOKE UP I SAW THE BANSHEE QUEEN TALKING TO A BIG BROWN ORC!',12,0,100,0,0,0,48073,0,0,0,'Dumass - Deep Mine Rescue, following'),
(47681,2,6,'WHO ARE OUR FRIENDS?',12,0,100,0,0,0,48074,0,0,0,'Dumass - Deep Mine Rescue, following'),
(47681,2,7,'WERE YOU IN SILVERPINE WHEN THE BANSHEE QUEEN KILLED ALL OF THE WORGEN!?',12,0,100,0,0,0,48075,0,0,0,'Dumass - Deep Mine Rescue, following'),
(47681,3,0,'BEAT THEM DOWN THEN KILL! THEN SHACKLE!',12,0,100,0,0,0,48063,0,0,0,'Dumass - Deep Mine Rescue, goes for a webbed human'),
(47681,3,1,'HERE''S ONE!',12,0,100,0,0,0,48065,0,0,0,'Dumass - Deep Mine Rescue, goes for a webbed human'),
(47681,3,2,'THIS ONE IS ANGRY!',12,0,100,0,0,0,48067,0,0,0,'Dumass - Deep Mine Rescue, goes for a webbed human'),
(47681,3,3,'THERE''S ONE OVER THERE!',12,0,100,0,0,0,48070,0,0,0,'Dumass - Deep Mine Rescue, goes for a webbed human'),
(47681,4,0,'YAY! CAPTAIN I AM BACK! HOORAY!',12,0,100,0,0,0,48060,0,0,0,'Dumass - Deep Mine Rescue, at Captain Keyton'),
(47681,5,0,'TARREN MILL! OK! IS THAT IN THE BARRENS! I''M ON MY WAY! THANKS!',12,0,100,0,0,0,48062,0,0,0,'Dumass - Deep Mine Rescue, leaves for Tarren Mill'),
(47681,6,0,'WHAT''S TAKING SO LONG? I''M LEAVING! BYE!',12,0,100,0,0,0,48059,0,0,0,'Dumass - Deep Mine Rescue, escort failed'),
(47554,0,0,'Wow, yea, that''s great. I''m SO HAPPY to see that $P helped you out of the mine, postponing your tragic and inevitable death. Now why don''t you scurry along now. I hear Tarren Mill is looking for Forsaken just like you, Dumass.',12,0,100,0,0,0,48061,0,0,0,'Captain Keyton - Deep Mine Rescue, Dumass is back');
