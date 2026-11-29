-- Durotar: the Northwatch Scouts (39317, Invaders in Our Home) are cloaked in stealth, as both TDBs.
-- Legion before: template addon without aura and no spawn addons, so all 31 stood visible (Wowhead 25172 "each cloaked in stealth").
-- 58506 Stealth (aura 312) exists unchanged in 7.3.5. Legion's 17 SmartAI rows for 39317 are kept; none touches auras.
UPDATE `creature_template_addon` SET `auras` = '58506' WHERE `entry` = 39317;
