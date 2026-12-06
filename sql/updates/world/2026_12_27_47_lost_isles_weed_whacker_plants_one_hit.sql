-- Freezya (35897), the Weed Whacker plants: health multiplier 1.5 -> 0.45 so that a plant dies to one 200-damage tick
-- (spell 68213) for every player level up to 12 (the top of Lost Isles). Unit::DealDamage compares the damage with
-- GetHealth(attacker): the level-scaled health (creature_template_scaling 5-20, player level clamped to 5..20) =
-- NpcTotalHp warrior column at that level x HpMulti: lvl 3-5 187.7, 7 237.5, 10 338.3, 12 441.9 (x1.5 before: 282, 356, 507, 663).
UPDATE `creature_template_wdb` SET `HpMulti` = 0.45 WHERE `Entry` = 35897;
