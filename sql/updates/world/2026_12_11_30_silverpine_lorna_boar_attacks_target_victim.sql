-- Silverpine Forest: Commander Lorna Crowley's Sundering Cleave and the Darktusk Boar's Rushing Charge hit their enemy, not themselves.
-- Both spells' first effect targets TARGET_UNIT_TARGET_ENEMY (7.3.5 SpellEffect: 85240 weapon-percent damage, 6268 charge, implicit
-- target 6) and the SmartAI rows cast them at SMART_TARGET_SELF (1), so Lorna cleaved herself every 7 s and the boar's charge never
-- reached a player. MoP's boar row uses target type 2 (victim); MoP has no Cleave row for Lorna (the Legion row comes from the
-- port of quest 27594, Cities in Dust), so only its target changes. Her other casts (80983, 81140) are caster-centred area spells
-- and stay on self; the boar's Wallow stays on self.
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=45997 AND `source_type`=0 AND `id`=7 AND `action_type`=11 AND `action_param1`=85240 AND `target_type`=1;
UPDATE `smart_scripts` SET `target_type`=2 WHERE `entryorguid`=46575 AND `source_type`=0 AND `id`=0 AND `action_type`=11 AND `action_param1`=6268 AND `target_type`=1;
