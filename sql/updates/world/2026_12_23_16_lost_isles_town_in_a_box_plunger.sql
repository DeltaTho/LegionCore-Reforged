-- The Lost Isles, 14245 It's a Town-In-A-Box: only a player with the quest in the log can set off the plunger.
-- GO 201938 (type 22 SPELLCASTER) makes its user cast 68938 "Town-In-A-Box Plunger - Cover" on himself (GameObject::Use:
-- spellCaster stays the user for type 22, spellCaster->CastSpell(user, ...)), untriggered, so Spell::CheckCast checks the
-- spell's conditions with the player as caster (ConditionTarget 0). Without one, any player in phase 2/4/8 who reached the
-- pile was launched with a parachute (68935).
-- As MoP (incomplete: once the push has credited him, the plunger refuses).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceEntry` = 68938;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,68938,0,0,9,0,14245,0,0,0,0,'','Town-In-A-Box Plunger - Cover: only for a player with It''s a Town-In-A-Box in the log, incomplete');
