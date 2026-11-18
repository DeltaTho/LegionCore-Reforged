-- Venomous Secrets (26368): the Spawn of Shadra drop their Shadra-Spawn Venom Sample nine times in ten.
-- Legion before: 25.43 %, with 8 Spawn of Shadra in Jintha'Alor (TDB 12.1.0 has 17) on 2-minute respawns: about 24 kills for
-- the 6 samples, from a handful of spiders other players also hunt.
-- Sourced: TDB 4.4.2 and 1210 quest chance 90 (MoP eb994385). Uncertain: Wowhead's MoP Classic count (1043 of 8065 kills, 13 %)
-- counts every kill, quest holders or not, so it does not settle the rate; Legion's 25.43 has no source either. The less grindy
-- sourced value is taken.
-- Overwrites Legion's creature_loot_template 42879 / 58239 Chance 25.4311 (QuestRequired 1 kept).
UPDATE `creature_loot_template` SET `Chance`=90 WHERE `Entry`=42879 AND `Item`=58239;
