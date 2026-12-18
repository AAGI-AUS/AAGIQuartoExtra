-- aagi-colours.lua
-- Colour text with the AAGI palette in any output format:
--   [some text]{.aagi-blue}   [some text]{.aagi-green}   [some text]{.aagi-black}
-- PDF uses the colours defined in the LaTeX header (AAGIblue, ...), HTML an
-- inline style and Word a coloured run.

local colours = {
  ["aagi-blue"]  = { latex = "AAGIblue",  hex = "00808b" },
  ["aagi-green"] = { latex = "AAGIgreen", hex = "b6d438" },
  ["aagi-black"] = { latex = "AAGIblack", hex = "414042" },
}

local function escape_xml(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

function Span(span)
  for class, colour in pairs(colours) do
    if span.classes:includes(class) then
      if FORMAT:match("latex") then
        local out = pandoc.Inlines({ pandoc.RawInline("latex", "\\textcolor{" .. colour.latex .. "}{") })
        out:extend(span.content)
        out:insert(pandoc.RawInline("latex", "}"))
        return out
      elseif FORMAT:match("docx") then
        -- Word runs can't nest, so the coloured text is kept as plain text
        return pandoc.RawInline("openxml",
          '<w:r><w:rPr><w:color w:val="' .. colour.hex .. '"/></w:rPr>' ..
          '<w:t xml:space="preserve">' .. escape_xml(pandoc.utils.stringify(span.content)) .. '</w:t></w:r>')
      elseif FORMAT:match("html") or FORMAT:match("revealjs") then
        span.attributes.style = "color: #" .. colour.hex .. ";" .. (span.attributes.style or "")
        return span
      end
    end
  end
end
