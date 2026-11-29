-- Hillsbrad Foothills, Glorious Harvest (28114): the Infested Bear 47204 is drawn with the bear model it had on MoP, so its
-- Creeper Eggs sit upright on its back again, as they did there.
--
-- The server data is the same as MoP's (vehicle 1251, eight egg accessories); the client data is not. Display 31588 is
-- CreatureModelData 83 (creature\bear\bear.m2, file 123040), texture BearSkinBlueDiseased, scale 1.5 in the 5.4.8 DBC, but
-- CreatureModelData 8575 (the HD bear, file 1266661, texture 1266695) in the 7.3.5 DB2. The seats hang the eggs on the model's
-- ChestBloodBack (VehicleSeat AttachmentID 10 -> g_vehicleGeoComponentLinks[10] = attachment 16), which on the HD bear is a
-- differently turned spine bone: the eggs lay forward along the bear.
-- 7.3.5 has the MoP look as its own display: 70191 is CreatureModelData 83, texture 123044 (creature\bear\bearskinbluediseased.blp),
-- scale 1.5, every other column the same as 31588 (both DB2 rows compared in full). Only Mange 50931 uses it (no spawns).
-- Noxious Ironfur 39850 keeps 31588.
UPDATE `creature_template_wdb` SET `Displayid1`=70191 WHERE `Entry`=47204;

-- 70191 gets the bounding radius and combat reach of 31588 (MoP's for this model at scale 1.5; Legion had 1 and 1).
UPDATE `creature_model_info` SET `BoundingRadius`=0.9165, `CombatReach`=2.25 WHERE `DisplayID`=70191;
