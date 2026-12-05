-- Northern Barrens: Olgra's grave marker (Humble Monument 195119 at Grol'dom Farm, page 3568) reads as lines, not as text
-- full of "<br />".
-- The page carries HTML line breaks without the <HTML><BODY> wrapper the client needs to read it as HTML, so the tags show
-- as text (MoP play test 2026-11-24; Legion has the same row, and its frFR copy the same tags). The breaks become plain
-- newlines, as Legion's other multi-line plain pages. Only this zone's page: the 14 other pages with the same fault (3567,
-- 3577, 3578, 3616-3621, 3737-3742, 3744, 3755; Darkshore, Azshara and elsewhere) are left to their zones' ports.
UPDATE `page_text` SET `Text` = REPLACE(`Text`, '<br />', CHAR(10)) WHERE `ID` = 3568 AND `Text` LIKE '%<br />%';
UPDATE `page_text_locale` SET `Text` = REPLACE(`Text`, '<br />', CHAR(10)) WHERE `ID` = 3568 AND `locale` = 'frFR' AND `Text` LIKE '%<br />%';
