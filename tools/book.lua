-- Adapts the Markdown of the book to the four output formats, for the English and the German edition.
local html  = FORMAT:match('html')
local latex = FORMAT:match('latex')
local str   = pandoc.utils.stringify

-- The words that the filter itself writes. The metadata file of the edition sets "lang".
local WORDS = {
  en = {chapter = 'Chapter', glossary = 'Glossary', at_the_end = 'at the end', part = 'part',
        intro = 'These are the terms that occur in this part, with their German names and the chapter ' ..
                'that explains them. The chapter numbers are those of the whole book.',
        untranslated = 'This chapter has not been translated yet. Here is the German text.'},
  de = {chapter = 'Kapitel', glossary = 'Glossar', at_the_end = 'am Ende', part = 'Teil',
        intro = 'Hier stehen die Begriffe, die in diesem Teil vorkommen, mit der englischen Bezeichnung und dem ' ..
                'Kapitel, das sie erklärt. Die Kapitelnummern gelten für das ganze Buch.',
        untranslated = 'Dieses Kapitel ist noch nicht übersetzt. Hier steht der englische Text.'},
}
local lang, words

-- Numbers. The Markdown files hold labels, and this pass turns them into numbers.
-- chapters/order.txt gives the order of the chapters and the parts they belong to.
-- "@memory" becomes the number of the chapter in chapters/memory, "@some-heading" the number of
-- the section with this heading, and "@one-byte" the number of the figure images/one-byte.svg.
-- Both editions use the same labels: a German heading names the English one, "## Titel {#some-heading}",
-- and "one-byte.de.svg" has the label of "one-byte.svg".
-- With "-M part=2", only this part remains, with the numbers of the whole book and a glossary of
-- its own terms.
local function read_order()
  local chapters, parts = {}, {}
  for line in io.lines('chapters/order.txt') do
    local title = line:match('^#%s*(.-)%s*$')
    if title then
      -- "Part I: English title | Teil I: German title"
      local english, german = title:match('^(.-)%s*|%s*(.+)$')
      parts[#parts + 1] = lang == 'de' and german or english or title
    elseif line:match('%S') then chapters[#chapters + 1] = {label = line:match('%S+'), part = #parts} end
  end
  return chapters, parts
end

local function caption(b, prev)
  return b.t == 'Para' and #b.content == 1 and b.content[1].t == 'Emph'
         and (str(b):match('^Figure[ :]') or str(b):match('^Abbildung[ :]')) and prev and prev.t == 'Figure'
end

-- The name of a part in a sentence: "part III" from "Part III: Turning ideas into software fast"
local function part_name(title)
  return title:match('^[^:]+'):gsub('^%a+', words.part)
end

-- Does the text use the term? Endings are allowed, so that "Relationale Datenbank" also finds
-- "relationalen Datenbanken", and "library" finds "libraries".
local function uses(text, term)
  local pattern = {}
  for w in term:gmatch('%S+') do
    if lang == 'de' then w = w:gsub('e$', '') end
    w = w:gsub('%p', '%%%0')
    if lang == 'en' then w = w:gsub('y$', '[yi]') end
    if #pattern == 0 and (lang == 'en' or term:find(' ')) then
      w = w:gsub('^%a', function(a) return '[' .. a:upper() .. a:lower() .. ']' end)
    end
    pattern[#pattern + 1] = w .. '%l?%l?'
  end
  return text:find('%f[%w\128-\255%-]' .. table.concat(pattern, '%s') .. '%f[^%w\128-\255%-]') ~= nil
end

-- These terms are also everyday words ("a tree in the garden"). Before
-- the part that explains them, they count only when the text names them in bold.
-- The sixth field of the glossary names the languages in which that holds.
local function read_everyday()
  local everyday = {}
  for line in io.lines('chapters/glossary/scripts/glossary.txt') do
    local english, german, languages = line:match('^[^|]*|([^|]*)|([^|]*)|[^|]*|[^|]*|([^|]*)$')
    if languages and (languages:find(lang) or languages == 'both') then
      everyday[lang == 'de' and german or english:gsub(' %(.*', '')] = true
    end
  end
  return everyday
end

-- The glossary of a single part: an unnumbered chapter with the terms that this part explains or uses.
local function part_glossary(blocks, text, bold, chapters, parts, only)
  local out, letter, everyday = pandoc.Blocks{}, nil, read_everyday()
  out:insert(pandoc.Header(1, words.glossary, pandoc.Attr('glossary', {'unnumbered'})))
  out:insert(pandoc.Para(pandoc.Inlines(words.intro)))
  for _, b in ipairs(blocks) do
    if b.t == 'Header' then letter = b.level == 3 and b or nil end
    local first = b.t == 'Para' and b.content[1]
    local source = b.t == 'Para' and b.content[#b.content]
    local n = first and first.t == 'Strong' and source.t == 'Emph'
              and tonumber(str(source):match('^' .. words.chapter .. ' (%d+)$'))
    if n then
      local part, term = chapters[n].part, str(first)
      local guess = part > only and everyday[term]
      if part == only or bold[term] or not guess and uses(text, term) then
        if part ~= only then
          source.content:extend(pandoc.Inlines(' in ' .. part_name(parts[part])))
        end
        if letter then out:insert(letter); letter = nil end
        out:insert(b)
      end
    end
  end
  return out
end

-- In the PDF of a single part, a reference to another part names it: "chapters 28 and 30 in part III".
-- References joined by "," or "and" form a group. The part stands once for neighbours in the same
-- part, and not at all where the paragraph names it anyway. part(el) is the part a reference leads to.
local joints = {[','] = true, ['and'] = true, ['or'] = true, ['to'] = true, ['und'] = true, ['oder'] = true, ['bis'] = true}
local function name_parts(list, part, parts, only)
  local out, group, text = pandoc.Inlines{}, {}, str(list):gsub('Part ', 'part ')
  local function close()
    local mixed = false
    for _, ref in ipairs(group) do mixed = mixed or ref.part ~= only end
    for i = #group, 1, -1 do
      local name = part_name(parts[group[i].part])
      if mixed and not (group[i + 1] and group[i + 1].part == group[i].part)
         and not text:find(name .. '%f[^%w]') then
        out:insert(group[i].at + 1, pandoc.Str(' in ' .. name:gsub(' ', '\u{A0}')))
      end
    end
    group = {}
  end
  for _, el in ipairs(list) do
    if part(el) then group[#group + 1] = {part = part(el), at = #out + 1}
    elseif el.t ~= 'Space' and el.t ~= 'SoftBreak' and not joints[str(el)] then
      close()
    end
    out:insert(el)
  end
  close()
  return out
end

-- Until a chapter is translated, the text in the other language stands in for it.
local function untranslated(c)
  local file = PANDOC_STATE.input_files[c]
  return file and (file:match('%.de%.md$') ~= nil) ~= (lang == 'de')
end

local function number(doc)
  lang = str(doc.meta.lang or 'en'):sub(1, 2)
  words = WORDS[lang]
  local chapters, parts = read_order()
  local numbers, part_of, double, errors = {}, {}, {}, {}
  local c, s, f, chapter_of = 0, 0, 0, {}  -- chapter, section, figure
  local function define(label, n)
    if numbers[label] then double[label] = true end
    numbers[label], part_of[label] = n, chapters[c].part
  end

  -- Collect all numbers and write them into headings and captions. LaTeX numbers headings itself.
  for i, b in ipairs(doc.blocks) do
    if b.t == 'Header' and b.level == 1 then
      c, s, f = c + 1, 0, 0
      if not chapters[c] then error('More chapters than lines in chapters/order.txt') end
      define(chapters[c].label, tostring(c))
      if not latex then b.content = pandoc.Inlines(words.chapter .. ' ' .. c .. ': ') .. b.content end
    elseif b.t == 'Header' and b.level == 2 and not b.classes:includes('unnumbered') then
      s = s + 1
      define(b.identifier, c .. '.' .. s)
      if not latex then b.content = pandoc.Inlines(c .. '.' .. s .. ' ') .. b.content end
    elseif caption(b, doc.blocks[i - 1]) then
      f = f + 1
      doc.blocks[i - 1]:walk{Image = function(img)
        local name = img.src:match('([^/]+)%.svg$') or img.src
        define(name:gsub('%.de$', ''), c .. '.' .. f)
      end}
      b.content[1].content[1] = pandoc.Str(str(b):match('^%a+') .. ' ' .. c .. '.' .. f .. ':')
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
    el.text = el.text:gsub('(%a+ )@([^%s%.,;:%)"]+)', function(word, label)
      local w = word:lower()
      if w:match('^chapter') or w:match('^section') or w:match('^kapitel') or w:match('^abschnitt') then
        return word .. resolve(label)
      end
    end)
    return el
  end
  local only = doc.meta.part and tonumber(str(doc.meta.part))
  if only then
    local function part(el)
      local label = el and el.t == 'Cite' and el.citations[1].id
      return label and label ~= 'glossary' and part_of[label]
    end
    local filter = {Inlines = function(list)
      -- "in the glossary (chapter @glossary)." becomes "in the glossary at the end."
      for i = #list - 3, 1, -1 do
        if (str(list[i]) == '(chapter' or str(list[i]) == '(Kapitel') and list[i + 2].t == 'Cite'
           and list[i + 2].citations[1].id == 'glossary' then
          list[i] = pandoc.Str(words.at_the_end .. str(list[i + 3]):gsub('^%)', ''))
          for _ = 1, 3 do list:remove(i + 1) end
        end
      end
      return name_parts(list, part, parts, only)
    end}
    for i, b in ipairs(doc.blocks) do
      local chapter = chapters[chapter_of[i]]
      if chapter.part == only and chapter.label ~= 'glossary' then doc.blocks[i] = pandoc.Blocks{b}:walk(filter)[1] end
    end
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
  local out, part, last = pandoc.Blocks{}, nil, nil
  local glossary, text, bold = pandoc.Blocks{}, {}, {}
  for i, b in ipairs(blocks) do
    local n = chapter_of[i]
    local wanted = not only or chapters[n].part == only
    if only and chapters[n].label == 'glossary' then
      glossary:insert(b)
      wanted = false
    elseif only and wanted then
      -- Paragraph by paragraph: str() of a whole table joins its cells without a space.
      local function add(el) text[#text + 1] = str(el) end
      pandoc.Blocks{b}:walk{Header = add, Para = add, Plain = add, CodeBlock = add,
                            Strong = function(s) bold[str(s)] = true end}
    end
    if wanted and chapters[n].part ~= part then
      part = chapters[n].part
      if latex then
        local title = parts[part]:gsub('^.-: ', '')
        out:insert(pandoc.RawBlock('latex', ('\\setcounter{part}{%d}\\part{%s}'):format(part - 1, title)))
      else
        out:insert(pandoc.Header(1, parts[part], pandoc.Attr('part-' .. part, {'part'})))
      end
    end
    if wanted then
      if latex and n ~= last then
        out:insert(pandoc.RawBlock('latex', ('\\setcounter{chapter}{%d}'):format(n - 1)))
      end
      out:insert(b)
      if n ~= last and untranslated(n) then out:insert(pandoc.Para{pandoc.Emph(words.untranslated)}) end
      last = n
    end
  end
  if only then
    text = table.concat(text, ' '):gsub('\u{201E}', ' '):gsub('\u{201C}', ' '):gsub('\u{201D}', ' ')
    out:extend(part_glossary(glossary, text, bold, chapters, parts, only))
    doc.meta.subtitle = parts[only]
  end
  doc.blocks = out
  return doc
end

-- 1. Collapsible answers: only HTML supports them, elsewhere <summary> becomes a bold line.
-- 2. The italic line "Figure: ..." or "Abbildung: ..." becomes the caption of the figure.
local function blocks(bs)
  local out, wait = pandoc.Blocks{}, false
  for _, b in ipairs(bs) do
    local prev = out[#out]
    if not html and b.t == 'RawBlock' and b.format:match('html') then
      local t = b.text:match('<summary>(.-)</summary>')
      if t then out:insert(pandoc.Para{pandoc.Strong{pandoc.Str(t)}})
      elseif b.text:match('<summary>') then wait = true end  -- pandoc splits <summary>Text</summary>
    elseif wait and (b.t == 'Plain' or b.t == 'Para') then
      out:insert(pandoc.Para{pandoc.Strong(b.content)}); wait = false
    elseif caption(b, prev) then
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

-- The label beside a code block says where the code belongs: ```console {on="fw, OpenBSD 8.0, pf"}
-- The first part is the machine or the system, and each part gets a line of its own.
-- PDF, Word and LibreOffice show it in the margin, HTML too if the window is wide enough.
local function code(b)
  local on = b.attributes.on
  if not on then return nil end
  b.attributes.on, b.attributes.file = nil, nil  -- "file" is for tools/export.py
  local parts = pandoc.List{}
  for part in on:gmatch('[^,%s][^,]*') do parts:insert(part) end
  if latex then
    local rest = table.concat(parts, '\\\\', 2)
    return {pandoc.RawBlock('latex', ('\\begin{labelled}{%s}{%s}'):format(parts[1], rest)), b,
            pandoc.RawBlock('latex', '\\end{labelled}')}
  elseif FORMAT == 'odt' then
    local lines = ('<text:span text:style-name="Strong_20_Emphasis">%s</text:span>'):format(parts[1])
    for i = 2, #parts do lines = lines .. '<text:line-break/>' .. parts[i] end
    return {pandoc.RawBlock('opendocument',
      '<text:p text:style-name="Code_20_Label_20_Anchor"><draw:frame draw:style-name="Code_20_Label_20_Frame" ' ..
      'text:anchor-type="paragraph" svg:x="-0.92in" svg:y="0.05in" svg:width="0.85in"><draw:text-box fo:min-height="0.1in">' ..
      '<text:p text:style-name="Code_20_Label">' .. lines .. '</text:p></draw:text-box></draw:frame></text:p>'), b}
  end
  if html then
    local label = parts:map(function(part) return pandoc.Span(pandoc.Str(part)) end)
    return pandoc.Div({pandoc.Div(pandoc.Plain(label), pandoc.Attr('', {'on'})), b}, pandoc.Attr('', {'code'}))
  end
  local lines = ('<w:r><w:rPr><w:b/></w:rPr><w:t>%s</w:t></w:r>'):format(parts[1])
  for i = 2, #parts do lines = lines .. ('<w:r><w:br/><w:t>%s</w:t></w:r>'):format(parts[i]) end
  return {pandoc.RawBlock('openxml', '<w:p><w:pPr><w:pStyle w:val="CodeLabel"/><w:keepNext/><w:framePr w:w="1180" ' ..
          'w:hSpace="60" w:wrap="around" w:vAnchor="text" w:hAnchor="page" w:x="200" w:y="60"/></w:pPr>' .. lines .. '</w:p>'), b}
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
    -- A thin line between the rows
    local first = true
    for _, body in ipairs(t.bodies) do
      for _, row in ipairs(body.body) do
        local cell = row.cells[1].contents
        if not first then
          local line = pandoc.RawInline('latex', '\\rowline ')
          if cell[1] and cell[1].content then cell[1].content:insert(1, line) else cell:insert(1, pandoc.Plain{line}) end
          row.cells[1].contents = cell
        end
        first = false
      end
    end
    local size = n >= 6 and '\\scriptsize' or '\\small'
    return {pandoc.RawBlock('latex', '{' .. size), t, pandoc.RawBlock('latex', '}')}
  end
  return t
end

-- In print, a long path in a sentence may break after a slash
local function breakable(b)
  return b:walk{Code = function(c)
    if #c.text < 20 or not c.text:find('/.') then return nil end
    local pieces = pandoc.Inlines{}
    for piece in c.text:gmatch('[^/]*/*') do
      if piece ~= '' then
        if #pieces > 0 then pieces:insert(pandoc.RawInline('latex', '\\allowbreak{}')) end
        pieces:insert(pandoc.Code(piece, c.attr))
      end
    end
    return pieces
  end}
end

return {{Pandoc = number}, {Blocks = blocks}, {Image = image, Table = tab, CodeBlock = code},
        latex and {Para = breakable, Plain = breakable} or {}}
