local _,SW=...
-- Length-prefixed fields, never evaluated as Lua. Hex transport keeps text paste-safe.
local LIMIT=250000
local keys={}; for k in pairs(SW.defaults) do keys[#keys+1]=k end; table.sort(keys)
local ranges={wheelScale={.5,1.8},wheelOpacity={.2,1},backgroundOpacity={0,1},wheelRadius={85,220},iconSize={24,80},wheelX={-500,500},wheelY={-300,300},doubleTapWindow={.1,.8},maxTapDuration={.05,.6},diagonalGrace={0,.25},minimapAngle={-360,360},chatCooldown={0,60}}
local function validSetting(k,v)
 local d=SW.defaults[k]; if type(v)~=type(d) then return false end
 if type(v)=='number' then local r=ranges[k] or {0,1}; return v>=r[1] and v<=r[2] end
 if k=='activationKey' then return ({LALT=true,RALT=true,LCTRL=true,RCTRL=true,LSHIFT=true,RSHIFT=true,NONE=true})[v] end
 if k=='activationMode' then return ({single=true,double=true,hold=true})[v] end
 if type(v)=='string' then return SW.ValidDirectionKey(v) end
 return true
end
function SW.ExportData(index)
 local out={}; local function put(v) local s=tostring(v); out[#out+1]=#s..':'..s end
 local list,seen={},{}
 local function add(m) if seen[m.id] then return end; seen[m.id]=true; list[#list+1]=m; for _,it in ipairs(m.items) do if it[4]=='wheel' then local i=SW.FindWheel(it[2]); if i then add(SW.menus[i]) end end end end
 if index then add(assert(SW.menus[index])) else for _,m in ipairs(SW.menus) do list[#list+1]=m end end
 put(index and 'wheel' or 'all'); put(#list)
 for _,m in ipairs(list) do put(m.id); put(m.name); for i=1,8 do local it=m.items[i]; put(it[1]); put(it[2] or ''); put(it[3]); put(type(it[3])=='number' and 'n' or 's'); put(it[4] or 'binding'); put(it.iconOverride and '1' or '0'); put(it.labelOverride and '1' or '0') end end
 if not index then for _,k in ipairs(keys) do put(SW.config[k]) end end
 local raw=table.concat(out); assert(#raw*2+4<=LIMIT,'Export too large'); return 'SW1:'..raw:gsub('.',function(c) return string.format('%02x',c:byte()) end)
end
function SW.ParseTransfer(code)
 assert(type(code)=='string' and #code<=LIMIT,'Invalid or oversized code'); code=code:match('^%s*(.-)%s*$'); local hex=code:match('^SW1:([0-9a-fA-F]+)$'); assert(hex and #hex%2==0,'Invalid export format')
 local raw=hex:gsub('..',function(c) return string.char(tonumber(c,16)) end); local pos=1
 local function get() local a,b,n=raw:find('^(%d+):',pos); n=tonumber(n); assert(a and n and n<=4096 and b+n<=#raw,'Invalid field'); pos=b+n+1; return raw:sub(b+1,b+n) end
 local mode=get(); assert(mode=='wheel' or mode=='all','Invalid mode'); local count=tonumber(get()); assert(count and count>=1 and count<=200 and count%1==0,'Invalid wheel count')
 local list,seen={},{}; local missing=0
 local allowed={}; for _,it in ipairs(SW.catalog) do if it[2] and it[4]~='macro' and it[4]~='wheel' then allowed[(it[4] or 'binding')..':'..it[2]]=true end end
 for j=1,count do local id,name=get(),get(); assert(id~='' and #id<=128 and not seen[id] and name~='' and #name<=256,'Invalid wheel'); seen[id]=true; local m={id=id,name=name,items={}}; list[j]=m
  for i=1,8 do local label,action,icon,itype,kind,io,lo=get(),get(),get(),get(),get(),get(),get(); assert(#label<=256 and #action<=256 and #icon<=512 and (itype=='n' or itype=='s') and (io=='0' or io=='1') and (lo=='0' or lo=='1'),'Invalid segment'); if itype=='n' then icon=tonumber(icon); assert(icon and icon>0 and icon<2147483648 and icon%1==0,'Invalid icon') end
   assert(kind=='binding' or kind=='emote' or kind=='addon' or kind=='macro' or kind=='wheel','Invalid action type'); if SW.IsRetiredAction(kind,action) then label,action,icon,io,lo='Empty','','INV_Misc_QuestionMark','0','0' end; assert(action=='' or kind=='macro' or kind=='wheel' or allowed[kind..':'..action],'Unknown action'); if kind=='macro' and action~='' and (tonumber(GetMacroIndexByName(action)) or 0)<=0 then missing=missing+1 end
   m.items[i]={label,action~='' and action or false,icon,kind,iconOverride=io=='1' or nil,labelOverride=lo=='1' or nil}
  end
 end
 for _,m in ipairs(list) do for _,item in ipairs(m.items) do if item[4]=='wheel' and item[2] and not seen[item[2]] then error('Unknown linked wheel') end end end
 local config={}; if mode=='all' then for _,k in ipairs(keys) do local v=get(); local t=type(SW.defaults[k]); if t=='number' then v=tonumber(v) elseif t=='boolean' then assert(v=='true' or v=='false','Invalid boolean'); v=v=='true' end; assert(validSetting(k,v),'Invalid setting: '..k); config[k]=v end; assert(SW.ValidDirectionSettings(config),'Invalid or conflicting directional keys') end
 assert(pos==#raw+1,'Unexpected trailing data'); return {mode=mode,list=list,config=config,missing=missing}
end
function SW.ApplyTransfer(data)
 assert(not InCombatLockdown(),'Unavailable in combat'); SW.Close(); SW.ResetActivation()
 local map={}; for _,m in ipairs(data.list) do local old=m.id; m.id=SW.NewWheelID(); map[old]=m.id end
 for _,m in ipairs(data.list) do for _,it in ipairs(m.items) do if it[4]=='wheel' then it[2]=map[it[2]] or 'missing-import-link' end end end
 if data.mode=='all' then for k,v in pairs(data.config) do SW.config[k]=v end; SW.menus=data.list else for _,m in ipairs(data.list) do table.insert(SW.menus,m) end end
 SW.config.wheels=SW.menus; SW.page=1; SW.rootPage=nil; SW.RefreshMinimap()
end
