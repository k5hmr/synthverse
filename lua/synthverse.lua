-- stylua: ignore

--stylua: ignore start

-- g:synthverse_bold / _italic / _transparent / _darker: on when set to 1 (or true from Lua)
local function on(name)
  local v = vim.g['synthverse_' .. name]
  return v == 1 or v == true
end
local bold, italic

-- nearest xterm-256 index, so terminals without truecolor get the same palette
local function cterm(hex)
  local n = tonumber(hex:sub(2), 16)
  local r, g, b = math.floor(n / 65536), math.floor(n / 256) % 256, n % 256
  local function idx(v) return v < 48 and 0 or v < 115 and 1 or math.floor((v - 35) / 40) end
  local function lvl(i) return i == 0 and 0 or 55 + 40 * i end
  local ir, ig, ib = idx(r), idx(g), idx(b)
  local gi = math.max(0, math.min(23, math.floor(((r + g + b) / 3 - 3) / 10)))
  local gray = 8 + 10 * gi
  local dcube = (lvl(ir) - r) ^ 2 + (lvl(ig) - g) ^ 2 + (lvl(ib) - b) ^ 2
  local dgray = (gray - r) ^ 2 + (gray - g) ^ 2 + (gray - b) ^ 2
  return dgray < dcube and 232 + gi or 16 + 36 * ir + 6 * ig + ib
end

local hl = function(group, opts)
  if opts.fg and opts.fg ~= 'NONE' then opts.ctermfg = cterm(opts.fg) end
  if opts.bg and opts.bg ~= 'NONE' then opts.ctermbg = cterm(opts.bg) end
  vim.api.nvim_set_hl(0, group, opts)
end

-- The ramp, light to deep:
--   #d3b9f2 lavender      text, variables
--   #d8a9ff bright violet  types, parameters, emphasis
--   #c394f5 light violet   strings, numbers, constants
--   #d17ae1 orchid         functions, warnings
--   #a57bf0 violet         keywords
--   #b3a0d5 dusty lavender punctuation, hints
--   #9a9ab5 gray           comments
-- Two edge tones are kept for states that have to be told apart:
--   #a0a4f8 periwinkle (added, ok)   #ff75b5 hot pink (removed, error)
local ct = {
  white = '#d3b9f2',
  text = '#d3b9f2',
  textdark = '#d8a9ff',
  bright = '#d3b9f2',
  fg = '#d8a9ff',
  fg1 = '#d8a9ff',
  fg2 = '#d8a9ff',
  fg3 = '#d8a9ff',
  fg4 = '#d8a9ff',

  black = '#11111b',
  dark = '#1e1e2e',
  neardark = '#4e2d4d',
  neardarkb = '#5e3c5d',
  neardark2 = '#6e4c6d',
  neardark3 = '#6e4c6d',
  neardark4 = '#5e3c5d',
  neardark5 = '#4e2d4d',
  neardark6 = '#5e3c5d',
  neardark7 = '#6e4c6d',

  gray = '#9a9ab5',

  magenta1 = '#d3b9f2',
  magenta2 = '#d8a9ff',
  magenta3 = '#d8a9ff',
  magenta4 = '#c394f5',
  magenta5 = '#a57bf0',
  magenta6 = '#a57bf0',
  magenta7 = '#a57bf0',
  magenta8 = '#a57bf0',

  red = '#d17ae1',
  red1 = '#c394f5',
  red2 = '#d8a9ff',
  red3 = '#c394f5',
  red4 = '#a57bf0',
  red5 = '#a57bf0',
  red6 = '#d17ae1',
  red7 = '#c394f5',
  red8 = '#a57bf0',
  red9 = '#d8a9ff',
  reda = '#c394f5',
  redb = '#d8a9ff',
  redc = '#c394f5',
  redd = '#d17ae1',
  rede = '#c394f5',
  redf = '#a57bf0',
  redg = '#9a62d6',

  gray1 = '#6f5f7f',
  gray2 = '#5e3c5d',
  gray3 = '#6e4c6d',
  gray4 = '#7f4d90',
  gray5 = '#a57bf0',
  gray6 = '#a57bf0',
  gray7 = '#9a9ab5',
  graya = '#d17ae1',
  grayb = '#d8a9ff',
  graye = '#d3b9f2',
  warmgray = '#c394f5',
  darkgray = '#3e1d3d',
  grayaf = '#d17ae1',

  purple = '#c394f5',
  purple0 = '#d8a9ff',
  purple1 = '#d3b9f2',
  purple2 = '#c394f5',
  purple3 = '#a57bf0',
  purple4 = '#a57bf0',
  purple5 = '#c394f5',
  purple6 = '#b3a0d5',
  darkpurple = '#7f4d90',
  darkpurple2 = '#6f5f7f',

  pink = '#a57bf0',
  pinkpop = '#c394f5',
  cyan = '#d3b9f2',
  br_cyan = '#d8a9ff',
  br_white = '#d3b9f2',
  background = '#1e1e2e',

  diffadd = '#23305a',
  diffchange = '#35285c',
  diffdelete = '#4f1f3e',
  difftext = '#5a3f99',

  crimson = '#ff75b5',
  violet = '#d8a9ff',
  emerald = '#a0a4f8',

  pink0 = '#d3b9f2',
  pink1 = '#d8a9ff',
  pink2 = '#d3b9f2',
  pink3 = '#c394f5',
  pink4 = '#6f5f7f',
  pink5 = '#c394f5',
  pink6 = '#a57bf0',
  pink7 = '#a57bf0',
  pink8 = '#d17ae1',
  pink9 = '#c394f5',
}

