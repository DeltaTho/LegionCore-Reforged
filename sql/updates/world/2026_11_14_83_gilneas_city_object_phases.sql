-- Gilneas City: Merchant Square doors, its mailbox, the Cathedral Gate, the crow traps and the Military District props
-- carry phase masks, not phase ids
-- 170/171/172/182/194 are phase ids typed into phaseMask; read as masks they light random bits (171 includes 0x1).
-- Translation: Legion bit n = phase 169+n (169 -> 0x1, 170 -> 0x2, 171 -> 0x4, 172 -> 0x8, 179 -> 0x400).
-- Merchant Square doors: the sniff has one door per spot in phase group 379 = {169,170,171,172}; the 12 mask-1 doors stay
-- for the opening, their 12 scripted twins take 0x2|0x4|0x8, the two doors without a twin and the mailbox all four bits.
UPDATE `gameobject` SET `phaseMask`=14 WHERE `id`=195327 AND `guid` IN (46922,46923,46924,46925,46926,46927,46928,46930,46931,46934,46935,47149);
UPDATE `gameobject` SET `phaseMask`=15 WHERE `id`=195327 AND `guid` IN (46908,46929);
UPDATE `gameobject` SET `phaseMask`=15 WHERE `id`=202591 AND `guid`=46933;
-- Cathedral Gate 204986: sniff phase group 379; the other gate model 202191 on the same spot: sniff phase 170.
UPDATE `gameobject` SET `phaseMask`=15 WHERE `id`=204986 AND `guid`=47178;
UPDATE `gameobject` SET `phaseMask`=2 WHERE `id`=202191 AND `guid`=47148;
-- Military District props 195453/195454/195465/195466: sniff phase group 507 = {171,172,179} -> 0x4|0x8|0x400.
UPDATE `gameobject` SET `phaseMask`=1036 WHERE `guid` IN (46936,46937,46938,46939) AND `id` IN (195453,195454,195465,195466);
-- Crow Scatter Traps follow their crows (sniff phases 170/171/172 = Legion 0x2/0x4/0x8).
UPDATE `gameobject` SET `phaseMask`=2 WHERE `id`=207417 AND `guid`=46932;
UPDATE `gameobject` SET `phaseMask`=4 WHERE `id`=207417 AND `guid`=46940;
UPDATE `gameobject` SET `phaseMask`=8 WHERE `id`=207417 AND `guid`=46941;
