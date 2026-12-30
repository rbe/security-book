-- Makes every reference of the book a link: tools/book.lua calls add() once the headings and figures have their numbers.
--
-- What becomes a link                                             Where it leads
--   chapter @vpn, section @operation, figure @tunnel, part @part-3  the heading, the figure, the part
--   [1, 2]                                                          the entries under "Sources"
--   the list "New terms"                                            the entries in the glossary
--   part B, step 3, question 2, rule 7, risk 1, ...                 the paragraph, heading, list item, table row or code
--                                                                   (all words are in COUNTED)
--   source 4, in the list of sources                                the entry
--
-- The last line needs no label. See targets() for what counts as a part, a step, a question or a rule, and find() for
-- the order in which they are searched. Where that finds nothing or the wrong place, write the link by hand:
-- "[rule 3](#lower-tier)", with "[...]{#lower-tier}" around the text it leads to. A number that is no reference is written as "[rule 87]{.plain}".
local str = pandoc.utils.stringify
local M = {}

local REPOSITORY = 'https://github.com/rbe/security-book/blob/main/'

-- Words in front of a label. They become part of the link.
local LABELED = {en = {'chapter', 'chapters', 'section', 'sections', 'figure', 'figures', 'exercise', 'exercises', 'part', 'parts'},
                 de = {'Kapitel', 'Kapiteln', 'Abschnitt', 'Abschnitte', 'Abschnitten', 'Abschnitts', 'Abbildung', 'Abbildungen',
                       'Übung', 'Übungen', 'Teil', 'Teile', 'Teilen'}}
-- Words in front of a number or a letter that stands in the text itself
local COUNTED = {en = {part = 'part', parts = 'part', step = 'step', steps = 'step', question = 'question', questions = 'question',
                       rule = 'rule', rules = 'rule', attempt = 'attempt', attempts = 'attempt', proof = 'proof', proofs = 'proof',
                       row = 'row', rows = 'row', source = 'source', sources = 'source',
                       risk = 'risk', risks = 'risk', principle = 'principle', principles = 'principle', case = 'case', cases = 'case',
                       test = 'test', tests = 'test'},
                 de = {Teil = 'part', Teile = 'part', Teilen = 'part', ['Übungsteil'] = 'part', Schritt = 'step', Schritte = 'step',
                       Schritten = 'step', Frage = 'question', Fragen = 'question', Kontrollfrage = 'review', Kontrollfragen = 'review',
                       Regel = 'rule', Regeln = 'rule', Versuch = 'attempt', Versuche = 'attempt', Versuchen = 'attempt',
                       Nachweis = 'proof', Nachweise = 'proof', Nachweisen = 'proof', Zeile = 'row', Zeilen = 'row', Quelle = 'source', Quellen = 'source',
                       Risiko = 'risk', Risiken = 'risk', Grundsatz = 'principle', ['Grundsätze'] = 'principle', Fall = 'case', ['Fälle'] = 'case',
                       Test = 'test', Tests = 'test'}}
local HEADINGS = {en = {sources = 'Sources', review = 'Review questions', terms = 'New terms', short = 'Short', attempt = 'Attempt', risk = 'Risk'},
                  de = {sources = 'Quellen', review = 'Kontrollfragen', terms = 'Neue Begriffe', short = 'Kurze', attempt = 'Versuch', risk = 'Risiko'}}
local JOINTS = {['and'] = true, ['or'] = true, ['to'] = true, ['und'] = true, ['oder'] = true, ['bis'] = true}
-- These can have a heading of their own: "### Step 3: Access", or "**Part A: Building (20 minutes).**"
local NAMED = {part = true, step = true, question = true, principle = true, case = true}
local IN = {['from'] = true, ['in'] = true, ['of'] = true, ['aus'] = true, ['von'] = true}

local lang, labeled, counted, headings

local function space(el) return el and (el.t == 'Space' or el.t == 'SoftBreak') end

