-- Hillsbrad Foothills, Dun Garok: Captain Ironhill's Ghost wanders near the entrance, inside the area trigger that completes
-- A Haunting in Hillsbrad (28635), so a player who walks up to him almost always enters it on the way.
-- Sourced: "patrolling near the entrance", "wandering around there" (Wowhead 28635 comments, 2010) and four Wowhead pins over about
-- 13 x 20 yd. Legion (= both TDBs) has him static at -1260.05,-1154.53, 12.1 yd from the centre of trigger 6571 (radius 12), just
-- outside it. Ours (as on MoP): the home 6.2 yd from the trigger's centre (-1248.06,-1156.41) and the 5 yd radius, which keep him
-- within about 11.3 yd of it. Legion's SmartTrigger 6571 does the completion. Legion's spawn, matched by entry and position.
UPDATE `creature` SET `position_x`=-1250,`position_y`=-1150.5,`position_z`=38.67,`MovementType`=1,`spawndist`=5 WHERE `guid`=129697 AND `id`=49240;
