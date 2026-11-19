-- Western Plaguelands, Lord Maldazzar 1848 (Malicia's Outpost): the Skeleton 6412 he raises (Summon Skeleton 17204) scales with
-- the player like Maldazzar himself, instead of being level 1.
--  * Why: 17204's SummonProperties 1761 (Control 1, Title 0, no guardian flag 0x200) take the plain branch of Spell::EffectSummonType
--    (SpellEffects.cpp ~3967-3975): the summon gets the caster's faction and its own template's level, 1-1. Legion has no 6412 spawn
--    and no scaling row for it.
--  * Now: the same creature_template_scaling row as Maldazzar's (35-60, two levels above the player: 2026_11_20_83, the zone-wide
--    section), so his skeletons follow his level (Creature::SelectLevel reads the template's scaling row, summons included). The
--    template level 38 (MoP's value, Maldazzar's template level) is kept as the base level the scaling row starts from.
--  * Ours: the level and the scaling row (none of it sniffed). Only visible once Maldazzar casts 17204 (2026_11_20_80 gives him his
--    abilities).
-- Ported-From: MoP 5.4.8 6a80720d (DB/Creature: Lord Maldazzar's Skeleton is level 38)
UPDATE `creature_template` SET `minlevel` = 38, `maxlevel` = 38 WHERE `entry` = 6412;

DELETE FROM `creature_template_scaling` WHERE `Entry` = 6412;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(6412,35,60,2,2,0);