-- "(Chapter" -> "(", "Chapter", and the word as it stands in the lists above
local function split(text)
  local before, word = text:match('^(%p*)(.*)$')
  return before, word, lang == 'en' and word:gsub('^%u', string.lower) or word
end

-- "3," -> "3", ","   "C" -> "C", ""   Not a reference: "40-mal", "3.1"
local function key_of(kind, text)
  local key, rest = text:match(kind == 'part' and '^([A-H])(.*)$' or '^(%d+)(.*)$')
  if key and not rest:match('^[%w\128-\255]') and not rest:match('^[%-%.:]%w') then return key, rest end
end

local function slug(text)
  for from, to in pairs{['ä'] = 'ae', ['ö'] = 'oe', ['ü'] = 'ue', ['Ä'] = 'ae', ['Ö'] = 'oe', ['Ü'] = 'ue', ['ß'] = 'ss'} do
    text = text:gsub(from, to)
  end
  return (text:lower():gsub('[^%w]+', '-'):gsub('^%-', ''):gsub('%-$', ''))
end

-- Mark a place in a line of text. A bold beginning stays the first element.
local function anchor(inlines, id)
  local first = inlines[1]
  if first.t == 'Strong' then first.content = {pandoc.Span(first.content, {id = id})}
  else inlines[1] = pandoc.Span({first}, {id = id}) end
  return inlines
end

local function anchor_blocks(blocks, id)
  if blocks[1] and blocks[1].content then blocks[1].content = anchor(blocks[1].content, id) end
  return blocks
end

