-- Searing Gorge, Midsummer: the Ice Stone 188146 sees its own Frigid Lieutenant before it summons another.
-- Legion (file _61): each stone's summon row is held back while a Lieutenant stands within 50 yd of the player (Legion's own
-- condition on 188145, copied to 188146/188147). 188146 (25945201, -6649.22 -682.24) summons at the TDB's point (-6607.44
-- -648.12), 54 yd away, so a player at that stone never sees his own Lieutenant within 50 yd; only the 120 s cooldown holds it.
-- The stones' positions are LoA's (no TDB spawn of 188145-188147); the summon points are the TDB's (action lists 18814500-700).
-- Ours: 188146's radius 50 -> 60 yd (its point plus 6 yd).
-- Legion rows overwritten: none (the condition row is file _61's).
UPDATE `conditions` SET `ConditionValue2`=60 WHERE `SourceTypeOrReferenceId`=22 AND `SourceGroup`=1 AND `SourceEntry`=188146 AND `SourceId`=1 AND `ConditionTypeOrReference`=29 AND `ConditionValue1`=26214;
