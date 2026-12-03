-- Kezan: a ghost sees the Spirit Healer in every chapter (scope KP, gate ruling R7).
-- The Kezan Spirit Healer 6491 (guid 190430, KTC HQ graveyard) is mask 1: a ghost whose chapter takes bit 1 away sees no
-- healer - at the party (aura 59073 gives bit 2 alone, inside KTC HQ where the graveyard is) and from The Uninvited Guest on
-- (bits 8/16/32/64/128/256/512). All bits, as the Lost Isles healers in 2026_12_23_73_lost_isles_spirit_healers_every_phase.sql (gate R7).
UPDATE `creature` SET `phaseMask`=4294967295 WHERE `map`=648 AND `guid`=190430 AND `id`=6491 AND `phaseMask`=1;
