-- Greater Duskbat (1553) / Vampiric Duskbat (1554): no Sonic Burst and no low-health flee. The base data cast Sonic Burst
-- (8281) at 15% health and fled for help without an emote, which played as an unexplained fear. Neither step is in the
-- Cataclysm or MoP data, and retail Wowhead lists neither (Vampiric: Draining Touch, Growl; Greater: Flare, Growl).
-- Ravage (id 0) stays: Cataclysm, MoP and 2009 Wowhead comments have it.
DELETE FROM `smart_scripts` WHERE `entryorguid` IN (1553, 1554) AND `source_type` = 0 AND `id` IN (1, 2);
