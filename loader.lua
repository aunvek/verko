-- verko. loader | by aunvek & GPT-6.2
-- So funcionara depois que verko.lua estiver publicado no branch main.
-- Execute apenas codigo remoto que voce revisou.
local source = game:HttpGet('https://raw.githubusercontent.com/aunvek/verko/main/verko.lua')
local run = loadstring(source)
if type(run) ~= 'function' then error('verko.: falha ao compilar script remoto') end
return run()
