-- Azshara: effect bunnies, grapple points and tower seats no longer show up as rabbits, imps or infernals.
--
-- What the player sees: nothing where an invisible bunny stands (the light-and-magic bunnies and the grapple points
-- and seats of Slinky's tower at Talrendis Point, the Azsharite core cart bunnies, the Trial of Fire walls, the cover
-- and real-estate bunnies of the Forlorn Ridge, the priest take-off controllers in the harbor, the rocketway bunnies).
-- Each template lists a visible display beside its invisible one (model 1731) and has no TRIGGER flag; every Azshara
-- spawn has modelid 0, so ObjectMgr::ChooseDisplayId -> CreatureTemplate::GetRandomValidModelId drew the visible one
-- for about half of them at each spawn (Legion has no display probabilities).
-- Sourced: TDB 12.1 and 4.4.2 creature_template_model have Probability 0 on the visible display and 1 on the invisible
-- one for every entry below. Same fix as Hillsbrad's camera targets and the Grol'dom Farm bunnies: the invisible
-- display on the spawns. Only zone 16 spawns that still have modelid 0; 34346 and 40789 elsewhere are left to their zones.
-- Not needed: 35845, 36025, 36654, 36716 (TRIGGER flag: GetFirstInvisibleModel), 36932 (1126 is dropped by the core).
-- Idempotent: absolute UPDATEs.
UPDATE `creature` SET `modelid` = 20024 WHERE `id` = 34346 AND `map` = 1 AND `zoneId` = 16 AND `modelid` = 0;
UPDATE `creature` SET `modelid` = 27823 WHERE `id` IN (36126, 36707, 36718, 36720, 36738, 36753, 36754, 36755, 36338, 37141)
  AND `map` = 1 AND `zoneId` = 16 AND `modelid` = 0;
UPDATE `creature` SET `modelid` = 17200 WHERE `id` IN (36800, 36951, 36952, 36953) AND `map` = 1 AND `zoneId` = 16 AND `modelid` = 0;
UPDATE `creature` SET `modelid` = 11686 WHERE `id` IN (36887, 40789, 43244) AND `map` = 1 AND `zoneId` = 16 AND `modelid` = 0;

-- Secret Lab Fires and Dave's Big Giant Industrial Light and Magic Bunny could be targeted by name: both TDBs have
-- unit_flags 0x2000300 (immune to players and creatures, not selectable). Their quest spells (Extinguish 68283, Bomb
-- Explosion 69370) pick them by entry in an area (TARGET_UNIT_DEST_AREA_ENTRY), which reads none of these flags.
UPDATE `creature_template` SET `unit_flags` = 33555200 WHERE `entry` IN (36025, 36654);
