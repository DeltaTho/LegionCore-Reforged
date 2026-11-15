-- Gilneas: Last Stand (14222) binds the player's hearthstone to Duskhaven
-- Crowley 35566's reward script cast 72788 (the teleport to the pillory) directly; its parent 72799 "Last Stand Complete"
-- (7.3.5 DB2: trigger 72788, BIND area 4786 at TARGET_DEST_DB, learn 94293 via 95758, a permanent dummy aura) was never cast,
-- so the hearthstone stayed on the starting inn. 72799's bind needs its spell_target_position (Spell::EffectBind).
-- Position as TDB 4.4.2 = 12.1.0 (72799 effect 1); facing from the DB2 effect (EffectPos_facing, as Legion's 72788 row).
DELETE FROM `spell_target_position` WHERE `id`=72799;
INSERT INTO `spell_target_position` (`id`,`target_map`,`target_position_x`,`target_position_y`,`target_position_z`,`target_orientation`) VALUES
(72799,654,-1818.4,2294.25,42.2135,3.24666);
-- The invoker (the player who turned in 14222) casts 72799 on himself instead of 72788; 72799 triggers 72788 itself.
UPDATE `smart_scripts` SET `action_param1`=72799, `comment`='Lord Darius Crowley - On Quest 14222 Rewarded (link) - Invoker Cast Last Stand Complete (bind Duskhaven, teleport)'
 WHERE `entryorguid`=35566 AND `source_type`=0 AND `id`=4 AND `action_type`=85 AND `action_param1`=72788;
