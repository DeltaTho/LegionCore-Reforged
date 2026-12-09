-- Azshara, Temple of Zin-Malor (Head of the Snake 14484): the Impaling Spine 200301 Lord Kassarus's spine leaves on the
-- ground (69463 -> 69481 summons the object for 30 s) gives the spine item again: opening it casts Impaling Spine 69465
-- (creates item 49649, the +100 % damage throw 69466) and uses the object up. Legion's template had Data10 (spell) and
-- Data5 (consumable) at 0, so the object opened and gave nothing. Sourced: TDB 12.1 gameobject_template 200301
-- (Data5 1, Data10 69465, build 32305). Legion-only fault (MoP had the row right).
UPDATE `gameobject_template` SET `Data5` = 1, `Data10` = 69465 WHERE `entry` = 200301 AND `type` = 10;
