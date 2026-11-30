-- Gilneas City (24904 The Battle for Gilneas City): boarding a Damaged Catapult shows Fiery Boulder, and boarding an
-- Emberstone Cannon shows Emberstone Cannon, on the vehicle action bar.
-- Cause: the vehicle bar is filled from creature_template spell1..8 (Player::VehicleSpellInitialize, m_templateSpells);
-- both had spell1 0 and the spells only in creature_template_spell, which the bar doesn't read. MoP: spell1 72051 / 72013.
-- 7.3.5: 72051 Fiery Boulder triggers missile 72050 (damage + Burning) at the aimed spot; 72013 triggers missile 72009.
UPDATE `creature_template` SET `spell1`=72051 WHERE `entry`=38377;
UPDATE `creature_template` SET `spell1`=72013 WHERE `entry`=38424;
