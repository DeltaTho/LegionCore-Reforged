-- Hillsbrad Foothills, Azurelode Mine: attacking the Hillsbrad Miners, Sentries and Foremen no longer flags a Horde player for PvP.
-- What was wrong (in game 2026-11-29): the Sentries (2270) were PvP targets, so their quests could not be done without being
-- flagged. Legion gave the Miner 2269, Sentry 2270 and Foreman 2503 faction 11, a Stormwind template with the PvP flag
-- (FACTION_TEMPLATE_FLAG_PVP, the template of the Alliance city guards). Retail (TDB 1210.26091) and Cataclysm (TDB 442.26081)
-- both have faction 12 for all three: Stormwind without the PvP flag.
UPDATE `creature_template` SET `faction` = 12 WHERE `entry` IN (2269, 2270, 2503);
