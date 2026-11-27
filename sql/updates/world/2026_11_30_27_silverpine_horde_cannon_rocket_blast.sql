-- Silverpine Forest, The Waters Run Red... (27232): the Horde Cannon (45263) showed an empty action bar when boarded.
-- Legion's vehicle bar is Player::VehicleSpellInitialize, which reads m_templateSpells = creature_template.spell1..8 only;
-- creature_template_spell (where Legion keeps 84575 for this cannon) feeds the creature's own AI, never the rider's bar.
-- 2026_11_14_23 gave the cannon its vehicle (1094) on the assumption that creature_template_spell filled the bar.
-- Button 1 is Rocket Blast 84575 (trajectory missile -> 84574, area damage at the impact point), as in MoP
-- (mop_world spell1 84575, nothing in spell2..8) and Legion's own sniffed creature_template_spell list. Both spells
-- exist in 7.3.5. Hillsbrad Worgen (45270) killed by the cannon credit its rider (Unit::Kill, charmer player).
UPDATE `creature_template` SET `spell1` = 84575 WHERE `entry` = 45263;
