-- Lost Isles, Weed Whacker (14236): the tick 68213 of the 68212 aura takes two hits per plant and passes plants by.
-- Legion before: no script; 200 physical damage less Freezya's (35897) level-scaled armour (~28%) = ~144 against 152 health
-- at level 10 and 233 at 13; radius 2 yards against 5.6 yards run per 0.5 s tick at the aura's +60% speed.
-- Now: spell_weed_whacker_tick (lost_isles.cpp) doubles the damage before armour (~289) and adds plants within 5 yards.
-- Legion rows overwritten: none (68213 had no spell_script_names row).
DELETE FROM `spell_script_names` WHERE `spell_id` = 68213 AND `ScriptName` = 'spell_weed_whacker_tick';
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(68213, 'spell_weed_whacker_tick');
