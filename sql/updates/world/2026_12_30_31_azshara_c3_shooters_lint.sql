-- Azshara (Legion port, scope C3): lint faults of the Valormok / Talrendis / Sable Ridge shooters, and Private Worcester.
-- (The other dormant templates of this scope - 36680, 36688, 36815, 36849, 36884, 36890 - are in F2's 2026_12_30_69.)

-- 1. Shoot spells without a SpellXSpellVisual row in 7.3.5 (no animation, no missile): Shoot 6660 (visual 10208), the same
--    132 base hit as 69591; 15547 was 204 (legion_lint L28, precedent 75cca819).
UPDATE `smart_scripts` SET `action_param1` = 6660 WHERE `source_type` = 0 AND `action_type` = 11 AND
  ((`entryorguid` = 36815 AND `id` IN (1,4) AND `action_param1` = 95826) OR (`entryorguid` IN (36752,36925) AND `id` IN (1,4) AND `action_param1` = 69591)
   OR (`entryorguid` = 36636 AND `id` = 4 AND `action_param1` = 15547));
-- 2. Twilight Dragon Hunter: Immolation Trap 78578 is an enemy-target spell cast at SELF; Legion lets it hit the caster (L8).
UPDATE `smart_scripts` SET `target_type` = 2 WHERE `entryorguid` = 36636 AND `source_type` = 0 AND `id` = 16 AND `action_param1` = 78578 AND `target_type` = 1;
-- 3. Private Worcester 36752 (the Alliance soldier Horzak's quest 24433 is about; TDB 12.1 AIName SmartAI): his sixteen
--    shooter rows never ran. Row 9 put the ranged weapon back in melee range (model 2 where the twin rows of 36925 have 1).
UPDATE `smart_scripts` SET `action_param1` = 1 WHERE `entryorguid` = 36752 AND `source_type` = 0 AND `id` = 9 AND `action_type` = 40 AND `action_param1` = 2;
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `entry` = 36752 AND `AIName` = '' AND `ScriptName` = '';
-- 4. Chawg as TDB 12.1 = MoP: IMMUNE_TO_NPC (Legion 0).
UPDATE `creature_template` SET `unit_flags` = `unit_flags` | 512 WHERE `entry` = 36730;
