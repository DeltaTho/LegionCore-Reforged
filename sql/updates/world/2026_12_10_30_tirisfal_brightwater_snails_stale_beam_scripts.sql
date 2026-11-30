-- Tirisfal Glades: the four Brightwater Snails 135855-135858 (entry 53526) carry guid SmartAI rows "Minchar Beam Stalker -
-- Channel beam" (RESET, cast 72301-72304 at creature guid 76655, which is entry 38558 on map 631, not in Tirisfal). They are
-- leftovers of a guid reuse: MoP's identical rows -93946..-93949 belong to Minchar Beam Stalkers (entry 38557, a different map),
-- not to snails. SmartScript::GetScript takes the guid script if one exists and only otherwise the entry script, so the stale
-- rows shadowed the entry's "SpellClick - Despawn" row (event 31, spell 99357, q29333): these four snails could not be
-- collected away. Nothing else uses the rows (no conditions on guids 135855-8, no row targets them) and the beam target is not in
-- this zone, so nothing needs the beams; the entry script applies again once the rows are gone.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (-135855, -135856, -135857, -135858) AND `source_type` = 0 AND `event_type` = 25 AND `action_type` = 11 AND `action_param1` IN (72301, 72302, 72303, 72304);
