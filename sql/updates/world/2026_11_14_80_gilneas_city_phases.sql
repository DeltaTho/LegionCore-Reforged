-- Gilneas City: each stage of the worgen intro shows only its own people
-- Legion kept the worgen-attack layer (59073, mask 0x2) for ever and always added mask 0x1 in the city, so the opening crowd
-- (Prince Liam 34850, his guards, the panicked citizens) stood beside the attack, and the attack stayed after the bite.

-- 59073 ends when The Rebel Lord's Arsenal (14159) is rewarded, as in the sniff (TDB 4.4.2 = 12.1.0: end 14159, status 43);
-- Josiah's script already removes it then, and the row no longer puts it back. The start (14091 taken) stays Legion's.
UPDATE `spell_area` SET `quest_end`=14159, `quest_end_status`=43
 WHERE `spell`=59073 AND `area`=4755 AND `quest_start`=14091 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2;

-- Phase 169 rule (TC PhaseShift: the default phase only when the player has no other phase): the city definition keeps its
-- terrain swap 638 but no longer adds mask 0x1; the core gives 0x1 by itself while the player has no phase aura.
UPDATE `phase_definitions` SET `phasemask`=0 WHERE `zoneId`=4755 AND `entry`=1;
-- The four city spirit healers were seen in every stage through that 0x1 (two at mask 1, two at 65535, which stops at
-- 0x8000 while the battle stage gives only 0x40000/0x80000/0x200000): PHASEMASK_ANYWHERE keeps them in every stage.
UPDATE `creature` SET `phaseMask`=4294967295 WHERE `guid` IN (148022,148792,196632,196633) AND `id`=6491;

-- Krennan Aranas in the tree (35753) belongs to the bitten stage only (sniff phase 171), not to the opening or the attack.
UPDATE `creature` SET `phaseMask`=4 WHERE `guid`=255789 AND `id`=35753;

-- The Last Stand layer (67789, mask 0x400: cathedral stalkers, the pillory trio in Duskhaven) ends when Last Chance at
-- Humanity (14375) is rewarded, as MoP's chain and the sniff's stage cut (phase 179 only up to the pillory) do; Legion's rows
-- had no end, so the cathedral fight and the pillory trio stayed for the rest of the zone. The 4786 row (until 14375) stays.
UPDATE `spell_area` SET `quest_end`=14375, `quest_end_status`=43
 WHERE `spell`=67789 AND `area` IN (4714,4755) AND `quest_start`=14222 AND `aura_spell`=0 AND `racemask`=0 AND `classmask`=0 AND `active_event`=0 AND `gender`=2;

-- Merchant Square's attack belongs to the attack stage only (sniff: Prince Liam 34913, the guards 34916 and the Rampaging
-- Worgen 34884 all phase 170; Slain Guards 39095 group 371 = {169,170}); Legion had part of them at 6 / 7, so the bitten
-- stage still showed the fight.
UPDATE `creature` SET `phaseMask`=2 WHERE `map`=654 AND `id` IN (34913,34916,34884) AND `phaseMask`=6;
UPDATE `creature` SET `phaseMask`=3 WHERE `map`=654 AND `id`=39095 AND `phaseMask`=7;
