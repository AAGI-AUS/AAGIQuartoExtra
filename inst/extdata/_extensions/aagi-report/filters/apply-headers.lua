-- Author: [Javier A. Fernandez](https://github.com/jafernandez01)

-- Splits the docx into a "title" section (title page + table of contents) and
-- the content section(s), so that:
--   * the title page uses the "first page" header/footer of template.docx
--   * page numbering starts at 0 on the title page and then simply continues,
--     also after landscape sections (see landscape.lua)
--
-- The last section of the document always takes its properties from
-- template.docx, so its sectPr must NOT restart the page numbering nor set a
-- title page. The r:id values must match template.docx (see landscape.lua).

local ooxml = function (s)
  return pandoc.RawBlock('openxml', s)
end

-- A4 portrait page with the template.docx margins
local page_props = [[
      <w:pgSz w:w="11900" w:h="16840" />
      <w:pgMar w:top="1440" w:right="1080" w:bottom="1440" w:left="1080" w:header="567" w:footer="113" w:gutter="0" />]]

local end_title_section = ooxml([[
<w:p>
  <w:pPr>
    <w:sectPr>
      <w:headerReference w:type="default" r:id="rId13" />
      <w:footerReference w:type="default" r:id="rId14" />
      <w:headerReference w:type="first" r:id="rId15" />
      <w:footerReference w:type="first" r:id="rId16" />
]] .. page_props .. [[

      <w:pgNumType w:start="0" />
      <w:titlePg />
    </w:sectPr>
  </w:pPr>
</w:p>
]])

local function is_page_break(block)
  return block and block.t == "RawBlock" and block.format == "openxml"
    and block.text:match('w:type="page"') ~= nil
end

local function is_landscape(block)
  return block and block.t == "Div" and block.classes:includes("landscape-section")
end

function Pandoc(doc)
  local blocks = doc.blocks

  -- Place the title section break right before the first level 1 heading
  -- (or at the start of the body if there is none)
  local first_h1 = 1
  for i, block in ipairs(blocks) do
    if block.t == "Header" and block.level == 1 then
      first_h1 = i
      break
    end
  end

  local new_blocks = {}
  for i, block in ipairs(blocks) do
    if i == first_h1 then
      -- the section break already starts a new page: drop a page break added
      -- by pagebreak-before-h1.lua so it doesn't leave a blank page
      if is_page_break(new_blocks[#new_blocks]) then
        table.remove(new_blocks)
      end
      table.insert(new_blocks, end_title_section)
    end

    -- A landscape section also ends with a section break (new page), so skip a
    -- page break right after it
    if not (is_page_break(block) and is_landscape(blocks[i - 1])) then
      table.insert(new_blocks, block)
    end
  end

  doc.blocks = new_blocks
  return doc
end
