-- Hillsbrad Foothills, Glorious Harvest / Past Their Prime: the Infested Bear's spellclick (Ride Vehicle Hardcoded 46598) is
-- only there to seat its Creeper Eggs. With user_type 0 (any) a player could click a bear that had lost an egg and ride the
-- hostile bear (SpellClickInfo::IsFitToRequirements checks nothing for SPELL_CLICK_USER_ANY). Friendly clickers only: the
-- eggs are not players, so IsFitToRequirements still lets them board (MoP 2026_11_01_00).
UPDATE `npc_spellclick_spells` SET `user_type`=1 WHERE `npc_entry`=47204 AND `spell_id`=46598;
