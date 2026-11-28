-- .smoke: read-only visibility report for the headless smoke runner (cs_smoke.cpp), GM level 3 like .debug phase
DELETE FROM `command` WHERE `name` IN ('smoke', 'smoke near', 'smoke guid');
INSERT INTO `command` (`name`, `security`, `help`) VALUES
('smoke', 3, 'Syntax: .smoke $subcommand\nType .smoke to see the list of possible subcommands or .help smoke $subcommand to see info on subcommands'),
('smoke near', 3, 'Syntax: .smoke near c|go #entry [#radius [$tag]]\n\nList every creature (c) or gameobject (go) of #entry within #radius yards (default 100, at most 250) of the selected player or yourself, in any phase, one SMOKE line each: phase mask and ids, whether the player is in its phase, can see it and has it at the client, flags, auras and the hide cause; $tag is echoed in the first and last line. Changes nothing.'),
('smoke guid', 3, 'Syntax: .smoke guid c|go #spawnguid [$tag]\n\nReport the live creature (c) or gameobject (go) of one spawn row, in any phase, for the selected player or yourself: SMOKE lines as for .smoke near, and a reason when it is not found (badcoord, nospawnrow, othermap, gridunloaded, notinworld). Changes nothing.');
