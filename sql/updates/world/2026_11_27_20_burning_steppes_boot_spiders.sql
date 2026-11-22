-- Burning Steppes, Grunt Work 28245 / 28433: polishing the Blackrock Boots 206977 lets two to four Boot Spiders 48106 out (C++
-- go_burning_steppes_blackrock_boots in zone_burning_steppes_hovel.cpp). Before: the boots' Data10 spell 89467 does not exist in
-- 7.3.5, so no spider ever came. Ships with the C++ commit.
-- Ported-From: MoP 5.4.8 1eb904c6, 4fdd4145.
UPDATE `gameobject_template` SET `AIName`='', `ScriptName`='go_burning_steppes_blackrock_boots' WHERE `entry`=206977;
