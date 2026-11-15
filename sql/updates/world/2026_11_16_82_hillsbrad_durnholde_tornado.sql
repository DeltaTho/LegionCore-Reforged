-- Hillsbrad Foothills, Durnholde Keep: the tornadoes Zephyrus summons (Zephyrus, 28643) knock players about and hurt them a little
-- while they stand in them.
-- Legion before this file: Tornado 42895 had no script; its only spell (80065, in creature_template_spell) is cast by the generic AI
-- in combat, which a civilian summon never enters, so the tornado did nothing. npc_durnholde_tornado gives it 80065 and Zephyrus's
-- level when Zephyrus summoned it; tornadoes of other summoners and the three static ones (Twilight Highlands phase 65534, The
-- Vortex Pinnacle) stay idle, as they are now. Overwrites Legion's ScriptName '' on 42895.
UPDATE `creature_template` SET `ScriptName`='npc_durnholde_tornado' WHERE `entry`=42895;
