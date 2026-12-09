-- Azshara: the Secret Lab Tourism Brochure (gameobject 201400, pages 3577 -> 3578) reads as lines, not as text full of "<br />".
-- Both pages carry HTML line breaks without the <HTML><BODY> wrapper the client needs to read a page as HTML, so the tags show
-- as text (MoP play test 2026-11-24 on page 3568; Legion fixed 3568 in 60e991ea and left these two to Azshara's port). The
-- breaks become plain newlines, as Legion's other multi-line plain pages; the frFR copies carry the same tags.
-- Ported-From: MoP 5.4.8 6e44eaf8. Overwrites page_text 3577, 3578 Text and their frFR page_text_locale Text, nothing else.
UPDATE `page_text` SET `Text` = REPLACE(`Text`, '<br />', CHAR(10)) WHERE `ID` IN (3577, 3578) AND `Text` LIKE '%<br />%';
UPDATE `page_text_locale` SET `Text` = REPLACE(`Text`, '<br />', CHAR(10)) WHERE `ID` IN (3577, 3578) AND `locale` = 'frFR' AND `Text` LIKE '%<br />%';
