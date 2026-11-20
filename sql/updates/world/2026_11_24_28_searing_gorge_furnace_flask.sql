-- Searing Gorge, Heat That Just Don't Quit 27981: Furnace Flasks fill only from a living fire elemental (and Rasha'krak), which
-- shrinks when sampled.
-- Legion before [V]: 88418 Fill Furnace Flask (7.3.5 DB2: eff0 DUMMY on TARGET_UNIT_TARGET_ANY, eff1 CREATE_ITEM 62827 on the
-- caster, the same as 5.4.8) had no condition and no script: a flask filled from any unit (a critter, a party member, oneself).
-- Sourced: the four entries (quest text "the elementals gotta be alive"; wiki notes; Wowhead 2011-03-20 for Rasha'krak), the
-- shrink (wiki "shrink down to fun-size"; 2012-08-19), many flasks from one elemental after it resets (2012-09-02 [+22]).
-- Ours (MoP 92361ae1): 42824 Result: Shrink as the shrink (7.3.5 DB2 unchanged: MOD_SCALE -25), the other fire elementals refused,
-- and a shrunken elemental still fills a flask (the user's less-grindy rule; the 2010-12-04 reply had it refused as an invalid
-- target).
-- Legion: no ErrorType column; a failed ConditionTarget-1 condition answers SPELL_FAILED_BAD_TARGETS (Spell.cpp:6897-6915).
-- The script spell_searing_gorge_fill_furnace_flask is C++ (event brief in the dossier, row 68): ship both in one commit.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId`=17 AND `SourceEntry`=88418;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`,`SourceGroup`,`SourceEntry`,`SourceId`,`ElseGroup`,`ConditionTypeOrReference`,`ConditionTarget`,`ConditionValue1`,`ConditionValue2`,`ConditionValue3`,`NegativeCondition`,`ErrorTextId`,`ScriptName`,`Comment`) VALUES
(17,0,88418,0,0,31,1,3,5850,0,0,0,'','Fill Furnace Flask - target Blazing Elemental'),
(17,0,88418,0,0,36,1,0,0,0,0,0,'','Fill Furnace Flask - target alive'),
(17,0,88418,0,1,31,1,3,5852,0,0,0,'','Fill Furnace Flask - target Inferno Elemental'),
(17,0,88418,0,1,36,1,0,0,0,0,0,'','Fill Furnace Flask - target alive'),
(17,0,88418,0,2,31,1,3,5855,0,0,0,'','Fill Furnace Flask - target Magma Elemental'),
(17,0,88418,0,2,36,1,0,0,0,0,0,'','Fill Furnace Flask - target alive'),
(17,0,88418,0,3,31,1,3,47553,0,0,0,'','Fill Furnace Flask - target Rasha''krak'),
(17,0,88418,0,3,36,1,0,0,0,0,0,'','Fill Furnace Flask - target alive');
DELETE FROM `spell_script_names` WHERE `spell_id`=88418;
INSERT INTO `spell_script_names` (`spell_id`,`ScriptName`) VALUES (88418,'spell_searing_gorge_fill_furnace_flask');
