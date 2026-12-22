-- Passt das Markdown des Buchs an die vier Ausgabeformate an.
local html  = FORMAT:match('html')
local latex = FORMAT:match('latex')
local str   = pandoc.utils.stringify

-- 1. Aufklappbare Antworten: nur HTML kann das, sonst wird <summary> eine fette Zeile.
-- 2. Die kursive Zeile "Abbildung N.M: ..." wird zur Bildunterschrift.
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

-- Bilder füllen höchstens die Textbreite.
local function image(i)
  if not html and not i.attributes.width then i.attributes.width = '100%' end
  return i
end

-- Spaltenbreiten nach Inhalt: das längste Wort passt immer, der Rest wird verteilt.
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
  local rest, extra = math.max(0, LINE - base), 0
  for c = 1, n do extra = extra + math.min(len[c], 90) - math.min(word[c], 90) end
  local w, sum = {}, 0
  for c = 1, n do
    w[c] = need <= LINE and len[c] + 2
           or word[c] + 2 + (extra > 0 and rest * (math.min(len[c], 90) - word[c]) / extra or 0)
    sum = sum + w[c]
  end
  for c = 1, n do t.colspecs[c] = {t.colspecs[c][1], w[c] / math.max(sum, need <= LINE and LINE or 0)} end
  if latex then
    local size = n >= 6 and '\\scriptsize' or '\\small'
    return {pandoc.RawBlock('latex', '{' .. size), t, pandoc.RawBlock('latex', '}')}
  end
  return t
end

-- LaTeX nummeriert selbst: "Kapitel N:" und "N.M" aus den Überschriften nehmen.
local function header(h)
  if not latex then return nil end
  local first = h.content[1] and str(h.content[1]) or ''
  if h.level == 1 and first == 'Kapitel' then
    for _ = 1, 4 do h.content:remove(1) end
  elseif h.level == 2 and first:match('^%d+%.%d+$') then
    h.content:remove(1); h.content:remove(1)
  elseif h.level == 2 then
    h.classes:insert('unnumbered')
  end
  return h
end

return {{Blocks = blocks}, {Image = image, Table = tab, Header = header}}
