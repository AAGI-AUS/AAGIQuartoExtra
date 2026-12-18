-- This filter adds the email address of the author below authors block

function Pandoc(doc)
  -- Nothing to add without both an email and a date to place it before
  if not doc.meta.email or not doc.meta.date then
    return doc
  end

  local email = pandoc.utils.stringify(doc.meta.email)

  -- Add the email address before the date block
  doc.meta.date = pandoc.MetaInlines({pandoc.LineBreak(),pandoc.Str("email: " .. email), pandoc.LineBreak(),pandoc.LineBreak(),pandoc.LineBreak(), pandoc.Str(pandoc.utils.stringify(doc.meta.date)) })

  return doc
end
