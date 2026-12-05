-- Northern Barrens: the Southsea Cannoneers on the Merchant Coast are hostile pirates like the Cutthroats and Privateers
-- beside them, not passive bystanders.
-- Sourced: TDB 12.1.0 and 4.4.2 creature_template 3382 faction 230 (Southsea Freebooters, hostile to both teams, friend of
-- faction 573), as Legion's own Southsea Cutthroat 3383 and Privateer 3384; MoP 16869f8c sets 230 too.
-- Legion before: faction 190 (Faction 148 "Ambient": no enemy group, not hostile to either team), so the five Cannoneers
-- (zone 17: one at (-1467,-3822), four at the Southsea camp in area 720) never attacked and never helped the pirates around
-- them. unit_flags (32768) carry no IMMUNE_TO_PC: nothing else changes. Their Legion SmartAI (shoot, flee at 15%) is kept.
-- Overwrites Legion creature_template 3382 faction 190 -> 230.
UPDATE `creature_template` SET `faction` = 230 WHERE `entry` = 3382;
