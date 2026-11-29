-- Twilight Highlands (Dragonmaw Port): no Injured / Badly / Critically Injured Soldiers lying in the Horde camp.
--
-- Legion had five static spawns of the First Aid Triage patients on map 0, zone 4922, area 5136:
-- 152597 (12923, -4115.84,-6391.13), 152586 (12924, -4122.46,-6398.15), 152887 (12924, -4093.03,-6441.29),
-- 152594 (12925, -4107.23,-6390.84), 152595 (12925, -4101.53,-6441.24). These entries run npc_injured_patient, the AI of the
-- patients that Triage's doctors (12920 Hammerfall, 12939 Theramore, npc_doctor) summon during quests 6622/6624; a static copy
-- belongs to no doctor and sits a continent away from both. Sourced: neither TDB has a single spawn of 12923-12925 (4.4.2
-- summons them through the doctor script; 12.1 has none), and TDB 12.1 has nothing of the kind at this spot (Dragonmaw
-- Port's soldiers and Zaela/Mor'ghor only). No other table refers to these guids (same checks as for 152632).
DELETE FROM `creature` WHERE (`id`, `guid`) IN ((12923, 152597), (12924, 152586), (12924, 152887), (12925, 152594), (12925, 152595));