local link_ts = function()
  hl('TSParameterReference', { fg = ct.cyan, bold = true })
  hl('TSDefinitionUsage', { fg = ct.red6 })
  hl('TSDefinition', { link = 'Define' })
  hl('TSCurrentScope', { bold = bold })

  hl('@variable', { link = 'Identifier' })
  hl('@variable.builtin', { fg = ct.magenta8, italic = italic })
  hl('@variable.parameter', { fg = ct.red2 })
  hl('@variable.member', { fg = ct.purple0 })
  hl('@property', { link = '@variable.member' })
  hl('@constant', { link = 'Constant' })
  hl('@constant.builtin', { fg = ct.red4, italic = italic })
  hl('@constant.macro', { fg = ct.red3 })
  hl('@module', { fg = ct.fg })
  hl('@label', { link = 'Label' })
  hl('@annotation', { fg = ct.pink })
  hl('@attribute', { fg = ct.purple2 })

  hl('@string', { link = 'String' })
  hl('@string.regexp', { fg = ct.red })
  hl('@string.escape', { fg = ct.red })
  hl('@string.special', { fg = ct.pink2 })
  hl('@character', { link = 'Character' })
  hl('@character.special', { link = 'SpecialChar' })
  hl('@number', { link = 'Number' })
  hl('@number.float', { link = 'Float' })
  hl('@boolean', { link = 'Boolean' })

  hl('@type', { link = 'Type' })
  hl('@type.builtin', { fg = ct.magenta2, bold = bold })
  hl('@type.definition', { link = 'Typedef' })
  hl('@constructor', { link = 'Type' })
  hl('@constructor.lua', { link = '@punctuation.bracket' })

  hl('@function', { fg = ct.pink8, bold = bold })
  hl('@function.builtin', { fg = ct.pink8, bold = bold, italic = italic })
  hl('@function.macro', { fg = ct.purple, bold = bold })
  hl('@function.method', { link = '@function' })
  hl('@function.method.call', { fg = ct.pink8 })

  hl('@keyword', { link = 'Keyword' })
  hl('@keyword.conditional', { link = 'Conditional' })
  hl('@keyword.repeat', { link = 'Repeat' })
  hl('@keyword.import', { link = 'Include' })
  hl('@keyword.modifier', { link = 'StorageClass' })
  hl('@keyword.exception', { fg = ct.red, italic = italic })
  hl('@operator', { link = 'Operator' })
  hl('@structure', { link = 'Structure' })

  hl('@punctuation.delimiter', { fg = ct.purple6 })
  hl('@punctuation.bracket', { fg = ct.purple6 })
  hl('@punctuation.special', { fg = ct.red6 })

  hl('@comment', { link = 'Comment' })
  hl('@tag', { link = 'Tag' })
  hl('@tag.delimiter', { link = 'Delimiter' })
  hl('@tag.attribute', { fg = ct.purple0 })

  hl('@markup', { link = '@none' })
  hl('@markup.strong', { bold = true })
  hl('@markup.italic', { italic = true })
  hl('@markup.strikethrough', { strikethrough = true })
  hl('@markup.underline', { underline = true })
  hl('@markup.heading', { link = 'Title' })
  hl('@markup.quote', { fg = ct.purple6, italic = italic })
  hl('@markup.math', { link = 'Special' })
  hl('@markup.environment', { link = 'Macro' })
  hl('@markup.environment.name', { link = 'Type' })
  hl('@markup.link', { link = 'Constant' })
  hl('@markup.link.url', { link = 'Underlined' })
  hl('@markup.link.label', { link = 'SpecialChar' })
  hl('@markup.link.label.symbol', { link = 'Identifier' })
  hl('@markup.raw', { link = 'String' })
  hl('@markup.list', { fg = ct.pink })

  -- capture names from before nvim 0.10, still used by older parsers and plugins
  for old, new in pairs({
    ['@parameter'] = '@variable.parameter', ['@field'] = '@variable.member', ['@namespace'] = '@module',
    ['@method'] = '@function.method', ['@method.call'] = '@function.method.call',
    ['@conditional'] = 'Conditional', ['@repeat'] = 'Repeat', ['@include'] = 'Include',
    ['@exception'] = '@keyword.exception', ['@storageclass'] = 'StorageClass', ['@type.qualifier'] = 'StorageClass',
    ['@float'] = 'Float', ['@string.regex'] = '@string.regexp', ['@definition'] = 'Define',
    ['@text'] = '@none', ['@text.strong'] = '@markup.strong', ['@text.emphasis'] = '@markup.italic',
    ['@text.underline'] = '@markup.underline', ['@text.strike'] = '@markup.strikethrough',
    ['@text.title'] = 'Title', ['@text.literal'] = 'String', ['@text.uri'] = 'Underlined',
    ['@text.math'] = 'Special', ['@text.environment'] = 'Macro', ['@text.environment.name'] = 'Type',
    ['@text.reference'] = 'Constant', ['@text.todo'] = 'Todo', ['@text.note'] = 'DiagnosticInfo',
    ['@text.warning'] = 'DiagnosticWarn', ['@text.danger'] = 'DiagnosticError',
  }) do
    hl(old, { link = new })
  end
