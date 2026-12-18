-- Author: [Javier A. Fernandez](https://github.com/jafernandez01)

local ooxml = function (s)
  return pandoc.RawBlock('openxml', s)
end

-- IMPORTANT: the r:id values below (rId13-rId14), and rId15-rId16 in
-- apply-headers.lua, must match the header and footer relationships that
-- pandoc writes for assets/template.docx:
--   rId13 = header1.xml, rId14 = footer1.xml, rId15 = header2.xml, rId16 = footer2.xml
-- If template.docx is edited/re-saved in Word, render a document with a
-- landscape-section, unzip the .docx and check word/_rels/document.xml.rels.
-- If the ids changed, update them here or headers/footers break (see #2).
--
-- Each section break carries the A4 page size and the template.docx margins
-- (otherwise Word falls back to its defaults) and no pgNumType, so the page
-- numbering simply continues. The title page section is set up in
-- apply-headers.lua.

-- Section break ending the portrait content before a landscape section
local end_portrait_section = ooxml [[
<w:p>
  <w:pPr>
    <w:sectPr>
      <w:headerReference w:type="default" r:id="rId13" />
      <w:footerReference w:type="default" r:id="rId14" />
      <w:pgSz w:w="11900" w:h="16840" />
      <w:pgMar w:top="1440" w:right="1080" w:bottom="1440" w:left="1080" w:header="567" w:footer="113" w:gutter="0" />
    </w:sectPr>
  </w:pPr>
</w:p>
]]

-- Section break ending the landscape section
local end_landscape_section = ooxml [[
<w:p>
  <w:pPr>
    <w:sectPr>
      <w:headerReference w:type="default" r:id="rId13" />
      <w:footerReference w:type="default" r:id="rId14" />
      <w:pgSz w:w="16840" w:h="11900" w:orient="landscape" />
      <w:pgMar w:top="1080" w:right="1440" w:bottom="1080" w:left="1440" w:header="567" w:footer="113" w:gutter="0" />
    </w:sectPr>
  </w:pPr>
</w:p>
]]

-- LateX commands for starting and ending a landscape section
local landscape_start_pdf = pandoc.RawBlock('latex', '\\begin{landscape}')
local landscape_end_pdf = pandoc.RawBlock('latex', '\\end{landscape}')

-- Typst-specific landscape orientation
local landscape_start_typst = pandoc.RawBlock('typst', '#set page(flipped: true)')
local landscape_end_typst = pandoc.RawBlock('typst', '#set page(flipped: false)')

-- Main Div function to apply transformations for DOCX and PDF formats
function Div (div)
  if div.classes:includes 'landscape-section' then
    if FORMAT:match 'docx' then
      -- End the portrait section before the div, and the landscape one after it
      div.content:insert(1, end_portrait_section)
      div.content:insert(end_landscape_section)

    elseif FORMAT:match 'latex' then
      -- PDF-specific landscape orientation using LaTeX
      div.content:insert(1, landscape_start_pdf)
      div.content:insert(landscape_end_pdf)

    elseif FORMAT:match 'typst' then
      -- Typst-specific landscape orientation
      div.content:insert(1, landscape_start_typst)
      div.content:insert(landscape_end_typst)
    end
    return div
  end
end
