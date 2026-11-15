-- Hillsbrad Foothills, Nethander Stead: Kasha Will Fly Again 28354 asks for 8 Mudsnout Blossoms and Legion has 7 blossoms (the 7
-- rows of TDB 442/1210), each giving one blossom (gameobject_loot_template 1723: 3502 at 100 %, 1/1). A looted blossom is gone
-- for everyone (type 50 is not a personal node in Legion: LootHandler sends it to GO_JUST_DEACTIVATED, it respawns after its
-- spawntimesecs), so a player alone looted all 7 and waited 2 minutes for the 8th, and a second player found none. The user
-- found the same "only 7 for 8" on MoP.
-- Legion's 7 sniffed spots stay (MoP's added spots are not ported: MoP node positions are not evidence, by the user's rule); the
-- blossoms come back after 30 s instead of 120 s (ours: no source gives the respawn time), so the 8th is a short wait.
UPDATE `gameobject` SET `spawntimesecs` = 30 WHERE `id` = 1723 AND `map` = 0 AND `zoneId` = 267;
