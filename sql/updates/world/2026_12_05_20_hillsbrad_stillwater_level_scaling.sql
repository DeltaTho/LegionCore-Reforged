-- Hillsbrad Foothills, A Blight Upon the Land (28237): Warden Stillwater 48080 and his Sludge Guards 48083 scale with the player
-- (15-60) instead of fighting at a fixed level 22 and 20, gray or near-gray to a player in his twenties beside a zone that matches him.
-- Cause: the core scales a creature only when its template has a creature_template_scaling row (ObjectMgr::LoadCreatureScalingData
-- -> CreatureTemplate::levelScaling; Creature::HasScalableLevels, SelectLevel and GetLevelForTarget). 48080 and 48083 have none, so
-- SelectLevel gives them their template level and GetLevelForTarget never adapts it. The morph at 50% (SmartAI action 3 to 48103)
-- only changes the display (SmartScript MORPH_TO_ENTRY_OR_MODEL: SetDisplayId, no UpdateEntry), and faction 14 from his actionlist
-- 4808000 does not touch levels either: the fight runs on 48080's own template from start to end.
-- Source: no sniff has these two (TDB 12.1.0 has them with ContentTuningID 0, i.e. never seen). Their 7.3.5 siblings in the same
-- story are sniffed: Warden Stillwater 47781 and Sludge Guard 47871 scale 15-60, delta 0/0 (VerifiedBuild 25996), as do Magistrate
-- Burnside 47790, the Monstrosity 47793 and Blacksmith Verringtan 47792 whom the player fights before him. Hillsbrad's own
-- ContentTuning in TDB 12.1.0 (ID 11) covers 116 of the zone's scaled templates, 113 of them 15-60 in Legion (3 Dalaran-camp ones
-- 10-60). Precedent: 2026_11_16_88.
-- Insert-only: neither has a row today. 48103 (the morph's model source) is never a creature's entry and needs none.
DELETE FROM `creature_template_scaling` WHERE `Entry` IN (48080,48083);
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`) VALUES
(48080,15,60,0,0,0), -- Warden Stillwater (A Blight Upon the Land)
(48083,15,60,0,0,0); -- Sludge Guard (his guards: 8 spawns in phase 5002 and the 8 his actionlist summons)
