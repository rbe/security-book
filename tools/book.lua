-- Adapts the Markdown of the book to the four output formats.
local html  = FORMAT:match('html')
local latex = FORMAT:match('latex')
local str   = pandoc.utils.stringify

-- Numbers. The Markdown files hold labels, and this pass turns them into numbers.
-- chapters/order.txt gives the order of the chapters and the parts they belong to.
-- "@wlan" becomes the number of the chapter in chapters/wlan, "@some-heading" the number of the
-- section with this heading, and "@zonen" the number of the figure images/zonen.svg.
-- With "-M part=2", only this part and the glossary remain, with the numbers of the whole book.
local function read_order()
  local chapters, parts = {}, {}
  for line in io.lines('chapters/order.txt') do
    local title = line:match('^#%s*(.-)%s*$')
    if title then parts[#parts + 1] = title
    elseif line:match('%S') then chapters[#chapters + 1] = {label = line:match('%S+'), part = #parts} end
  end
  return chapters, parts
end

local function caption(b, prev)
  return b.t == 'Para' and #b.content == 1 and b.content[1].t == 'Emph'
         and str(b):match('^Abbildung:') and prev and prev.t == 'Figure'
end

local function number(doc)
  local chapters, parts = read_order()
  local numbers, double, errors = {}, {}, {}
  local function define(label, n)
    if numbers[label] then double[label] = true end
    numbers[label] = n
  end

  -- Collect all numbers and write them into headings and captions. LaTeX numbers headings itself.
  local c, s, f, chapter_of = 0, 0, 0, {}
  for i, b in ipairs(doc.blocks) do
    if b.t == 'Header' and b.level == 1 then
      c, s, f = c + 1, 0, 0
      if not chapters[c] then error('More chapters than lines in chapters/order.txt') end
      define(chapters[c].label, tostring(c))
      if not latex then b.content = pandoc.Inlines('Kapitel ' .. c .. ': ') .. b.content end
    elseif b.t == 'Header' and b.level == 2 and not b.classes:includes('unnumbered') then
      s = s + 1
      define(b.identifier, c .. '.' .. s)
      if not latex then b.content = pandoc.Inlines(c .. '.' .. s .. ' ') .. b.content end
    elseif caption(b, doc.blocks[i - 1]) then
      f = f + 1
      doc.blocks[i - 1]:walk{Image = function(img)
        define(img.src:match('([^/]+)%.svg$') or img.src, c .. '.' .. f)
      end}
      b.content[1].content[1] = pandoc.Str('Abbildung ' .. c .. '.' .. f .. ':')
    end
    doc.blocks[i], chapter_of[i] = b, c
  end
  if c ~= #chapters then error('Fewer chapters than lines in chapters/order.txt') end

  -- Replace the labels. Pandoc reads "@label" in the text as a citation.
  local function resolve(label)
    if not numbers[label] then
      errors[#errors + 1] = 'unknown label @' .. label
    elseif double[label] or numbers[label .. '-1'] then
      -- pandoc adds "-1" to the second heading with the same text
      errors[#errors + 1] = 'label @' .. label .. ' fits several places'
    end
    return numbers[label] or '??'
  end
  local function in_code(el)
    el.text = el.text:gsub('(%u%l+n? )@([^%s%.,;:%)"]+)', function(word, label)
      if word:match('^Kapitel') or word:match('^Abschnitt') then return word .. resolve(label) end
    end)
    return el
  end
  local blocks = doc.blocks:walk{
    Cite = function(cite)
      local label = cite.citations[1].id
      local n = resolve(label)
      return cite.content:walk{Str = function(t)
        local from, to = t.text:find('@' .. label, 1, true)
        if from then return pandoc.Str(t.text:sub(1, from - 1) .. n .. t.text:sub(to + 1)) end
      end}
    end,
    Code = in_code, CodeBlock = in_code}
  if #errors > 0 then error('\n' .. table.concat(errors, '\n')) end

  -- Add the part headings, and keep only the wanted part
  local only = doc.meta.part and tonumber(str(doc.meta.part))
  local out, part, last = pandoc.Blocks{}, nil, nil
  for i, b in ipairs(blocks) do
    local n = chapter_of[i]
    local wanted = not only or chapters[n].part == only
    if wanted and chapters[n].part ~= part then
      part = chapters[n].part
      if latex then
        local title = parts[part]:gsub('^.-: ', '')
        out:insert(pandoc.RawBlock('latex', ('\\setcounter{part}{%d}\\part{%s}'):format(part - 1, title)))
      else
        out:insert(pandoc.Header(1, parts[part], pandoc.Attr('teil-' .. part, {'part'})))
      end
    end
    if wanted or chapters[n].label == 'glossar' then
      if latex and n ~= last then
        out:insert(pandoc.RawBlock('latex', ('\\setcounter{chapter}{%d}'):format(n - 1)))
      end
      last = n
      out:insert(b)
    end
  end
  doc.blocks = out
  if only then doc.meta.subtitle = parts[only] end
  return doc
end

-- 1. Collapsible answers: only HTML supports them, elsewhere <summary> becomes a bold line.
-- 2. The italic line "Abbildung: ..." becomes the caption of the figure.
local function blocks(bs)
  local out, wait = pandoc.Blocks{}, false
  for _, b in ipairs(bs) do
    local prev = out[#out]
    if not html and b.t == 'RawBlock' and b.format:match('html') then
      local t = b.text:match('<summary>(.-)</summary>')
      if t then out:insert(pandoc.Para{pandoc.Strong{pandoc.Str(t)}})
      elseif b.text:match('<summary>') then wait = true end
    elseif wait and (b.t == 'Plain' or b.t == 'Para') then
      out:insert(pandoc.Para{pandoc.Strong(b.content)}); wait = false
    elseif b.t == 'Para' and #b.content == 1 and b.content[1].t == 'Emph'
           and str(b):match('^Abbildung') and prev and prev.t == 'Figure' then
      out[#out] = pandoc.Figure(prev.content, {long = {pandoc.Plain(b.content[1].content)}}, prev.attr)
    else
      out:insert(b)
    end
  end
  return out
end

-- Images are at most as wide as the text.
-- "content/../images" becomes "images": with ".." in the path, pandoc leaves the PNG copies
-- out of the .docx, and older versions of Word show no picture.
local function image(i)
  i.src = i.src:gsub('[^/]+/%.%./', '')
  if not html and not i.attributes.width then i.attributes.width = '100%' end
  return i
end

-- Column widths follow the content: the longest word always fits, the rest is shared out.
local LINE = 84
local function tab(t)
  if html then return nil end
  local n, word, len = #t.colspecs, {}, {}
  for c = 1, n do word[c], len[c] = 3, 3 end
  local function scan(rows)
    for _, r in ipairs(rows) do
      for c, cell in ipairs(r.cells) do
        local s = str(cell.contents)
        len[c] = math.max(len[c], utf8.len(s) or #s)
        for w in s:gmatch('%S+') do word[c] = math.max(word[c], utf8.len(w) or #w) end
      end
    end
  end
  scan(t.head.rows)
  for _, b in ipairs(t.bodies) do scan(b.body) end
  local need, base = 0, 0
  for c = 1, n do need = need + len[c] + 2; base = base + word[c] + 2 end
  local w, sum = {}, 0
  if need <= LINE then
    for c = 1, n do w[c] = len[c] + 2 end
    sum = LINE
  else
    local rest, extra = math.max(0, LINE - base), 0
    for c = 1, n do extra = extra + math.min(len[c], 90) - math.min(word[c], 90) end
    for c = 1, n do
      w[c] = word[c] + 2 + (extra > 0 and rest * (math.min(len[c], 90) - word[c]) / extra or 0)
      sum = sum + w[c]
    end
  end
  for c = 1, n do t.colspecs[c] = {t.colspecs[c][1], w[c] / sum} end
  if latex then
    local size = n >= 6 and '\\scriptsize' or '\\small'
    return {pandoc.RawBlock('latex', '{' .. size), t, pandoc.RawBlock('latex', '}')}
  end
  return t
end

return {{Pandoc = number}, {Blocks = blocks}, {Image = image, Table = tab}}
