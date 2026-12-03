-- The Lost Isles (25024 Repel the Paratroopers): the orcs hold the two ramps below the Warchief's Lookout against
-- Alliance Paratroopers who float down onto the beach in front of them (npc_li_ramp_orc, npc_li_alliance_paratrooper).
-- Legion has TDB 12.1's 26 Orc Battlesworn / 6 Orc Scouts at the ramps (mask 16384) with no AI and nothing that brings a
-- paratrooper near them. The Battlesworn get the script that attacks a landed paratrooper within 20 yd and, for the first
-- orc of each ramp line, drops them; the dropped paratroopers (39042, which nothing else spawns now) get theirs.
-- 39042 had no creature_template_scaling row while every other fighter of the quest scales 5-20 (39044, 39068, the
-- beach paratroopers 39069): the same row as 39069, so the drops are the level of the beach ones (ours, VerifiedBuild 0).
UPDATE `creature_template` SET `ScriptName` = 'npc_li_ramp_orc' WHERE `entry` = 39044 AND `AIName` = '' AND `ScriptName` IN ('', 'npc_li_ramp_orc');
UPDATE `creature_template` SET `ScriptName` = 'npc_li_alliance_paratrooper' WHERE `entry` = 39042 AND `AIName` = '' AND `ScriptName` IN ('', 'npc_li_alliance_paratrooper');
DELETE FROM `creature_template_scaling` WHERE `Entry` = 39042;
INSERT INTO `creature_template_scaling` (`Entry`,`LevelScalingMin`,`LevelScalingMax`,`LevelScalingDeltaMin`,`LevelScalingDeltaMax`,`LevelScalingDuration`,`VerifiedBuild`) VALUES
(39042,5,20,-1,0,0,0);
-- 39042's template addon carried the permanent parachute 73363 ("Cosmetic - Parachute (Visual Only - Underwater
-- Cancel)", duration -1, the same parachute model as 73429: SpellVisualKitModelAttach effect 3799 at attachment 20), so a
-- landed paratrooper kept its parachute for life and got it back on every evade. The script's 73429 is the fall's
-- parachute. Sourced: TDB 12.1 and mop_world have no template addon for 39042; the drops are its only spawns once
-- 2026_12_24_11 removes the 49 mask-1 statics, so nothing keeps a use for the aura (bytes2 1 stays).
UPDATE `creature_template_addon` SET `auras` = '' WHERE `entry` = 39042 AND `auras` = '73363';