-- Everything a counted reference can lead to. Each target has the block it stands in (at), its chapter, the start of
-- its section, and mark(id), which puts the id there once a reference needs it.
--   part, step, ...        a heading or a paragraph that begins in bold: "**Part A: Building (20 minutes).**"
--   item                   an entry of a numbered list, or a table row that begins with "3" or "3."
--   rule                   the number in brackets in a table, "SSH (8)", or in the comments of a code block, "# (8)"
--   source, term           an entry under "Sources", an entry of the glossary
local function targets(doc, chapter_of, chapters)
  local all, section_of, starts = {}, {}, {}
  local section, part, list_heading, seen_list
  local function add(kind, key, at, id, mark, extra)
    local c = chapter_of[at]
    local t = {kind = kind, key = key, at = at, chapter = c, section = section, part = part, mark = mark, id = id and chapters[c].label .. '-' .. id}
    for k, v in pairs(extra or {}) do t[k] = v end
    all[#all + 1] = t
  end
  local function named(text)
    local word, key = text:match('^(%S+) (%w+): *%S')
    local kind = word and select(3, split(word))
    kind = kind and counted[kind]
    if NAMED[kind] and key_of(kind, key) == key then return kind, key end
  end

  for i, b in ipairs(doc.blocks) do
    if b.t == 'Header' then
      if b.level <= 2 then section = i end
      part, seen_list, list_heading = nil, false, str(b)
      starts[b.identifier] = i
      local kind, key = named(str(b))
      if kind then add(kind, key, i, nil, nil, {id = b.identifier}) end
    elseif b.t == 'Para' and b.content[1].t == 'Strong' and named(str(b.content[1])) then
      local kind, key = named(str(b.content[1]))
      if kind == 'part' then part, seen_list = key, false end
      add(kind, key, i, kind .. '-' .. key:lower(), function(id) doc.blocks[i].content = anchor(doc.blocks[i].content, id) end)
    elseif b.t == 'Para' and chapters[chapter_of[i]].label == 'glossary' and b.content[1].t == 'Strong' then
      local name = str(b.content[1])
      add('term', name, i, nil, function(id) doc.blocks[i].content = anchor(doc.blocks[i].content, id) end, {id = 'term-' .. slug(name)})
    elseif b.t == 'OrderedList' then
      local kind = list_heading == headings.sources and 'source' or list_heading == headings.review and 'review' or 'item'
      for k = 1, #b.content do
        local n = tostring(b.start + k - 1)
        add(kind, n, i, kind .. '-' .. (kind == 'item' and i .. '-' or '') .. n, function(id)
          local list = doc.blocks[i]
          local items = list.content
          items[k] = anchor_blocks(items[k], id)
          list.content = items
        end, {part = not seen_list and part or nil})
      end
      seen_list = true
    elseif b.t == 'CodeBlock' then
      for line in b.text:gmatch('[^\n]+') do
        local numbers = line:match('# %(([%d, ]+)%)$')
        for n in (numbers or ''):gmatch('%d+') do
          add('rule', n, i, nil, function(id) doc.blocks[i].identifier = id end, {id = chapters[chapter_of[i]].label .. '-rules-' .. i})
        end
      end
    elseif b.t == 'Table' then
      local columns = {}
      for _, row in ipairs(b.head.rows) do
        for _, cell in ipairs(row.cells) do columns[str(cell.contents):match('^%S*')] = true end
      end
      for s, body in ipairs(b.bodies) do
        for r, row in ipairs(body.body) do
          for c, cell in ipairs(row.cells) do
            local function mark(id)
              local tbl = doc.blocks[i]
              local bodies = tbl.bodies
              bodies[s].body[r].cells[c].contents = anchor_blocks(bodies[s].body[r].cells[c].contents, id)
              tbl.bodies = bodies
            end
            local text = str(cell.contents)
            local n = c == 1 and (text:match('^(%d+)$') or text:match('^(%d+)%. '))
            if n then add('item', n, i, 'item-' .. i .. '-' .. n, mark, {row = true, columns = columns}) end
            for number in text:gmatch(' %(([1-9]%d?)%)') do
              add('rule', number, i, nil, mark, {id = chapters[chapter_of[i]].label .. '-cell-' .. i .. '-' .. r .. '-' .. c, cell = true})
            end
          end
        end
      end
    end
    section_of[i] = section
  end
  return all, section_of, starts
end

-- places: label -> {id = "operation", chapter = 4}
-- numbered(cite): the text of a label with its number, and the id it leads to
function M.add(doc, language, chapter_of, chapters, places, numbered, errors)
  lang, headings = language, HEADINGS[language]
  labeled, counted = {}, COUNTED[language]
  for _, word in ipairs(LABELED[language]) do labeled[word] = true end
  local all, section_of, starts = targets(doc, chapter_of, chapters)
  local index = {}  -- "chapter/kind/key" -> targets in the order of the text. Rules are also searched in the whole book.
  local function file(key, t) index[key] = index[key] or {}; table.insert(index[key], t) end
  for _, t in ipairs(all) do
    file(t.chapter .. '/' .. t.kind .. '/' .. t.key, t)
    if t.kind == 'rule' or t.kind == 'term' then file('book/' .. t.kind .. '/' .. t.key, t) end
    if t.kind == 'source' then index[t.chapter .. '/sources'] = {} end
  end
  local i  -- the block that is being changed
  local risks  -- the chapter with the table of risks
  for n, chapter in ipairs(chapters) do if chapter.label == 'risks' then risks = n end end

  local function fail(text) errors[#errors + 1] = chapters[chapter_of[i]].label .. ': ' .. text end

  local function use(t)
    if t.mark then t.mark_id = true end
    return '#' .. t.id
  end

  -- where: what the text says about the place, "section @setting-up, step 3": {chapter =, section =}. part: "part C, step 1"
  local function find(kind, key, where, part, last_part)
    local c = where and where.chapter or chapter_of[i]
    local section = where and where.section or not where and section_of[i]
    local named = index[c .. '/' .. kind .. '/' .. key] or {}
    if kind == 'rule' then
      if not named[1] and not where then named = index['book/rule/' .. key] or {} end
      -- Better than the matrix or the code is the table that has a row for each rule
      for _, t in ipairs(named[1] and index[named[1].chapter .. '/item/' .. key] or {}) do if t.row then return t end end
      return named[1]
    elseif kind == 'review' or kind == 'source' then
      return named[1]
    end
    if kind == 'risk' then c = risks end
    local items = index[c .. '/item/' .. key] or {}
    if headings[kind] then  -- a table with a column "Attempt" or "Risk"
      for _, t in ipairs(items) do if t.row and t.columns[headings[kind]] then return t end end
      if kind == 'risk' then return nil end
    end
    if kind ~= 'part' and (part or last_part) then
      for _, t in ipairs(items) do if t.part == (part or last_part) then return t end end
      if part then return nil end
    end
    for _, t in ipairs(named) do if t.section == section then return t end end
    if #named == 1 then return named[1] end
    if #named > 1 or kind == 'part' then return nil end
    -- A numbered list in the same section: the last one before the reference, or the first one of a section named in the text
    local found
    for _, t in ipairs(items) do
      if t.section == section and (where or t.at < i) and (t.row or kind ~= 'row' and kind ~= 'test') then
        found = t
        if where then break end
      end
    end
    if not found and kind == 'test' then
      for _, t in ipairs(items) do if t.row and t.at < i then found = t end end
    end
    return found
  end

  local function place(cite)
    local n = places[cite.citations[1].id]
    if n and n.chapter then return {chapter = n.chapter, section = starts[n.id] and n.id ~= chapters[n.chapter].label and starts[n.id] or nil} end
  end

  -- Is the "[" at this position the start of "[1, 2]"?
  local function citation(list, at, position)
    local text = list[at].text:sub(position)
    while not text:find(']', 1, true) do
      at = at + 1
      if not list[at] or list[at].t ~= 'Str' and not space(list[at]) then return false end
      text = text .. str(list[at])
    end
    return text:match('^%[%d[%d, ]*%]') ~= nil
  end

  local function references(list, state)
    local out, k, open = pandoc.Inlines{}, 1, false
    local has_sources = index[chapter_of[i] .. '/sources']
    local function write(text, at, offset)
      local rest = text
      while rest ~= '' do
        if open then
          local comma, n, after = rest:match('^([^%d%]]*)(%d*)(.*)$')
          if comma ~= '' then out:insert(pandoc.Str(comma)) end
          if n ~= '' then
            local t = (index[chapter_of[i] .. '/source/' .. n] or {})[1]
            if t then out:insert(pandoc.Link(n, use(t))) else fail('no source [' .. n .. ']'); out:insert(pandoc.Str(n)) end
          end
          if n == '' and after:sub(1, 1) == ']' then open = false; out:insert(pandoc.Str(']')); after = after:sub(2) end
          rest = after
        else
          local from = rest:find('%[%d')
          while from and not (has_sources and not state.sources and citation(list, at, #list[at].text - #rest + from)) do from = rest:find('%[%d', from + 1) end
          if not from then out:insert(pandoc.Str(rest)); return end
          out:insert(pandoc.Str(rest:sub(1, from)))
          rest, open = rest:sub(from + 1), true
        end
      end
    end

    while k <= #list do
      local el, next_k = list[k], k + 1
      if el.t == 'Str' then
        local before, word, plain = split(el.text)
        local token = space(list[k + 1]) and list[k + 2] and list[k + 2].t == 'Str' and list[k + 2].text
        local kind = token and counted[plain]
        local key, rest
        if kind and (not state.sources or kind == 'source') then key, rest = key_of(kind, token) end
        if kind == 'question' and k > 2 and str(list[k - 2]):lower() == 'review' then kind = 'review' end
        if state.sources then  -- other people's chapters and figures
        elseif token and (plain:match('^part') or plain:match('^Teil')) and token:match('^[IVX]+%f[%W]') then
          fail('write "' .. word .. ' @part-N" instead of "' .. word .. ' ' .. token .. '"')
        elseif token and labeled[plain] and (token:match('^%d+%.%d') or token:match('^%d')
               and (plain:match('^chapter') or plain:match('^figure') or plain:match('^Kapitel') or plain:match('^Abbildung'))) then
          fail('write the label instead of the number: ' .. word .. ' ' .. token)
        end
        if key then
          -- What the text says about the place, before or after the reference
          local where, part
          local comma = k > 3 and space(list[k - 1]) and str(list[k - 2]):match(',$')
          if comma and str(list[k - 2]) == ',' and list[k - 3].t == 'Cite' then where = place(list[k - 3])
          elseif comma and state.part_at == k - 2 then part = state.part end
          if rest == '' and space(list[k + 3]) and list[k + 4] and IN[str(list[k + 4])] and list[k + 6] and list[k + 8]
             and list[k + 8].t == 'Cite' and labeled[select(3, split(str(list[k + 6])))] then where = place(list[k + 8]) end
          local function link(text, n)
            local t = find(kind, n, where, part, state.part)
            if not t and kind == 'row' then  -- mostly a line in a file or in somebody else's table
            elseif not t then
              fail('nothing found for "' .. word .. ' ' .. n .. '". Write the link by hand: [' .. word .. ' ' .. n .. '](#label)')
            elseif t.at == i and t.kind == kind and kind ~= 'item' and not t.cell then t = nil end  -- the heading of the place itself
            if t and os.getenv('LINKS') then
              io.stderr:write(('%s: %s %s -> %s: %s\n'):format(chapters[chapter_of[i]].label, word, n, t.id, str(doc.blocks[t.at]):sub(1, 70)))
            end
            if t then out:insert(pandoc.Link(text, use(t))) else out:extend(text) end
            if kind == 'part' and t and t.chapter == chapter_of[i] then state.part = n end
          end
          if before ~= '' then out:insert(pandoc.Str(before)) end
          link(pandoc.Inlines{pandoc.Str(word), pandoc.Space(), pandoc.Str(key)}, key)
          -- "steps 1 to 3", "parts C, D and E"
          local at = k + 2
          while (rest == '' or rest == ',') and space(list[at + 1]) and list[at + 2] do
            local joint = JOINTS[str(list[at + 2])] and space(list[at + 3]) and list[at + 2]
            local nxt = list[at + (joint and 4 or 2)]
            if not (joint or rest == ',' and word:match('[sn]$')) or not nxt or nxt.t ~= 'Str' then break end
            local key2, rest2 = key_of(kind, nxt.text)
            if not key2 then break end
            if rest ~= '' then out:insert(pandoc.Str(rest)) end
            out:insert(pandoc.Space())
            if joint then out:extend{joint, pandoc.Space()} end
            link(pandoc.Inlines{pandoc.Str(key2)}, key2)
            rest, at = rest2, at + (joint and 4 or 2)
          end
          if kind == 'part' then state.part_at = at end
          if rest ~= '' then write(rest, at) end
          next_k = at + 1
        else
          write(el.text, k)
        end
      elseif el.t == 'Cite' then
        local text, target = numbered(el)
        -- Pandoc reads "@running-pf [3]" as one citation: the source behind the label is a reference of its own
        local behind = pandoc.Inlines{}
        text = pandoc.Inlines(text)
        while #text > 1 do behind:insert(1, text:remove()) end
        -- Take the word in front into the link: "chapter 12"
        local size = #out
        local before, word, plain = nil, nil, nil
        if size > 1 and space(out[size]) and out[size - 1].t == 'Str' then before, word, plain = split(out[size - 1].text) end
        if target and plain and labeled[plain] then
          out:remove(size); out:remove(size - 1)
          if before ~= '' then out:insert(pandoc.Str(before)) end
          text = pandoc.Inlines{pandoc.Str(word), pandoc.Space()} .. text
        end
        if target then out:insert(pandoc.Link(text, '#' .. target)) else out:extend(text) end
        out:extend(references(behind, state))
      elseif el.t == 'Span' and el.classes:includes('plain') then
        out:extend(el.content)
      elseif el.t ~= 'Link' and el.t ~= 'Image' and el.t ~= 'Note' and el.content then
        el.content = references(el.content, state)
        out:insert(el)
      else
        out:insert(el)
      end
      k = next_k
    end
    return out
  end

  -- "VPN, tunnel, WireGuard. Short explanations are in the glossary ..."
  local function terms(b)
    local names = str(b):match('^(.-)%. ' .. headings.short)
    if not names then fail('the list of new terms does not end with ". ' .. headings.short .. ' ..."'); return b end
    local out = pandoc.Inlines{}
    for name in names:gmatch('[^,]+') do
      name = name:match('^%s*(.-)%s*$')
      local t = (index['book/term/' .. name] or {})[1]
      if #out > 0 then out:insert(pandoc.Str(',')); out:insert(pandoc.Space()) end
      if t then out:insert(pandoc.Link(pandoc.Inlines(name), use(t))) else fail('not in the glossary: ' .. name); out:extend(pandoc.Inlines(name)) end
    end
    out:insert(pandoc.Str('.'))
    out:insert(pandoc.Space())
    local from
    for k, el in ipairs(b.content) do if el.t == 'Str' and el.text == headings.short then from = k; break end end
    local rest = pandoc.Inlines{}
    for k = from, #b.content do rest:insert(b.content[k]) end
    out:extend(references(rest, {}))
    return pandoc.Para(out)
  end

  local heading
  for at, b in ipairs(doc.blocks) do
    i = at
    if b.t == 'Header' then heading = str(b)
    elseif heading == headings.terms and b.t == 'Para' then doc.blocks[i] = terms(b)
    else
      local function line(p) p.content = references(p.content, {sources = heading == headings.sources}); return p end
      doc.blocks[i] = pandoc.Blocks{b}:walk{Para = line, Plain = line}[1]
    end
  end
  local marked = {}
  for _, t in ipairs(all) do
    if t.mark_id and not marked[t.id] then t.mark(t.id); marked[t.id] = true end
  end
end

local function each_id(blocks, act)
  local function see(el) if el.identifier and el.identifier ~= '' then act(el.identifier, el) end end
  pandoc.Blocks(blocks):walk{Header = see, Span = see, CodeBlock = see, Figure = see, Div = see, Table = see}
end

-- The place of every id in the whole book: a page of the repository, for the PDFs of single parts
function M.addresses(blocks, chapter_of, chapters, files, english, errors)
  local where = {}
  for i, b in ipairs(blocks) do
    each_id({b}, function(id, el)
      if where[id] then errors[#errors + 1] = 'two places have the label #' .. id end
      where[id] = REPOSITORY .. files[chapter_of[i]] .. (english and el.t == 'Header' and el.level > 1 and '#' .. id or '')
    end)
  end
  for n, title in ipairs(chapters.parts) do
    where['part-' .. n] = REPOSITORY .. 'CONTENTS.md#' .. title:lower():gsub('[^%w ]', ''):gsub(' ', '-')
  end
  return where
end

-- Links inside the file stay. A link to a chapter that is not in this file leads to its page in the repository.
function M.finish(blocks, where, errors)
  local here = {}
  each_id(blocks, function(id) here[id] = true end)
  for _, b in ipairs(blocks) do  -- the headings of the parts in LaTeX
    local id = b.t == 'RawBlock' and b.text:match('\\label{(part%-%d+)}$')
    if id then here[id] = true end
  end
  return blocks:walk{Link = function(link)
    local id = link.target:match('^#(.+)$')
    if not id or here[id] then return nil end
    if where[id] then link.target = where[id]; return link end
    errors[#errors + 1] = 'a link leads nowhere: #' .. id
  end}
end

return M
