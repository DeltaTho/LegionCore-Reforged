-- Arathi Highlands, Triage (6622): a wounded soldier the player bandages in Doctor Gregory Victor's tent says "I'm saved! Thank you,
-- doctor!" as he gets up and runs out.
-- Legion before: npc_injured_patient calls Talk(0) when the bandage lands, but Legion has no creature_text for the Horde patients
-- 12923-12925, so they stood up silently.
-- Sourced: broadcast text 8355 (enUS and frFR in hotfixes_legion; the core localizes from it) and the TDB 12.1 creature_text rows
-- of these entries (say, group 0). The same entries are also Twilight Highlands' static patients (zone 4922), who use the same line.
-- Insert-only (no Legion rows existed).
DELETE FROM `creature_text` WHERE `CreatureID` IN (12923,12924,12925);
INSERT INTO `creature_text` (`CreatureID`,`GroupID`,`ID`,`Text`,`Type`,`Language`,`Probability`,`Emote`,`Duration`,`Sound`,`BroadcastTextID`,`MinTimer`,`MaxTimer`,`SpellID`,`comment`) VALUES
(12923,0,0,'I''m saved! Thank you, doctor!',12,0,100,0,0,0,8355,0,0,0,'Injured Soldier'),
(12924,0,0,'I''m saved! Thank you, doctor!',12,0,100,0,0,0,8355,0,0,0,'Badly Injured Soldier'),
(12925,0,0,'I''m saved! Thank you, doctor!',12,0,100,0,0,0,8355,0,0,0,'Critically Injured Soldier');
DELETE FROM `creature_text_locale` WHERE `CreatureID` IN (12923,12924,12925) AND `Locale` = 'frFR';
INSERT INTO `creature_text_locale` (`CreatureID`,`GroupID`,`ID`,`Locale`,`Text`) VALUES
(12923,0,0,'frFR','Me voilà sur pieds ! Merci docteur !'),
(12924,0,0,'frFR','Me voilà sur pieds ! Merci docteur !'),
(12925,0,0,'frFR','Me voilà sur pieds ! Merci docteur !');
