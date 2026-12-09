-- Azshara: eighteen kinds of mobs fight by their SmartAI rows: timed casts, kiting, fleeing and enrage at low health.
--
-- What the player sees: the naga of the coast (Spitelash Screamer, Myrmidon, Invader), the Blackmaw furbolgs, the
-- Talrendis elves (Biologist, Ambassador, Lorekeeper, Glaive Thrower, Commander Jarrodenus), Bingham Gadgetspring,
-- Captain Grunwald and his bodyguards, the Valormok Grunts, The Evalcharr and the Yellowfin Sharks cast on the timers
-- and at the ranges and health their rows give, casters stand back and flee at 15 % health, and the Bilgewater Seals
-- use Flipper Thwack at all. Before, each had smart_scripts rows and an empty AIName: the generic AI ran instead and
-- cast the creature_template_spell list on its own timers, so the same spells were cast, without the rows' conditions;
-- the Seal has no list and cast nothing; Heroic Strike (Bodyguard), Enrage and Shoot (Valormok Grunt) are in the rows only.
-- SmartAI ignores creature_template_spell. Compared per entry (2026-12-08): every list spell is also a row, except
-- Fireball 21549 on The Evalcharr (in neither TDB nor MoP for him: UWOW residue, dropped) and Whirlwind 41057 on the
-- Blackmaw Warrior (the hit that Whirlwind 41056 triggers; 41056 stays). Nothing a TDB or MoP row casts is lost.
-- Every spell of these rows exists in 7.3.5 (checked against the Spell DB2). TDB 12.1 has AIName SmartAI on all of them.
-- Removed: five "Say Text at 15% HP" rows whose creature_text group does not exist (MoP has none either); the flee
-- row beside each already sends the flee emote (FLEE_FOR_ASSIST withEmote).
-- Left dormant: Explosives Stockpile 35296 (its death cast 67294 "Shoot Me Cue" cues nothing in Legion), Evol Fingers
-- 49895 (a trainer's imp summon; TDB has no SmartAI on him), High Priestess Silthera 36873 and Private Worcester 36752
-- (their quest scopes); Mountainfoot Grunt 36936 is switched on by 2026_12_29_16; Spitelash Battlemaster 7885 and
-- Enchantress 7886 by 2026_12_30_10 (Eldarath); Lorekeeper Amberwind 36594 by 2026_12_30_54 (her construct summon).
DELETE FROM `smart_scripts` WHERE `source_type` = 0 AND `action_type` = 1 AND `action_param1` = 0
  AND ((`entryorguid` IN (6193, 36614, 36849) AND `id` = 13) OR (`entryorguid` = 36015 AND `id` = 20)
    OR (`entryorguid` = 36611 AND `id` = 2));
UPDATE `creature_template` SET `AIName` = 'SmartAI' WHERE `AIName` = '' AND `ScriptName` = '' AND `entry` IN
  (6193, 6196, 8660, 36012, 36013, 36015, 36407, 36611, 36614, 36680, 36688, 36815, 36849, 36884,
   36890, 36989, 37740, 37741);

-- Warlord Krellian cleaved himself (the row aimed Cleave 15496 at SELF; Legion lets a caster hit itself with an enemy spell).
UPDATE `smart_scripts` SET `target_type` = 2 WHERE `entryorguid` = 8408 AND `source_type` = 0 AND `id` = 1 AND `action_type` = 11 AND `action_param1` = 15496;
-- Talrendis Glaive Thrower: row 0 linked to row 1, which is not a LINK row ("Link Event 1 not found" on every aggro;
-- row 1 runs on its own timer anyway). TDB 12.1 has link 0.
UPDATE `smart_scripts` SET `link` = 0 WHERE `entryorguid` = 36890 AND `source_type` = 0 AND `id` = 0 AND `link` = 1;
