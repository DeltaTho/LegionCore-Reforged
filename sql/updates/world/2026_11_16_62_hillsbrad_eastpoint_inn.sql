-- Hillsbrad Foothills, Eastpoint Tower: players in the tower's inn rest and gain rested experience.
-- INFERENCE (as MoP), in its own file so it can be dropped alone: no table of either TDB lists area trigger 6578 as a tavern. The
-- 7.3.5 AreaTrigger row (-605.65,-1062.59,65.89, radius 25) covers Innkeeper Durgens's spot and Wowhead pins; nothing else uses
-- it; 6577 next to it is the Sludge Fields tavern; the wiki gives the tower an inn. Legion's areatrigger_tavern had no row for it.
DELETE FROM `areatrigger_tavern` WHERE `id`=6578;
INSERT INTO `areatrigger_tavern` (`id`,`name`) VALUES (6578,'Hillsbrad Foothills - Eastpoint Tower');
