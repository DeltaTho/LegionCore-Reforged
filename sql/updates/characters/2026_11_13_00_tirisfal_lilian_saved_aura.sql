-- Tirisfal Glades: A Daughter's Embrace - Summon Lilian Voss (Guardian) (73306) is no longer saved (it has a spell_area row now). Drop
-- the copies saved before: a loaded copy would keep spell_area from casting it again, so Lilian would not come back on the first login.
DELETE `e` FROM `character_aura_effect` `e` JOIN `character_aura` `a` ON `a`.`guid` = `e`.`guid` AND `a`.`slot` = `e`.`slot` WHERE `a`.`spell` = 73306;
DELETE FROM `character_aura` WHERE `spell` = 73306;
