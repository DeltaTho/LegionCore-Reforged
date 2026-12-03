-- Kezan: Kaja'Cola Balloon 37804 slogans (MoP 2026_12_11_29, PORT of the texts; triage KB1-D5).
-- Legion's 12 rows are machine-translated partygoer lines filed under the balloon ("This party lacks a bit of brilliant")
-- except group 3 (BT 37402). Legion's SmartAI says group 0 every 30-120 s. Sourced: BT 37401-37408. Visible only once KP
-- spawns the balloons (Legion has 0 spawns; TDB 12.1 2, MoP 9).
DELETE FROM `creature_text` WHERE `CreatureID`=37804;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(37804,0,0,'Drink Kaja''Cola!',12,0,100,0,0,0,37401,0,0,0,'Kaja''Cola Balloon'),
(37804,0,1,'All new Kaja''Cola! Now with 100 percent more ideas!',12,0,100,0,0,0,37402,0,0,0,'Kaja''Cola Balloon'),
(37804,0,2,'Take the Kaja''Cola Taste Test Challenge!',12,0,100,0,0,0,37403,0,0,0,'Kaja''Cola Balloon'),
(37804,0,3,'Kaja''Cola! It gives you IDEAS!',12,0,100,0,0,0,37404,0,0,0,'Kaja''Cola Balloon'),
(37804,0,4,'Kaja''Cola! Jinxy the Weasel says, Drink it... or else!',12,0,100,0,0,0,37405,0,0,0,'Kaja''Cola Balloon'),
(37804,0,5,'Kaja''Cola is a proud sponsor of the Bilgewater Buccaneers!',12,0,100,0,0,0,37406,0,0,0,'Kaja''Cola Balloon'),
(37804,0,6,'Kaja''Cola! When your tinkering has to be second to none!',12,0,100,0,0,0,37407,0,0,0,'Kaja''Cola Balloon'),
(37804,0,7,'Enjoy the refreshingly intelligent taste of all new Kaja''Cola!',12,0,100,0,0,0,37408,0,0,0,'Kaja''Cola Balloon');
