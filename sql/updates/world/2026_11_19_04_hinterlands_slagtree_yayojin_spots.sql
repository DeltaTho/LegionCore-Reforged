-- The Hinterlands, Revantusk Village: Smith Slagtree stands at his anvil and forge, Mystic Yayo'jin on her sniffed spot.
-- Legion: Slagtree 14737 (guid 104127) stands at -595.75 -4559.67 facing west, 13-14 yd from Legion's own Anvil 179887 (guid 3461)
-- and Forge 179886 (guid 3460); Yayo'jin 14739 (guid 104131) 2.4 yd from the TDB spot, turned 70 degrees.
-- Sourced: TDB 4.4.2 and 12.1.0 spawns 278346 and 278342 (as MoP e13ea3e2). The TDB spot puts Slagtree 1.9 yd from the anvil and
-- 3.5 yd from the forge, facing the anvil (0.61 rad); same z 9.16149 as Legion's. Yayo'jin: Wowhead MoP Classic pins (78.8, 78.4/78.6)
-- fit both spots (pin precision about 5 yd): only the TDB layout is evidence here, and it matches Legion's other Revantusk spawns.
-- Overwrites Legion rows: creature 104127 and 104131 position and orientation.
UPDATE `creature` SET `position_x`=-589.954,`position_y`=-4548.46,`position_z`=9.16149,`orientation`=0.610865 WHERE `guid`=104127 AND `id`=14737;
UPDATE `creature` SET `position_x`=-542.105,`position_y`=-4606.52,`position_z`=13.1482,`orientation`=1.81514 WHERE `guid`=104131 AND `id`=14739;
