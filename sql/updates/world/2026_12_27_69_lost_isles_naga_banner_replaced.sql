-- The Lost Isles, 24858 "Bilgewater Cartel Represent": the used Naga Banner 202133 stayed up for a minute beside the
-- Bilgewater Cartel banner 202134 that spell 71857 summons on its point for 30 s (all 37 banners alike).
-- Cause: a used goober stays in GO_STATE_ACTIVE for its autoClose time and only then despawns for its respawn time
-- (GameObject.cpp, GO_ACTIVATED -> GO_JUST_DEACTIVATED); with autoClose (Data3) 0 this core waits 60 s instead
-- (GameObject::Use, "GetAutoCloseTime() ? GetAutoCloseTime() : 60"). The model (na_banner01.m2) looks the same in
-- either state, so for 30 s both banners stood on one point, then neither for the rest.
-- Data3 0 -> 1000 ms (GetAutoCloseTime() = 1 s): the Naga Banner despawns 1-2 s after use and returns after its
-- spawntimesecs (120 s). The sniffed value is 0 (TDB 4.4.2, VerifiedBuild 15595 here); 1000 is our own choice to get
-- "you blew up their banners and replaced them with our own" (quest text) on this core. Nothing else changes.
UPDATE `gameobject_template` SET `Data3` = 1000 WHERE `entry` = 202133 AND `type` = 10 AND `Data3` IN (0, 1000);