end

local link_lsp = function()
  hl('@lsp.type.boolean', { link = '@boolean' })
  hl('@lsp.type.builtinType', { link = '@type.builtin' })
  hl('@lsp.type.comment', { link = '@comment' })
  hl('@lsp.type.decorator', { link = '@attribute' })
  hl('@lsp.type.deriveHelper', { link = '@attribute' })
  hl('@lsp.type.enum', { link = '@type' })
  hl('@lsp.type.enumMember', { link = '@constant' })
  hl('@lsp.type.escapeSequence', { link = '@string.escape' })
  hl('@lsp.type.formatSpecifier', { link = '@punctuation.special' })
  hl('@lsp.type.generic', { link = '@variable' })
  hl('@lsp.type.interface', { link = '@type' })
  hl('@lsp.type.keyword', { link = '@keyword' })
  hl('@lsp.type.lifetime', { link = 'StorageClass' })
  hl('@lsp.type.modifier', { link = 'StorageClass' })
  hl('@lsp.type.namespace', { link = '@module' })
  hl('@lsp.type.number', { link = '@number' })
  hl('@lsp.type.operator', { link = '@operator' })
  hl('@lsp.type.parameter', { link = '@variable.parameter' })
  hl('@lsp.type.property', { link = '@property' })
  hl('@lsp.type.selfKeyword', { link = '@variable.builtin' })
  hl('@lsp.type.selfTypeKeyword', { link = '@variable.builtin' })
  hl('@lsp.type.string', { link = '@string' })
  hl('@lsp.type.typeAlias', { link = '@type.definition' })
  hl('@lsp.type.unresolvedReference', { undercurl = true, sp = ct.crimson })
  hl('@lsp.type.variable', {}) -- let treesitter decide: builtins, constants and parameters keep their colour
  hl('@lsp.typemod.class.defaultLibrary', { link = '@type.builtin' })
  hl('@lsp.typemod.enum.defaultLibrary', { link = '@type.builtin' })
  hl('@lsp.typemod.enumMember.defaultLibrary', { link = '@constant.builtin' })
  hl('@lsp.typemod.function.defaultLibrary', { link = '@function.builtin' })
  hl('@lsp.typemod.keyword.async', { link = '@keyword' })
  hl('@lsp.typemod.keyword.injected', { link = '@keyword' })
  hl('@lsp.typemod.macro.defaultLibrary', { link = '@function.builtin' })
  hl('@lsp.typemod.method.defaultLibrary', { link = '@function.builtin' })
  hl('@lsp.typemod.operator.injected', { link = '@operator' })
  hl('@lsp.typemod.string.injected', { link = '@string' })
  hl('@lsp.typemod.struct.defaultLibrary', { link = '@type.builtin' })
  hl('@lsp.typemod.type.defaultLibrary', { link = '@type.builtin' })
  hl('@lsp.typemod.variable.callable', { link = '@function' })
  hl('@lsp.typemod.variable.defaultLibrary', { link = '@variable.builtin' })
  hl('@lsp.typemod.variable.injected', { link = '@variable' })
  hl('@lsp.typemod.variable.readonly', { link = '@constant' })
  hl('@lsp.typemod.variable.static', { link = '@constant' })
