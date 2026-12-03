-- Kezan: Life of the Party (14113 male / 14153 female) (triage KB1, draft KB1-D2).
--
-- 1. Partygoers 35175 / 35186 (MoP 2026_12_11_17 final state, ADAPT). Legion: any party action on any guest that is not
--    already happy (66916) gives the credit; guests have no need, no line, and stay happy until a 40 s timer clears it, so
--    a player can entertain the same guest again. Sourced: Wowhead 14113 2011-11-08 [+7] ("click on one, and it will tell
--    you what they want"), 14153 2011-01-08 [+4] (a wrong action does nothing), 2012-03-25 ("Nom, nom, nom!"); BT
--    40222-40226 (needs), 35417-35436 (replies). MoP's rows: on spawn one random need (aura 75042/44/46/48/50 + emote) said
--    every 60 s; the matching action (conditions on the need aura) removes it, makes the guest happy (66916) and says a reply;
--    happy -> credit 35175 to the player -> despawn 10 s. Ours (Legion): state emotes with SET_EMOTE_STATE (MoP played them
--    once with PLAY_EMOTE), respawn 120 s (TDB 12.1; Legion 300) since a credited guest despawns.
--    Removes Legion's 7 rows per entry (ids 0-6) and its 10 conditions on 66916: replaced as a whole.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (35175,35186) AND `source_type`=0;
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (3517501,3517502,3517503,3517504,3517505) AND `source_type`=9;
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35175,0,0,1,'',8,0,100,0,66909,0,0,0,0,28,75042,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - On Spellhit Bubbly - Remove Need'),
(35175,0,1,2,'',61,0,100,0,0,0,0,0,0,11,66916,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Cast Happy Partygoer'),
(35175,0,2,0,'',61,0,100,0,0,0,0,0,0,1,1,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Say Bubbly Reply'),
(35175,0,3,4,'',8,0,100,0,66910,0,0,0,0,28,75044,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - On Spellhit Bucket - Remove Need'),
(35175,0,4,5,'',61,0,100,0,0,0,0,0,0,11,66916,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Cast Happy Partygoer'),
(35175,0,5,0,'',61,0,100,0,0,0,0,0,0,1,3,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Say Bucket Reply'),
(35175,0,6,7,'',8,0,100,0,66911,0,0,0,0,28,75046,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - On Spellhit Dance - Remove Need'),
(35175,0,7,8,'',61,0,100,0,0,0,0,0,0,11,66916,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Cast Happy Partygoer'),
(35175,0,8,0,'',61,0,100,0,0,0,0,0,0,1,5,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Say Dance Reply'),
(35175,0,9,10,'',8,0,100,0,66912,0,0,0,0,28,75048,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - On Spellhit Fireworks - Remove Need'),
(35175,0,10,11,'',61,0,100,0,0,0,0,0,0,11,66916,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Cast Happy Partygoer'),
(35175,0,11,0,'',61,0,100,0,0,0,0,0,0,1,7,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Say Fireworks Reply'),
(35175,0,12,13,'',8,0,100,0,66913,0,0,0,0,28,75050,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - On Spellhit Hors D''oeuvres - Remove Need'),
(35175,0,13,14,'',61,0,100,0,0,0,0,0,0,11,66916,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Cast Happy Partygoer'),
(35175,0,14,0,'',61,0,100,0,0,0,0,0,0,1,9,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Say Hors D''oeuvres Reply'),
(35175,0,15,16,'',23,0,100,1,66916,1,0,0,0,33,35175,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Partygoer - Has Aura Happy - Kill Credit to the entertainer'),
(35175,0,16,0,'',61,0,100,0,0,0,0,0,0,41,10000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Despawn in 10 s'),
(35175,0,17,0,'',23,0,100,0,75042,1,60000,60000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Has Need Bubbly - Say Need'),
(35175,0,18,0,'',23,0,100,0,75044,1,60000,60000,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Has Need Bucket - Say Need'),
(35175,0,19,0,'',23,0,100,0,75046,1,60000,60000,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Has Need Dance - Say Need'),
(35175,0,20,0,'',23,0,100,0,75048,1,60000,60000,0,1,6,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Has Need Fireworks - Say Need'),
(35175,0,21,0,'',23,0,100,0,75050,1,60000,60000,0,1,8,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Has Need Hors D''oeuvres - Say Need'),
(35175,0,22,0,'',1,0,100,1,1000,10000,0,0,0,87,3517501,3517502,3517503,3517504,3517505,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Out of Combat (once per spawn) - Random Need'),
(35186,0,0,1,'',8,0,100,0,66909,0,0,0,0,28,75042,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - On Spellhit Bubbly - Remove Need'),
(35186,0,1,2,'',61,0,100,0,0,0,0,0,0,11,66916,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Cast Happy Partygoer'),
(35186,0,2,0,'',61,0,100,0,0,0,0,0,0,1,5,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Say Bubbly Reply'),
(35186,0,3,4,'',8,0,100,0,66910,0,0,0,0,28,75044,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - On Spellhit Bucket - Remove Need'),
(35186,0,4,5,'',61,0,100,0,0,0,0,0,0,11,66916,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Cast Happy Partygoer'),
(35186,0,5,0,'',61,0,100,0,0,0,0,0,0,1,6,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Say Bucket Reply'),
(35186,0,6,7,'',8,0,100,0,66911,0,0,0,0,28,75046,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - On Spellhit Dance - Remove Need'),
(35186,0,7,8,'',61,0,100,0,0,0,0,0,0,11,66916,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Cast Happy Partygoer'),
(35186,0,8,0,'',61,0,100,0,0,0,0,0,0,1,7,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Say Dance Reply'),
(35186,0,9,10,'',8,0,100,0,66912,0,0,0,0,28,75048,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - On Spellhit Fireworks - Remove Need'),
(35186,0,10,11,'',61,0,100,0,0,0,0,0,0,11,66916,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Cast Happy Partygoer'),
(35186,0,11,0,'',61,0,100,0,0,0,0,0,0,1,8,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Say Fireworks Reply'),
(35186,0,12,13,'',8,0,100,0,66913,0,0,0,0,28,75050,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - On Spellhit Hors D''oeuvres - Remove Need'),
(35186,0,13,14,'',61,0,100,0,0,0,0,0,0,11,66916,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Cast Happy Partygoer'),
(35186,0,14,0,'',61,0,100,0,0,0,0,0,0,1,9,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Say Hors D''oeuvres Reply'),
(35186,0,15,16,'',23,0,100,1,66916,1,0,0,0,33,35175,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Kezan Partygoer - Has Aura Happy - Kill Credit to the entertainer'),
(35186,0,16,0,'',61,0,100,0,0,0,0,0,0,41,10000,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Linked - Despawn in 10 s'),
(35186,0,17,0,'',23,0,100,0,75042,1,60000,60000,0,1,2,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Has Need Bubbly - Say Need'),
(35186,0,18,0,'',23,0,100,0,75044,1,60000,60000,0,1,1,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Has Need Bucket - Say Need'),
(35186,0,19,0,'',23,0,100,0,75046,1,60000,60000,0,1,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Has Need Dance - Say Need'),
(35186,0,20,0,'',23,0,100,0,75048,1,60000,60000,0,1,3,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Has Need Fireworks - Say Need'),
(35186,0,21,0,'',23,0,100,0,75050,1,60000,60000,0,1,4,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Has Need Hors D''oeuvres - Say Need'),
(35186,0,22,0,'',1,0,100,1,1000,10000,0,0,0,87,3517501,3517502,3517503,3517504,3517505,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Out of Combat (once per spawn) - Random Need'),
(3517501,9,0,0,'',0,0,100,0,0,0,0,0,0,11,75042,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Need Bubbly'),
(3517501,9,1,0,'',0,0,100,0,0,0,0,0,0,17,423,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Emote State Eat'),
(3517502,9,0,0,'',0,0,100,0,0,0,0,0,0,11,75044,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Need Bucket'),
(3517502,9,1,0,'',0,0,100,0,0,0,0,0,0,17,64,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Emote State Stun'),
(3517503,9,0,0,'',0,0,100,0,0,0,0,0,0,11,75046,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Need Dance'),
(3517503,9,1,0,'',0,0,100,0,0,0,0,0,0,17,10,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Emote State Dance'),
(3517504,9,0,0,'',0,0,100,0,0,0,0,0,0,11,75048,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Need Fireworks'),
(3517504,9,1,0,'',0,0,100,0,0,0,0,0,0,17,333,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Emote State Ready'),
(3517505,9,0,0,'',0,0,100,0,0,0,0,0,0,11,75050,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Need Hors D''oeuvres'),
(3517505,9,1,0,'',0,0,100,0,0,0,0,0,0,17,423,0,0,0,0,0,1,0,0,0,0,0,0,0,0,'Kezan Partygoer - Emote State Eat');
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=22 AND `SourceEntry` IN (35175,35186) AND `SourceId`=0;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(22,1,35175,0,0,1,1,75042,0,0,0,0,'','Kezan Partygoer: Bubbly only for a guest that wants a refill'),
(22,4,35175,0,0,1,1,75044,0,0,0,0,'','Kezan Partygoer: Bucket only for a guest that needs a bucket'),
(22,7,35175,0,0,1,1,75046,0,0,0,0,'','Kezan Partygoer: Dance only for a guest that wants to dance'),
(22,10,35175,0,0,1,1,75048,0,0,0,0,'','Kezan Partygoer: Fireworks only for a guest that wants fireworks'),
(22,13,35175,0,0,1,1,75050,0,0,0,0,'','Kezan Partygoer: Hors d''oeuvres only for a hungry guest'),
(22,1,35186,0,0,1,1,75042,0,0,0,0,'','Kezan Partygoer: Bubbly only for a guest that wants a refill'),
(22,4,35186,0,0,1,1,75044,0,0,0,0,'','Kezan Partygoer: Bucket only for a guest that needs a bucket'),
(22,7,35186,0,0,1,1,75046,0,0,0,0,'','Kezan Partygoer: Dance only for a guest that wants to dance'),
(22,10,35186,0,0,1,1,75048,0,0,0,0,'','Kezan Partygoer: Fireworks only for a guest that wants fireworks'),
(22,13,35186,0,0,1,1,75050,0,0,0,0,'','Kezan Partygoer: Hors d''oeuvres only for a hungry guest');
DELETE FROM `creature_text` WHERE `CreatureID` IN (35175,35186);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(35175,0,0,'I could really use a refill on my drink here.',12,0,100,0,0,0,40222,0,0,0,'Kezan Partygoer - need bubbly'),
(35175,1,0,'Thanks for the refill, $g sir : ma''am;!',12,0,100,0,0,0,35418,0,0,0,'Kezan Partygoer - bubbly reply'),
(35175,1,1,'A fresh glass of bubbly. Just what the doctor ordered, $n.',12,0,100,0,0,0,35417,0,0,0,'Kezan Partygoer - bubbly reply'),
(35175,1,2,'This sparkling white wine is delicious! Wherever did you get it?',12,0,100,0,0,0,35419,0,0,0,'Kezan Partygoer - bubbly reply'),
(35175,1,3,'I think this one will have to be my last. I''m driving home after the party.',12,0,100,0,0,0,35420,0,0,0,'Kezan Partygoer - bubbly reply'),
(35175,1,4,'Thanksh!',12,0,100,0,0,0,35421,0,0,0,'Kezan Partygoer - bubbly reply'),
(35175,2,0,'Ugh... I need a bucket!',12,0,100,0,0,0,40223,0,0,0,'Kezan Partygoer - need bucket'),
(35175,3,0,'I feel much better now...hic!',12,0,100,0,0,0,35422,0,0,0,'Kezan Partygoer - bucket reply'),
(35175,3,1,'Oh, my head hurtsh.',12,0,100,0,0,0,35423,0,0,0,'Kezan Partygoer - bucket reply'),
(35175,3,2,'Shorry about your shoes.',12,0,100,0,0,0,35424,0,0,0,'Kezan Partygoer - bucket reply'),
(35175,4,0,'If only I had someone to dance with.',12,0,100,0,0,0,40224,0,0,0,'Kezan Partygoer - need dance'),
(35175,5,0,'A disco ball?! Groovy!',12,0,100,0,0,0,35425,0,0,0,'Kezan Partygoer - dance reply'),
(35175,5,1,'How do you like my moves, $n?',12,0,100,0,0,0,35426,0,0,0,'Kezan Partygoer - dance reply'),
(35175,5,2,'We should totally have a pants-off dance-off!',12,0,100,0,0,0,35427,0,0,0,'Kezan Partygoer - dance reply'),
(35175,5,3,'Shake it like a goblinoid picture!',12,0,100,0,0,0,35428,0,0,0,'Kezan Partygoer - dance reply'),
(35175,6,0,'I love fireworks!',12,0,100,0,0,0,40225,0,0,0,'Kezan Partygoer - need fireworks'),
(35175,7,0,'Wow! That sure beats this puny, little sparkler!',12,0,100,0,0,0,35429,0,0,0,'Kezan Partygoer - fireworks reply'),
(35175,7,1,'You really stop at no expense, $n! Amazing!',12,0,100,0,0,0,35430,0,0,0,'Kezan Partygoer - fireworks reply'),
(35175,7,2,'Best... Party... Evar!',12,0,100,0,0,0,35431,0,0,0,'Kezan Partygoer - fireworks reply'),
(35175,7,3,'Woo hoo, fireworks! More, more!',12,0,100,0,0,0,35432,0,0,0,'Kezan Partygoer - fireworks reply'),
(35175,8,0,'This is delicious! Are there more hors d''oeuvres?',12,0,100,0,0,0,40226,0,0,0,'Kezan Partygoer - need food'),
(35175,9,0,'Thanks. I was almost out. So hungry!',12,0,100,0,0,0,35433,0,0,0,'Kezan Partygoer - food reply'),
(35175,9,1,'These are the most delicious hors d''oeurves I have ever tasted. You must share your recipe, $n!',12,0,100,0,0,0,35434,0,0,0,'Kezan Partygoer - food reply'),
(35175,9,2,'Finger licking good!',12,0,100,0,0,0,35435,0,0,0,'Kezan Partygoer - food reply'),
(35175,9,3,'Nom, nom, nom!',12,0,100,0,0,0,35436,0,0,0,'Kezan Partygoer - food reply'),
(35186,0,0,'If only I had someone to dance with.',12,0,100,0,0,0,40224,0,0,0,'Kezan Partygoer - need dance'),
(35186,1,0,'Ugh... I need a bucket!',12,0,100,0,0,0,40223,0,0,0,'Kezan Partygoer - need bucket'),
(35186,2,0,'I could really use a refill on my drink here.',12,0,100,0,0,0,40222,0,0,0,'Kezan Partygoer - need bubbly'),
(35186,3,0,'I love fireworks!',12,0,100,0,0,0,40225,0,0,0,'Kezan Partygoer - need fireworks'),
(35186,4,0,'This is delicious! Are there more hors d''oeuvres?',12,0,100,0,0,0,40226,0,0,0,'Kezan Partygoer - need food'),
(35186,5,0,'A fresh glass of bubbly. Just what the doctor ordered, $n.',12,0,100,0,0,0,35417,0,0,0,'Kezan Partygoer - bubbly reply'),
(35186,5,1,'Thanks for the refill, $g sir : ma''am;!',12,0,100,0,0,0,35418,0,0,0,'Kezan Partygoer - bubbly reply'),
(35186,5,2,'This sparkling white wine is delicious! Wherever did you get it?',12,0,100,0,0,0,35419,0,0,0,'Kezan Partygoer - bubbly reply'),
(35186,5,3,'I think this one will have to be my last. I''m driving home after the party.',12,0,100,0,0,0,35420,0,0,0,'Kezan Partygoer - bubbly reply'),
(35186,5,4,'Thanksh!',12,0,100,0,0,0,35421,0,0,0,'Kezan Partygoer - bubbly reply'),
(35186,6,0,'I feel much better now...hic!',12,0,100,0,0,0,35422,0,0,0,'Kezan Partygoer - bucket reply'),
(35186,6,1,'Oh, my head hurtsh.',12,0,100,0,0,0,35423,0,0,0,'Kezan Partygoer - bucket reply'),
(35186,6,2,'Shorry about your shoes.',12,0,100,0,0,0,35424,0,0,0,'Kezan Partygoer - bucket reply'),
(35186,7,0,'A disco ball?! Groovy!',12,0,100,0,0,0,35425,0,0,0,'Kezan Partygoer - dance reply'),
(35186,7,1,'How do you like my moves, $n?',12,0,100,0,0,0,35426,0,0,0,'Kezan Partygoer - dance reply'),
(35186,7,2,'We should totally have a pants-off dance-off!',12,0,100,0,0,0,35427,0,0,0,'Kezan Partygoer - dance reply'),
(35186,7,3,'Shake it like a goblinoid picture!',12,0,100,0,0,0,35428,0,0,0,'Kezan Partygoer - dance reply'),
(35186,8,0,'Wow! That sure beats this puny, little sparkler!',12,0,100,0,0,0,35429,0,0,0,'Kezan Partygoer - fireworks reply'),
(35186,8,1,'You really stop at no expense, $n! Amazing!',12,0,100,0,0,0,35430,0,0,0,'Kezan Partygoer - fireworks reply'),
(35186,8,2,'Best... Party... Evar!',12,0,100,0,0,0,35431,0,0,0,'Kezan Partygoer - fireworks reply'),
(35186,8,3,'Woo hoo, fireworks! More, more!',12,0,100,0,0,0,35432,0,0,0,'Kezan Partygoer - fireworks reply'),
(35186,9,0,'Thanks. I was almost out. So hungry!',12,0,100,0,0,0,35433,0,0,0,'Kezan Partygoer - food reply'),
(35186,9,1,'These are the most delicious hors d''oeurves I have ever tasted. You must share your recipe, $n!',12,0,100,0,0,0,35434,0,0,0,'Kezan Partygoer - food reply'),
(35186,9,2,'Finger licking good!',12,0,100,0,0,0,35435,0,0,0,'Kezan Partygoer - food reply'),
(35186,9,3,'Nom, nom, nom!',12,0,100,0,0,0,35436,0,0,0,'Kezan Partygoer - food reply');
-- 35175 is no gossip/quest NPC (Legion npcflag 3; TDB 12.1 and MoP 0): clicking a guest opened an empty dialog.
UPDATE `creature_template` SET `npcflag`=0 WHERE `entry`=35175;
UPDATE `creature` SET `spawntimesecs`=120 WHERE `id` IN (35175,35186) AND `map`=648 AND `spawntimesecs`=300;

-- 2. The party outfit (MoP 2026_12_11_91, ADAPT). Legion has no spell_area row for 66927 / 66928, so nobody wears the outfit
--    (and keeps his weapons). Sourced: TDB 4.4.2 / 12.1 spell_area area 4765, status 8, gender 1 / 0, autocast; Wowhead
--    2011-11-08 [+7]. Legion convention (quest_end 0, end status 11) as Legion's own 66908 rows.
DELETE FROM `spell_area` WHERE `spell` IN (66927,66928) AND `area`=4765 AND `quest_start` IN (14113,14153);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(66927,4765,14153,0,0,0,0,0,1,1,8,11),
(66928,4765,14113,0,0,0,0,0,0,1,8,11);

-- 3. "You're dressed to impress!" (MoP 2026_12_11_18 KB-3, ADAPT). Legion has the text on Candy (group 2, BT 35444) but no
--    row says it, and Chip has none. Private as on MoP: boss whisper (42) to the accepting player (Legion has no TextRange).
--    Chip's copy is ours (TDB: Candy only). New rows id 3 / 4 beside Legion's accept rows.
UPDATE `creature_text` SET `Type`=42 WHERE `CreatureID`=35053 AND `GroupID`=2 AND `ID`=0;
DELETE FROM `creature_text` WHERE `CreatureID`=35054 AND `GroupID`=2;
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(35054,2,0,'You''re dressed to impress! Use your new powers below to make your party guests happy!',42,0,100,0,0,0,35444,0,0,0,'Chip Endale - Life of the Party (female) boss whisper (ours; TDB has it on Candy only)');
DELETE FROM `smart_scripts` WHERE (`entryorguid`=35053 AND `source_type`=0 AND `id`=3) OR (`entryorguid`=35054 AND `source_type`=0 AND `id`=4);
INSERT INTO `smart_scripts` (`entryorguid`,`source_type`,`id`,`link`,`Difficulties`,`event_type`,`event_phase_mask`,`event_chance`,`event_flags`,`event_param1`,`event_param2`,`event_param3`,`event_param4`,`event_param5`,`action_type`,`action_param1`,`action_param2`,`action_param3`,`action_param4`,`action_param5`,`action_param6`,`target_type`,`target_param1`,`target_param2`,`target_param3`,`target_param4`,`target_x`,`target_y`,`target_z`,`target_o`,`comment`) VALUES
(35053,0,3,0,'',19,0,100,0,14113,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Candy Cane - On Quest 14113 Taken - Boss Whisper Line 2 (dressed to impress)'),
(35054,0,4,0,'',19,0,100,0,14153,0,0,0,0,1,2,0,0,0,0,0,7,0,0,0,0,0,0,0,0,'Chip Endale - On Quest 14153 Taken - Boss Whisper Line 2 (dressed to impress)');

-- 4. Life of the Party needs Do it Yourself (14070) rewarded (KP hand-off H-1; MoP and the 4.x chain: 14113/14153
--    PrevQuestID 14070). Legion gates them on 14109/14110 only, and 14070 (a side branch after 14071) can be skipped; its
--    phase-1 targets are gone for good once 14116 puts aura 59087 (bit 8) on the player. The level-3 class-quest gate of MoP
-- is not ported: the Kezan class quests were removed in 7.0.3 (KA1).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=19 AND `SourceGroup`=0 AND `SourceEntry` IN (14113,14153) AND `ConditionTypeOrReference`=8 AND `ConditionValue1`=14070;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(19,0,14113,0,0,8,0,14070,0,0,0,0,'','Life of the Party (male): Do it Yourself rewarded'),
(19,0,14153,0,0,8,0,14070,0,0,0,0,'','Life of the Party (female): Do it Yourself rewarded');
