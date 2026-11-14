-- Tirisfal Glades: Lieutenant Gebler's third line in A Daughter's Embrace reads "He had hoped", not "He head hoped"
-- Sourced: TDB 4.4.2 creature_text 39002 group 2: the corrected text, BroadcastTextID 38997 (between his other lines'
-- 38993, 38995 and 38998, which Legion already uses) and emote 1 (talk). Legion had the typo, BroadcastTextID 0 and no emote.
UPDATE `creature_text` SET `Text` = 'The High Priest sends his regrets. He had hoped that one day you would be a powerful weapon against our enemies.', `BroadcastTextID` = 38997, `Emote` = 1
WHERE `CreatureID` = 39002 AND `GroupID` = 2 AND `ID` = 0;
