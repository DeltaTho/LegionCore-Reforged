-- Durotar: Burning Blade Spellscrolls (52564, The Burning Blade 25232) drop in Dustwind Cave, not at Skull Rock.
-- Legion gave the Burning Blade Fanatic (3197, all 18 spawns at Skull Rock, area 817) the same 80 % quest drop as the cave's
-- Thug 3195, Neophyte 3196 and Cultist 3199 (area 371). Sources: the quest text and comments send the player to the cave
-- above Drygulch Ravine; Wowhead's MoP-era drop data (mop_world, from Wowhead) has 3197 at 0.0024 % (noise, as for 25 other
-- Durotar mobs), against 49.9 / 89.1 / 80.4 % for 3195 / 3196 / 3199. Removes Legion's one row creature_loot_template
-- (3197, 52564); the cave mobs' rows are unchanged (the stage-4 quest_drop_rates.py run raises them to MoP's where higher).
DELETE FROM `creature_loot_template` WHERE `Entry` = 3197 AND `Item` = 52564;