end

return {
  colorscheme = function()
    bold, italic = on('bold'), on('italic')

    local bg = on('darker') and ct.black or ct.background
    local bg2 = bg           -- inactive windows and side panels
    local bgfl = ct.neardark -- cursor line
    local bg3 = ct.darkgray  -- popup menu
    local bg4 = ct.darkgray  -- folds
    if on('transparent') then
      bg, bg2, bg3, bg4 = 'NONE', 'NONE', 'NONE', 'NONE'
    end

    local function load_basic()
      hl('Normal', { fg = ct.bright, bg = bg })
      hl('NormalFloat', { fg = ct.text, bg = ct.darkgray, blend = 20 })
      hl('NormalNC', { fg = ct.bright, bg = bg2 })
      hl('FloatBorder', { fg = ct.pink7, bg = ct.darkgray })
      hl('LineNr', { fg = ct.redg })
      hl('LineNrAbove', { link = 'LineNr' })
      hl('LineNrBelow', { link = 'LineNr' })
      hl('CursorLine', { bg = bgfl, bold = bold })
      hl('CursorLineSign', { bg = bgfl, bold = bold })
      hl('CursorLineNr', { fg = ct.purple0, bg = bgfl, bold = bold })
      hl('CursorColumn', { bg = bgfl })
      hl('ColorColumn', { bg = ct.darkgray })
      hl('ScrollView', { fg = ct.pink4, bg = ct.pink4 })
      hl('Cursor', { fg = ct.background, bg = ct.bright })
      hl('CursorIM', { fg = ct.background, bg = ct.pink })
      hl('Directory', { fg = ct.pink })
      hl('DiffAdd', { bg = ct.diffadd })
      hl('DiffChange', { bg = ct.diffchange })
      hl('DiffDelete', { fg = ct.crimson, bg = ct.diffdelete })
      hl('DiffText', { bg = ct.difftext, bold = bold })
      hl('Added', { fg = ct.emerald })
      hl('Changed', { fg = ct.purple0 })
      hl('Removed', { fg = ct.crimson })
      hl('Error', { fg = ct.crimson, sp = ct.crimson, undercurl = true, bold = bold })
      hl('ErrorMsg', { fg = ct.crimson, bold = bold })
      hl('WarningMsg', { fg = ct.red })
      hl('OkMsg', { fg = ct.emerald })
      hl('VertSplit', { fg = ct.gray4 })
      hl('WinSeparator', { link = 'VertSplit' })
      hl('WinBar', { fg = ct.bright, bold = bold })
      hl('WinBarNC', { fg = ct.gray })
      hl('Folded', { fg = ct.gray7, bg = bg4 })
      hl('FoldColumn', { fg = ct.gray4 })
      hl('SignColumn', {})
      hl('Search', { fg = ct.background, bg = ct.purple6 })
      hl('IncSearch', { fg = ct.background, bg = ct.red, bold = bold })
      hl('CurSearch', { link = 'IncSearch' })
      hl('Substitute', { link = 'Search' })
      hl('QuickFixLine', { bg = ct.neardark4, bold = bold })
      hl('MatchParen', { fg = ct.crimson, sp = ct.crimson, bold = bold, underdouble = true })
      hl('ModeMsg', { fg = ct.purple4 })
      hl('MoreMsg', { fg = ct.graya })
      hl('NonText', { fg = ct.gray4 })
      hl('PMenu', { fg = ct.fg2, bg = bg3 })
      hl('PMenuKind', { fg = ct.purple6, bg = bg3 })
      hl('PMenuExtra', { fg = ct.purple6, bg = bg3 })
      hl('PMenuSel', { fg = ct.white, bg = ct.neardark4, bold = bold, italic = italic })
      hl('PmenuMatch', { fg = ct.red, bold = bold })
      hl('PmenuSbar', { bg = ct.neardark })
      hl('PmenuThumb', { bg = ct.gray4 })
      hl('PreInsert', { fg = ct.purple6 })
      hl('MsgArea', { fg = ct.pink0 })
      hl('Question', { fg = ct.pink3 })
      hl('SpecialKey', { fg = ct.red })
      hl('SpellBad', { sp = ct.crimson, undercurl = true })
      hl('SpellCap', { fg = ct.pink2 })
      hl('SpellRare', { fg = ct.purple4, sp = ct.purple, undercurl = true })
      hl('Rare', { link = 'SpellRare' })
      hl('StatusLine', { fg = ct.bright, bg = ct.neardark5 })
      hl('StatusLineNC', { fg = ct.gray7, bg = ct.darkgray })
      hl('TabLine', { fg = ct.gray })
      hl('TabLineFill', { fg = ct.gray3 })
      hl('TabLineSel', { fg = ct.purple0, underline = true })
      hl('Title', { fg = ct.pink8, bold = bold })
      hl('Visual', { bg = ct.neardark6 })
      hl('VisualNOS', { fg = ct.gray })
      hl('WildMenu', { link = 'PMenuSel' })
      hl('EndOfBuffer', { fg = ct.gray4 })
      hl('Comment', { fg = ct.gray, italic = italic })
      hl('Constant', { fg = ct.red1 })
      hl('String', { fg = ct.purple5 })
      hl('Character', { fg = ct.purple })
      hl('Boolean', { fg = ct.red8, italic = italic })
      hl('Number', { fg = ct.red3 })
      hl('Float', { fg = ct.red3 })
      hl('Identifier', { fg = ct.white })
      hl('Function', { fg = ct.pink8, bold = bold })
      hl('Statement', { fg = ct.pink6, bold = bold })
      hl('Conditional', { fg = ct.purple4 })
      hl('Repeat', { fg = ct.pink6, italic = italic })
      hl('Label', { fg = ct.purple0, italic = italic })
      hl('Operator', { fg = ct.cyan, bold = bold })
      hl('Keyword', { fg = ct.pink6, bold = bold, italic = italic })
      hl('Exception', { fg = ct.red })
      hl('PreProc', { fg = ct.pink7 })
      hl('Include', { fg = ct.pink7 })
      hl('Define', { fg = ct.red, italic = italic })
      hl('Macro', { fg = ct.red7 })
      hl('PreCondit', { fg = ct.redc })
      hl('Type', { fg = ct.magenta2, bold = bold })
      hl('StorageClass', { fg = ct.magenta7 })
      hl('Structure', { fg = ct.cyan, bold = bold })
      hl('Typedef', { fg = ct.magenta2 })
      hl('Special', { fg = ct.pink5 })
      hl('SpecialChar', { fg = ct.red })
      hl('Tag', { fg = ct.pink6 })
      link_ts()
      link_lsp()
    end
    local function load_plugins()
      hl('SignifySignAdd', { link = 'GitGutterAdd' })
      hl('SignifySignDelete', { link = 'GitGutterDelete' })
      hl('SignifySignDeleteFirstLine', { link = 'SignifySignDelete' })
      hl('SignifySignChange', { link = 'GitGutterChange' })
      hl('SignifySignChangeDelete', { link = 'GitGutterChangeDelete' })
      hl('gitcommitBranch', { link = 'SpellCap' })
      hl('gitcommitDiscardedType', { link = 'Removed' })
      hl('gitcommitSelectedType', { link = 'cssTagName' })
      hl('gitcommitHeader', { link = 'cssProp' })
      hl('gitcommitUntrackedFile', { link = 'jsonNumber' })
      hl('gitcommitDiscardedFile', { link = 'Removed' })
      hl('gitcommitSelectedFile', { link = 'Added' })
      hl('GitSignsAdd', { link = 'GitGutterAdd' })
      hl('GitSignsDelete', { link = 'GitGutterDelete' })
      hl('GitSignsChange', { link = 'GitGutterChange' })
      hl('GitSignsStagedAdd', { fg = ct.purple6 })
      hl('GitSignsStagedDelete', { fg = ct.pink4 })
      hl('GitSignsStagedChange', { fg = ct.pink4 })
      hl('GitSignsAddInline', { sp = ct.emerald, bold = bold, underdotted = true })
      hl('GitSignsDeleteInline', { sp = ct.crimson, bold = bold, strikethrough = true })
      hl('GitSignsChangeInline', { sp = ct.purple5, bold = bold, underdotted = true })
      hl('GitGutterAdd', { fg = ct.emerald })
      hl('GitGutterChange', { fg = ct.purple0 })
      hl('GitGutterDelete', { fg = ct.crimson })
      hl('GitGutterChangeDelete', { fg = ct.red })
      hl('jsGlobalNodeObjects', { fg = ct.purple6, bold = bold })
      hl('ALEErrorSign', { fg = ct.crimson })
      hl('ALEWarningSign', { fg = ct.red })
      hl('ALEInfoSign', { fg = ct.pink7 })
      hl('plug2', { link = 'cssClassName' })
      hl('plugH2', { fg = ct.pink2, bold = bold })
      hl('plugNotLoaded', { fg = ct.red3 })
      hl('TelescopeNormal', { fg = ct.fg1, bg = bg })
      hl('TelescopePromptBorder', { fg = ct.pink1, bg = bg })
      hl('TelescopeResultsBorder', { fg = ct.purple6, bg = bg })
      hl('TelescopePreviewBorder', { fg = ct.purple2, bg = bg })
      hl('TelescopeSelectionCaret', { fg = ct.pink8 })
      hl('TelescopeSelection', { fg = ct.cyan, bg = ct.neardark4 })
      hl('TelescopeMatching', { fg = ct.red, bold = bold })
      hl('sqlStatement', { fg = ct.br_cyan })
      hl('sqlKeyword', { fg = ct.magenta1, bold = bold })
      hl('sqlSpecial', { fg = ct.crimson })
      hl('sqlType', { link = 'Question' })
      hl('sqlFunction', { fg = ct.red2 })
      hl('mysqlKeyword', { fg = ct.red7 })
      hl('mysqlOperator', { link = 'DiagnosticHint' })
      hl('mysqlFunction', { fg = ct.emerald })
      hl('mysqlStatement', { fg = ct.cyan })
      hl('mysqlType', { fg = ct.pinkpop })
      hl('Quote', { link = 'Label' })
      hl('yamlFlowString', { fg = ct.red1 })
      hl('yamlFlowStringDelimiter', { link = 'cssAttr' })
      hl('yamlKeyValueDelimiter', { fg = ct.red1 })
      hl('markdownH1', { link = 'Title' })
      hl('markdownHeadingRule', { fg = ct.red1, bold = bold })
      hl('markdownHeadingDelimiter', { fg = ct.red1, bold = bold })
      hl('markdownListMarker', { link = 'jsonNumber' })
      hl('markdownBlockquote', { link = 'jsonNumber' })
      hl('markdownRule', { link = 'cssClassName' })
      hl('markdownLinkText', { link = 'cssClassName' })
      hl('markdownLinkTextDelimiter', { link = 'cssProp' })
      hl('markdownLinkDelimiter', { link = 'cssProp' })
      hl('markdownIdDeclaration', { link = 'cssTagName' })
      hl('markdownAutomaticLink', { link = 'SpellCap' })
      hl('markdownUrl', { link = 'SpellCap' })
      hl('markdownUrlTitle', { fg = ct.red1 })
      hl('markdownUrlDelimiter', { link = 'jsonNumber' })
      hl('markdownUrlTitleDelimiter', { fg = ct.red3 })
      hl('markdownCodeDelimiter', { link = 'SpellCap' })
      hl('markdownCode', { fg = ct.red1 })
      hl('markdownEscape', { link = 'SpellCap' })
      hl('markdownError', { link = 'cssImportant' })
      hl('ClapPreview', { bg = bg2 })
      hl('ClapMatches', { fg = ct.red7, bg = ct.neardark5, sp = ct.red1, bold = bold, undercurl = true, reverse = true })
      hl('ClapDisplay', { fg = ct.graya, sp = ct.red1, bold = bold, undercurl = true })

      hl('Hlargs', { link = '@variable.parameter' })
      hl('HopNextKey', { fg = ct.crimson, bold = true })
      hl('HopNextKey1', { fg = ct.red, bold = true, underline = true })
      hl('HopNextKey2', { fg = ct.pink, bold = true, underline = true })
      hl('HopUnmatched', { fg = ct.gray1 })

      hl('LeapMatch', { link = 'HopNextKey' })
      hl('LeapLabelPrimary', { link = 'HopNextKey1' })
      hl('LeapLabelSecondary', { link = 'HopNextKey2' })
      hl('LeapBackDrop', { link = 'HopUnmatched' })

      hl('FlashBackdrop', { link = 'HopUnmatched' })
      hl('FlashMatch', { fg = ct.white, bg = ct.neardark6, bold = bold })
      hl('FlashCurrent', { link = 'IncSearch' })
      hl('FlashLabel', { fg = ct.background, bg = ct.crimson, bold = true })

      hl('IblIndent', { fg = ct.neardark4 })
      hl('IblScope', { fg = ct.gray4 })
      hl('IndentBlanklineIndent1', { fg = ct.purple })
      hl('IndentBlanklineIndent2', { fg = ct.pink })
      hl('IndentBlanklineIndent3', { fg = ct.purple })
      hl('IndentBlanklineIndent4', { fg = ct.red })
      hl('IndentBlanklineIndent5', { fg = ct.magenta8 })
      hl('IndentBlanklineIndent6', { fg = ct.red })
      hl('jsonEscape', { fg = ct.pink2 })
      hl('jsonNumber', { fg = ct.red2 })
      hl('jsonBraces', { link = 'cssAttr' })
      hl('jsonNull', { link = 'jsonNumber' })
      hl('jsonBoolean', { link = 'jsonNumber' })
      hl('jsonKeywordMatch', { link = 'cssImportant' })
      hl('jsonQuote', { link = 'cssAttr' })
      hl('jsonNoise', { link = 'cssImportant' })
      hl('DiagnosticError', { fg = ct.crimson })
      hl('DiagnosticWarn', { fg = ct.red })
      hl('DiagnosticInfo', { fg = ct.pink7 })
      hl('DiagnosticHint', { fg = ct.purple6 })
      hl('DiagnosticOk', { fg = ct.emerald })
      hl('DiagnosticUnderlineError', { undercurl = true, sp = ct.crimson })
      hl('DiagnosticUnderlineWarn', { undercurl = true, sp = ct.red })
      hl('DiagnosticUnderlineInfo', { underdashed = true, sp = ct.pink7 })
      hl('DiagnosticUnderlineHint', { underdotted = true, sp = ct.purple6 })
      hl('LspInlayHint', { fg = ct.gray7, italic = italic })
      hl('LspReferenceText', { bg = ct.neardark, sp = ct.magenta8, bold = bold, underline = true })
      hl('LspReferenceRead', { fg = ct.purple0, sp = ct.magenta8, bold = bold, underline = true })
      hl('LspReferenceWrite', { fg = ct.purple0, sp = ct.magenta8, bold = bold, underline = true })
      hl('LspFloatWinNormal', { link = 'NormalFloat' })
      hl('LspSignatureActiveParameter', { bg = ct.neardark4, sp = ct.red2, bold = bold, underline = true, italic = italic })
      hl('cssVendor', { link = 'cssTagName' })
      hl('cssTagName', { fg = ct.purple2 })
      hl('cssAttrComma', { link = 'cssAttr' })
      hl('cssBackgroundProp', { link = 'cssProp' })
      hl('cssBorderProp', { link = 'cssProp' })
      hl('cssBoxProp', { link = 'SpellCap' })
      hl('cssDimensionProp', { link = 'SpellCap' })
      hl('cssFontProp', { link = 'cssProp' })
      hl('cssPositioningProp', { link = 'SpellCap' })
      hl('cssTextProp', { link = 'cssProp' })
      hl('cssValueLength', { link = 'cssAttr' })
      hl('cssValueInteger', { link = 'cssAttr' })
      hl('cssValueNumber', { link = 'cssAttr' })
      hl('cssIdentifier', { link = 'cssTagName' })
      hl('cssIncludeKeyword', { link = 'Keyword' })
      hl('cssImportant', { fg = ct.red1 })
      hl('cssClassName', { fg = ct.purple1 })
      hl('cssClassNameDot', { link = 'cssAttr' })
      hl('cssProp', { fg = ct.pink1 })
      hl('cssAttr', { fg = ct.text })
      hl('cssUnitDecorators', { link = 'cssAttr' })
      hl('cssNoise', { link = 'cssImportant' })
      hl('goBuiltins', { fg = ct.magenta7, bold = bold, italic = italic })
      hl('stylusImport', { link = 'jsonNumber' })
      hl('CocErrorSign', { fg = ct.crimson })
      hl('CocWarningSign', { fg = ct.red })
      hl('CocHintSign', { fg = ct.pink2 })
      hl('CocInfoSign', { fg = ct.pink7 })
      hl('CocLine', { sp = ct.magenta8, undercurl = true })
      hl('CocUnderline', { sp = ct.magenta8, undercurl = true })
      hl('CocErrorline', { sp = ct.crimson, undercurl = true })
      hl('FugitiveblameHash', { link = 'cssProp' })
      hl('FugitiveblameUncommitted', { link = 'cssImportant' })
      hl('FugitiveblameTime', { link = 'cssClassName' })
      hl('FugitiveblameNotCommittedYet', { link = 'jsonNumber' })
      hl('htmlTag', { link = 'Tag' })
      hl('htmlEndTag', { link = 'htmlTag' })
      hl('Delimiter', { fg = ct.purple6 })
      hl('SpecialComment', { fg = ct.purple6 })
      hl('Debug', { fg = ct.pink7 })
      hl('debugPC', { link = 'Debug' })
      hl('Underlined', { fg = ct.magenta4, underline = true })
      hl('Ignore', { fg = ct.gray4 })
      hl('Todo', { fg = ct.background, bg = ct.red, bold = bold })
      hl('Conceal', { link = 'Keyword' })
      hl('pugJavascriptOutputChar', { link = 'jsonNumber' })
      hl('fzf1', { fg = ct.red, bg = bg2 })
      hl('fzf2', { fg = ct.magenta8, bg = bg2 })
      hl('fzf3', { fg = ct.crimson, bg = bg2 })
      hl('diffRemoved', { link = 'Removed' })
      hl('diffChanged', { link = 'Changed' })
      hl('diffAdded', { link = 'Added' })
      hl('diffLine', { fg = ct.red3, bold = bold })
      hl('diffSubname', { fg = ct.purple2, bold = bold })
      hl('diffComment', { fg = ct.pink })
      hl('BufferLineIndicatorSelected', { fg = ct.pink7 })
      hl('BufferLineBuffer', { link = 'Comment' })
      hl('BufferLineBufferVisible', { link = 'Comment' })
      hl('BufferLineFill', { bg = bg2 })
      hl('BuffetCurrentBuffer', { fg = ct.background, bg = ct.pink7 })
      hl('BuffetActiveBuffer', { fg = ct.bright, bg = ct.neardark4 })
      hl('BuffetBuffer', { fg = ct.gray, bg = ct.darkgray })
      hl('BuffetModCurrentBuffer', { fg = ct.background, bg = ct.red })
      hl('BuffetModActiveBuffer', { fg = ct.red, bg = ct.neardark4 })
      hl('BuffetModBuffer', { fg = ct.red, bg = ct.darkgray })
      hl('BuffetTrunc', { fg = ct.bright, bg = ct.neardark })
      hl('BuffetTab', { fg = ct.background, bg = ct.purple })
      hl('CmpItemAbbrDeprecated', { fg = ct.gray, strikethrough = true })
      hl('CmpItemAbbrMatch', { link = 'PmenuMatch' })
      hl('CmpItemAbbrMatchFuzzy', { link = 'PmenuMatch' })
      hl('CmpItemKindVariable', { fg = ct.cyan })
      hl('CmpItemKindInterface', { fg = ct.purple2 })
      hl('CmpItemKindText', { fg = ct.text })
      hl('CmpItemKindFunction', { fg = ct.pinkpop })
      hl('CmpItemKindMethod', { fg = ct.pink9 })
      hl('CmpItemKindKeyword', { fg = ct.pinkpop })
      hl('helpHyperTextEntry', { link = 'cssClassName' })
      hl('helpHeadline', { link = 'SpellCap' })
      hl('helpSectionDelim', { fg = ct.gray4 })
      hl('helpNote', { link = 'cssImportant' })
      hl('xmlNamespace', { link = 'jsonNumber' })
      hl('xmlAttribPunct', { link = 'cssImportant' })
      hl('xmlProcessingDelim', { link = 'cssImportant' })

      hl('NotifyBackground', { link = 'Normal' })
    end
    load_basic()
    load_plugins()

    vim.api.nvim_set_hl_ns(0)
  end,
}

--stylua: ignore end
