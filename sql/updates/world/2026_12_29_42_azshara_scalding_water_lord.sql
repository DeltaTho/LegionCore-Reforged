-- Azshara, quest 14324 Full of Hot Water: the Scalding Water Lord is not taken away in mid-fight or as an unlooted corpse.
-- Ships with npc_azshara_scalding_water_lord (event brief in B1-sea-shrine-ergll-and-xylem-intro.md): a SmartAI that
-- only changes the summon's despawn type. 68422 summons him through SummonProperties 66 for 90 s, which
-- Spell::EffectSummonType makes a TEMPSUMMON_TIMED_DESPAWN (SpellEffects.cpp:3949): unsummoned at 90 s whatever he is
-- doing, alive, fighting or dead with the Globe of Boiling Water in him.
-- Adapted from MoP (2026_12_15_03_world.sql). NOT ported: MoP's six smart_scripts rows. Legion's own rows
-- 36130 ids 0-5 already make him yell at his summoner (TALK with the summoner as last invoker fills $r), attack the
-- summoner (ATTACK_START on OWNER_OR_SUMMONER) and cast Searing Strike 81050 and Boiling Burn 81049; they stay as they are.
-- AIName stays 'SmartAI': the script is a SmartAI and runs those rows.

UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_scalding_water_lord' WHERE `entry` = 36130;
