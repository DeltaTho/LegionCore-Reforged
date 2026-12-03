-- The Lost Isles, 14031 Capturing the Unknown: the four markers in Kaja'mite Cavern stay visible when the player steps out
-- of the cave and back in.
-- The four "See Invis Target Bunny" detections (70661 / 70678 / 70680 / 70681) were keyed on zone 4720, but each spell's
-- 7.3.5 RequiredAreas is area 4778 Kaja'mite Cavern only. Legion looks spell_area up by zone on a zone change and by area on
-- an area change (Player::UpdateZoneDependentAuras / UpdateAreaDependentAuras) and drops an aura whose CheckLocation fails:
-- a player who left the cavern with 14031 open lost the markers and never got them back on re-entering (no row keyed on
-- 4778), so the Snapflash found nothing to capture until a relog inside the cave. Keyed on 4778 (as MoP), Legion's
-- statuses kept (quest_start_status 8 = incomplete, autocast).
-- Sourced: 7.3.5 SpellMisc/AreaGroup of 70661.. (area 4778). Idempotent: DELETE + INSERT on the full keys.
DELETE FROM `spell_area` WHERE `spell` IN (70661, 70678, 70680, 70681) AND `quest_start` = 14031 AND `area` IN (4720, 4778);
INSERT INTO `spell_area` (`spell`,`area`,`quest_start`,`quest_end`,`aura_spell`,`racemask`,`classmask`,`active_event`,`gender`,`autocast`,`quest_start_status`,`quest_end_status`) VALUES
(70661,4778,14031,0,0,0,0,0,2,1,8,0),
(70678,4778,14031,0,0,0,0,0,2,1,8,0),
(70680,4778,14031,0,0,0,0,0,2,1,8,0),
(70681,4778,14031,0,0,0,0,0,2,1,8,0);
