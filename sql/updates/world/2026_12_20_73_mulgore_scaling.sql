-- Mulgore: the Venture Co. Laborers and Taskmasters, the Kodo Matriarchs, Arra'chea, Sister Hatelash, The Rake, Mazzranache and Snagglespear scale with the
-- zone (4-20) like the zone's other mobs instead of fighting at their old fixed levels.
-- Legion today: these hostile or attackable entries have no creature_template_scaling row while 67 of the zone's 137 spawned
-- entries do; legion_lint L9 skipped the zone (share 49 % < 50 %), so nothing flagged them.
-- Sourced: port-traps section 4 (7.3.5 old-world mobs scale with their zone; retail sniffs b52c927c); the zone's range 4-20 is
-- Legion's own on every scaled Mulgore mob (Prairie Wolf 2958, Ghost Howl 3056, Enforcer Emilgund 5787 ...).
-- Mazzranache 3068 (rare, level 7) and Snagglespear 5786 (rare, level 5) joined at the orchestrator's ruling (G4; scope B found
-- them unscaled). Not here: Grimtotem Straggler/Vagabond/Defiler 36825/36827/36828 (scope A).
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (2974,2976,2977,3058,3068,5785,5786,5807);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(2974,4,20,0,0,0),(2976,4,20,0,0,0),(2977,4,20,0,0,0),(3058,4,20,0,0,0),(3068,4,20,0,0,0),(5785,4,20,0,0,0),(5786,4,20,0,0,0),(5807,4,20,0,0,0);
