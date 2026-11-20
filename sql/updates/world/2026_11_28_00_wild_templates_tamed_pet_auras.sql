-- Wild creature templates that carry a tamed hunter pet's aura list (UWOW parsed a sniff of a player's pet of the same entry
-- onto the wild template). Every aura removed is a hunter-pet passive or an aura the owning hunter applies:
-- 157863 Revive Pet / 166615 Pet Active / 240152 Flanking Strike (effect 119, area aura from the hunter), 34902 Hunter Pet,
-- 93273 Hunter Pet Exotic Marker, 19581 Pet Health, 8875 Pet Damage, 20782 Combat Experience (+60% damage done),
-- 61688 Great Stamina (+60% health), 53482 Blood of the Rhino (-15% physical taken), 53184 Spiked Collar, 19596 Boar's Speed,
-- 65220 Avoidance (-75% area damage taken), 88680 Kindred Spirits, 191336 Hunting Companion, 115043/142689/178839/178840
-- Player Damage Reduction, 218955 Fluffy, Go, 134735 PvP Rules Enabled, 181983 In Arena, 225836 Nightglow Wisp,
-- 191414 Bestial Tenacity (artifact trait), 159788 Molten Hide / 160049 Stone Armor (pet family abilities).
-- Sourced: 7.3.5.26972 Spell/SpellEffect (what each aura is); TDB 4.4.2 and 12.1 creature_template_addon have none of these
-- auras on any wild template (auras NULL/'' or no row for these entries; 29319 has '54240' Ice Paws in both, restored here).
-- Each statement is guarded by the exact current value, so a row someone else changed is left alone; re-running is a no-op.
-- Legion rows overwritten: the auras column of the 21 creature_template_addon rows and 1 creature_addon row named below
-- (no other column, no row removed). Not touched: 9691 (Burning Steppes port), pets/guardians/followers, 329601 (custom).

UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=10430 AND `auras`='157863 240152 166615 53482 20782 61688 19596 53184 8875 19581 65220 34902 93273 115043 88680 159788 191336 142689 178839 178840 134735'; -- The Beast (UBRS, 1 spawn)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=14020 AND `auras`='157863 166615 53482 20782 61688 8875 19581 34902 65220 93273 159788 115043 88680 142689 178839 178840 191336'; -- Chromaggus (Blackwing Lair boss, 1)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=21108 AND `auras`='157863 240152 166615 19596 20782 8875 19581 65220 34902 93273 115043 88680 191336 159788 142689 178839 178840'; -- Spawn of Uvuros (Shadowmoon Valley, 1)
UPDATE `creature_template_addon` SET `auras`='54240' WHERE `entry`=29319 AND `auras`='157863 166615 240152 53482 20782 61688 8875 19581 34902 65220 88680 115043 142689 178839 178840 191336'; -- Icepaw Bear (Zul'Drak, 22)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=32485 AND `auras`='157863 166615 240152 20782 53184 8875 19581 34902 65220 93273 88680 115043 142689 178839 178840 191336'; -- King Krush (Sholazar Basin, 2)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=46910 AND `auras`='157863 240152 166615 20782 53184 8875 19581 34902 65220 93273 115043 88680 191336 159788 142689 178839 178840'; -- Core Hound (Mount Hyjal, 20)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=47544 AND `auras`='157863 166615 20782 53184 8875 19581 65220 34902 93273 115043 88680 159788 142689 178839 178840 191336'; -- Svarnos (Tol Barad, 1)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=50138 AND `auras`='157863 166615 53482 20782 61688 8875 19581 34902 65220 93273 115043 88680 142689 178839 178840 191336 191414'; -- Karoma (Twilight Highlands, 1)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=50843 AND `auras`='157863 166615 20782 53184 8875 19581 65220 34902 115043 88680 142689 160049 178839 178840 191336'; -- Portent (Vale of Eternal Blossoms, 1)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=54319 AND `auras`='157863 166615 53482 20782 61688 8875 19581 34902 65220 93273 88680 115043 191336 142689 178839 178840'; -- Magria (Mount Hyjal, 1)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=69983 AND `auras`='157863 166615 53482 20782 61688 8875 19581 65220 34902 115043 88680 142689 178839 178840 191336'; -- Primal Direhorn (Isle of Giants, 3)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=71529 AND `auras`='157863 240152 166615 20782 53184 8875 19581 34902 65220 93273 115043 88680 142689 178839 178840 191336'; -- Thok the Bloodthirsty (Siege of Orgrimmar boss, 1)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=81000 AND `auras`='157863 166615 181983 225836 53482 20782 8875 19581 65220 34902 115043 88680 142689 178839 178840 191336 61688'; -- Garn Nighthowl (Frostfire Ridge, 36)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=91250 AND `auras`='157863 166615 218955 225836 20782 53184 8875 19581 34902 65220 115043 88680 142689 178839 178840 191336'; -- Iron Warwolf (Tanaan Jungle, 3)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=91423 AND `auras`='157863 166615 240152 20782 53184 8875 19581 34902 65220 115043 88680 142689 178839 178840 191336 218955'; -- Hillstalker Worg (Stormheim, 44; 28 without their own creature_addon row, which replaces the template addon)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=97449 AND `auras`='157863 240152 166615 53482 20782 61688 8875 19581 34902 65220 115043 88680 142689 178839 178840 191336'; -- Bristlemaul (Highmountain, 1)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=110340 AND `auras`='157863 166615 240152 20782 53184 8875 19581 34902 65220 93273 115043 88680 142689 178839 178840 191336'; -- Myonix (Suramar, 1)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=111463 AND `auras`='157863 166615 20782 53184 8875 19581 34902 65220 93273 115043 88680 142689 178839 178840 191336'; -- Bulvinkel (Stormheim, 1)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=50346 AND `auras`='157863 166615 240152 19596 20782 8875 19581 65220 34902 93273 115043 88680 142689 178839 178840 191336'; -- Ronak (no spawn)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=50725 AND `auras`='157863 166615 240152 53482 20782 61688 8875 19581 65220 34902 115043 88680 142689 191336 178839 178840'; -- Azelisk (no spawn)
UPDATE `creature_template_addon` SET `auras`='' WHERE `entry`=52795 AND `auras`='157863 166615 53482 20782 61688 8875 19581 65220 34902 93273 115043 88680 159788 142689 178839 178840 191336'; -- Brimstone Hound (no spawn)
-- Iron Warwolf spawn 298009 (Tanaan Jungle) repeats the pet list in its own creature_addon row (kept for its path_id)
UPDATE `creature_addon` SET `auras`='' WHERE `guid`=298009 AND `auras`='157863 166615 218955 225836 20782 53184 8875 19581 34902 65220 115043 88680 142689 178839 178840 191336';
