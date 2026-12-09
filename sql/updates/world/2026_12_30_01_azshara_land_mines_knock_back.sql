-- Azshara, Hand-me-downs (14469): a land mine throws you away from the mine and does no damage, and spares the
-- Dead Soldiers lying near it.
-- Port of MoP (2026_12_16_22), adapted to Legion's rows.
-- Not ported: the mines' spawn time (Legion has 120 s, as both TDBs), and the spell_custom_attribute row (Legion has
-- no such table; 69725 has SPELL_ATTR1_NO_THREAT and Spell.cpp:3063 starts no combat for it).

-- 1. Land Mine 195360 (trap, spell 66789 Detonation, cast through a faction-14 trigger at the mine with the player as
--    original caster: GameObject::CastSpell). Detonation is 9-11 damage, Safe Fall and the 5 s explosion bunny; nothing
--    throws anybody. Sourced: warcraft.wiki.gg Hand-me-downs ("They only knock back and don't inflict any damage ...
--    along a line from the land mine to the player"); Wowhead 14469 2010-11-25 [+17]. 69725 Land Mine Knockback is
--    in the 7.3.5 DB2 with the same effects as in 5.4.8 (KNOCK_BACK on the enemies within 7 yd of the caster; 298-402
--    damage on the same). Ours: joining the two with a linked cast (type 0: Spell::cast -> LinkedSpell, the trigger
--    casts it), and switching the damage effect off.
DELETE FROM `spell_linked_spell` WHERE `spell_trigger` = 66789 AND `spell_effect` = 69725;
INSERT INTO `spell_linked_spell` (`spell_trigger`, `spell_effect`, `type`, `comment`) VALUES
(66789, 69725, 0, 'Azshara Land Mine: Detonation also casts Land Mine Knockback (14469)');

-- 2. Knockback only: effect 1 (mask 2) of 69725 selects only the explosion bunny 35134, which is never an enemy.
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 69725;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
    `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
    `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 2, 69725, 0, 0, 31, 0, 3, 35134, 0, 0, 0, '', 'Land Mine Knockback: the damage effect selects nobody (knockback only, 14469)');

-- 3. Detonation leaves the Dead Soldiers 36756 alone (5 of the 23 lie within 7 yd of a mine): effects 0 and 1 (mask 3).
DELETE FROM `conditions` WHERE `SourceTypeOrReferenceId` = 13 AND `SourceEntry` = 66789;
INSERT INTO `conditions` (`SourceTypeOrReferenceId`, `SourceGroup`, `SourceEntry`, `SourceId`, `ElseGroup`,
    `ConditionTypeOrReference`, `ConditionTarget`, `ConditionValue1`, `ConditionValue2`, `ConditionValue3`,
    `NegativeCondition`, `ErrorTextId`, `ScriptName`, `Comment`) VALUES
(13, 3, 66789, 0, 0, 31, 0, 3, 36756, 0, 1, 0, '', 'Land Mine Detonation: not the Dead Soldiers (14469)');
