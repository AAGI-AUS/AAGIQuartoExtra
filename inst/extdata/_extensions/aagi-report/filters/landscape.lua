-- Author: [Javier A. Fernandez](https://github.com/jafernandez01)

local ooxml = function (s)
  return pandoc.RawBlock('openxml', s)
end

-- IMPORTANT: the r:id values below (rId13-rId16) must match the header and
-- footer relationships that pandoc writes for assets/template.docx:
--   rId13 = header1.xml, rId14 = footer1.xml, rId15 = header2.xml, rId16 = footer2.xml
-- If template.docx is edited/re-saved in Word, render a document with a
-- landscape-section, unzip the .docx and check word/_rels/document.xml.rels.
-- If the ids changed, update them here or headers/footers break (see #2).

-- Define the portrait section break with header and footer references
local end_portrait_section = ooxml [[
<w:p>
  <w:pPr>
    <w:sectPr>
      <w:headerReference w:type="default" r:id="rId13" />
      <w:footerReference w:type="default" r:id="rId14" />
      <w:headerReference w:type="first" r:id="rId15" />
      <w:footerReference w:type="first" r:id="rId16" />
      <w:titlePg w:val="1" />
    </w:sectPr>
  </w:pPr>
</w:p>
]]

-- Define the landscape section break with header and footer references
local end_landscape_section = ooxml [[
<w:p>
  <w:pPr>
    <w:sectPr>
      <w:pgSz w:h="11906" w:w="16838" w:orient="landscape" />
      <w:headerReference w:type="default" r:id="rId13"/>
      <w:headerReference w:type="first" r:id="rId13"/>
      <w:footerReference w:type="default" r:id="rId14"/>
      <w:footerReference w:type="first" r:id="rId14"/>
      <w:titlePg w:val="0" />
    </w:sectPr>
  </w:pPr>
</w:p>
]]

-- Define the portrait section break for subsequent 'landscape' Divs
local end_portrait_section_subsequent = ooxml [[
<w:p>
  <w:pPr>
    <w:sectPr>
      <w:titlePg w:val="0" />
    </w:sectPr>
  </w:pPr>
</w:p>
]]

-- Track the number of 'landscape' divs
local landscape_counter = 0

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
      -- Increment the counter every time a 'landscape' Div is encountered
      landscape_counter = landscape_counter + 1

      -- Insert portrait section break at the start of the div
      if landscape_counter == 1 then
        -- First 'landscape', add titlePg="1"
        div.content:insert(1, end_portrait_section)
      else
        -- Subsequent 'landscape', do not add titlePg
        div.content:insert(1, end_portrait_section_subsequent)
      end

      -- Insert landscape section break at the end of the div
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













