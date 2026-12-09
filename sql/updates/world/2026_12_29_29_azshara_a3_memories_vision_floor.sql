-- Azshara: Memories of the Dead (14215). In Kalytha's vision the Highborne defenders and the demons fight on: NPC blows
-- stop at 85 % health (npc_azshara_kalytha_vision_fighter, a SmartAI, so their own rows keep running). The player's
-- blows count in full. MoP did this with creature_sparring_template, which Legion has no table or code for.
UPDATE `creature_template` SET `ScriptName` = 'npc_azshara_kalytha_vision_fighter' WHERE `entry` IN (35563, 35565, 35583, 35584);
