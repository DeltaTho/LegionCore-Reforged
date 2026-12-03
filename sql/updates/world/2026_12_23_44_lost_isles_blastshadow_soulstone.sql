-- The Lost Isles (25123 Throw It On the Ground!): Blastshadow's Soulstone (73702) can only be used on his corpse.
-- Legion has the entry condition (13 / 73702, target 39194) but no alive check, so it worked on a living Blastshadow.
-- Source 17 ConditionTarget 1 is the spell's object target (Spell::CheckCast); 73702 has SPELL_ATTR2_CAN_TARGET_DEAD.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 17 AND `SourceGroup` = 0 AND `SourceEntry` = 73702 AND `ConditionTypeOrReference` = 36;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,73702,0,0,36,1,0,0,0,1,0,'','Blastshadow''s Soulstone - only on a dead target (his corpse)');
