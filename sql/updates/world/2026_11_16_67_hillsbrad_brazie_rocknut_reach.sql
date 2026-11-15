-- Hillsbrad Foothills, Brazie's Farmstead (Plants vs. Ghouls): the Rocknut's model 36420 gets the reach the zombies were built
-- against, like the other plants of 2026_11_16_66. TDB 4.4.2 and MoP: BoundingRadius 1.25, CombatReach 2.5 (Legion had 1.5/1.5).
-- The zombies' bite range (bounding radii) and melee range (combat reach) against a Rocknut now match MoP's tested game; a
-- cracked rocknut already used 36607 (3/1.05). 36420 is also the display of the two static Rocknut decorations 49693 on the farm
-- (guids 131520, 131521, no AI, no interaction): their reach changes, nothing visible.
UPDATE `creature_model_info` SET `BoundingRadius`=1.25, `CombatReach`=2.5 WHERE `DisplayID`=36420;
