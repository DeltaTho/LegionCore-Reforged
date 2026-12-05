-- Lost Isles: Trade Prince Gallywix on the crash-site beach (36403) says his "if it weren't for the meddling of ..." line
-- to a player who comes near instead of yelling it, so the line and its voice (sound 19590) carry only to players close to
-- him (ListenRange.Say, 40 yd on this realm) rather than 300 yd (ListenRange.Yell) along the whole shore.
-- User request 2026-12-05 (play test): "only audible when the player is in the immediate area around him". The trigger
-- is unchanged (SmartAI 36403 id 1: OOC line of sight 20 yd, 120 s cooldown, line to the invoker, from d4b62a50).
-- Overwrites Legion creature_text 36403/1/0 Type 14 (yell) -> 12 (say); nothing removed.
UPDATE `creature_text` SET `Type` = 12 WHERE `CreatureID` = 36403 AND `GroupID` = 1 AND `ID` = 0 AND `Type` = 14;
