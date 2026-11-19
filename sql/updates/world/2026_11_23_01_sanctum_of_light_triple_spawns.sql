-- Sanctum of Light (under Light's Hope Chapel; UWOW gave six of them areaId 4544): seven class-hall NPCs are spawned two or
-- three times with identical rows (entry, position, orientation, no PhaseId, same AiID). No retail state shows three
-- objects on one spot; keep the lowest guid of each set. TDB 12.1 has none of these entries on map 0 (no source for
-- their phase), so their phasing is left as it is.
-- Removes Legion's creature guids: 98245 Tirion 339631, 344515; 98249 Mograine 339649, 344517; 98250 Turalyon 339653,
-- 344516; 98251 Maraad 339648, 344518; 98278 Krohm 339651, 344519; 98279 Lena Stormpike 339629, 344514; 98247 Uther 339661.
-- No addon/SmartAI/formation/pool/event/condition/script reference to any of them (checked 2026-11-19).
DELETE FROM `creature` WHERE `guid` IN (339631, 344515, 339649, 344517, 339653, 344516, 339648, 344518, 339651, 344519,
    339629, 344514, 339661) AND `id` IN (98245, 98247, 98249, 98250, 98251, 98278, 98279);
