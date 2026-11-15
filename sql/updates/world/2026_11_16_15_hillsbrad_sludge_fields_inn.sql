-- Hillsbrad Foothills, the Sludge Fields: players in the Sludge Fields inn rest and gain rested experience.
-- Area trigger 6577 (7.3.5 AreaTrigger: -500.91,111.67,56.84, radius 15) covers Innkeeper Hershberg's spot (49394, -498.9,103.8, 8 yd
-- from its centre); MoP has it as "The Sludge Fields" in areatrigger_tavern. Legion's areatrigger_tavern had no row for it
-- (handed over by the Eastpoint review, which adds 6578 for the Eastpoint inn).
DELETE FROM `areatrigger_tavern` WHERE `id`=6577;
INSERT INTO `areatrigger_tavern` (`id`,`name`) VALUES (6577,'Hillsbrad Foothills - The Sludge Fields');
