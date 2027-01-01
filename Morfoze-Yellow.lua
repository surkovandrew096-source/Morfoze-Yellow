-- Monday Lite | Dump_84283700565315, revision unknown
-- ZIP SHA256 f2333c699969e01709eb24635429b40e508def4f94d3e1cd8770e99ccac49813
-- PlayerScripts.ClientScript: 32906-32914,33206,33384-33401,34070,34377,
-- 41400-41850,45953-46040,48337-48586. UI and PNGs: Monday 10.0.
local me=game:GetService("Players").LocalPlayer
local Run=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local http=game:GetService("HttpService")
local id="Monday84283700565315"
local global=type(getgenv)=="function" and getgenv() or _G
if type(global[id])=="function" then global[id]() end
local screen=Instance.new("ScreenGui")
screen.Name=id
screen.ResetOnSpawn=false
screen.Parent=me:WaitForChild("PlayerGui")
local connections,undo={},{}
local closed,menuOpen,focused,editing=false,true,true,false
local status="Загрузка клиента"
local function listen(sig,f) table.insert(connections,sig:Connect(f)) end
local function finite(x) return type(x)=="number" and x==x and math.abs(x)<1e8 end
local c={fly=false,flyRate=10,lift=6,walls=true,noRender=false,fire=true,pop=true,block=true,camera=true,phase=false,phaseRate=5,dropRate=4,strafe=false,radius=2,orbitRate=6,direction=1,players=true,box=1,names=true,bars=true,distance=true,limit=3,aura=false,run=false,rate=6,mode=1,esp=true,style=6,color=1,size=2,speed=2,arc=3,fade=2,thick=2,
    targetHud=true,hudColor=2,hudDigits=2,hud=true,compact=false,theme=1,shade=2}
local ext={cfg=c,images={},time=0,
    colors={Color3.fromRGB(75,240,211),Color3.fromRGB(199,144,255),Color3.fromRGB(255,90,121),Color3.new(1,1,1)}
}

local function cleanup()
    if closed then return end
    closed=true
    for _,v in ipairs(connections) do v:Disconnect() end
    for i=#undo,1,-1 do pcall(undo[i]) end
    for _,list in ipairs({ext.nodes or {},ext.ring or {}}) do
        for _,node in ipairs(list) do node:Destroy() end
    end
    global[id]=nil
end
global[id]=function() cleanup() screen:Destroy() end
listen(screen.Destroying,cleanup)
local function enemy(p)
    return p and p~=me and p.Parent and p.Character and p.Character.Parent and not p.Character:FindFirstChild("Invisible")
end
local function paused() return closed or menuOpen or editing or not focused or UIS:GetFocusedTextBox()~=nil end
local function ringOff()
    if not ext.ringOwner then return end
    ext.ringOwner=nil
    for _,node in ipairs(ext.ring) do
        node.Line.Enabled=false
        node.Tail.Enabled=false
        node.Tail:Clear()
    end
end
local function ring(t,mid,w,h,a,color,scale,alpha)
    local count=32
    if not ext.ring then
        ext.ring={}
        for i=1,count do
            local node=Instance.new("Attachment")
            node.Name=id.."_Ring"
            node.Parent=workspace.Terrain
            ext.ring[i]=node
        end
        for i,node in ipairs(ext.ring) do
            local line,tail=Instance.new("Beam"),Instance.new("Trail")
            line.Name,tail.Name="Line","Tail"
            line.FaceCamera=true
            line.Segments=1
            tail.Lifetime=.29
            tail.MinLength=.01
            for _,v in ipairs({line,tail}) do
                v.Attachment0,v.Attachment1=node,ext.ring[i%count+1]
                v.LightEmission=.85
                v.LightInfluence=0
                v.Enabled=false
                v.Parent=node
            end
        end
    end
    if ext.ringOwner~=t.char or (ext.center-mid).Magnitude>h*2 then ringOff() end
    local radius=w*(1+.42*scale)
    local center=mid+Vector3.new(0,h*.48*math.sin(a*1.8),0)
    local width=h*({.006,.011,.018})[c.thick]
    local dirty=ext.ringColor~=color or ext.opacity~=alpha or ext.lineWidth~=width
    for i,node in ipairs(ext.ring) do
        local angle=i*math.pi*2/count
        node.WorldPosition=center+Vector3.new(math.cos(angle)*radius,0,math.sin(angle)*radius)
        if dirty then
            local line,tail=node.Line,node.Tail
            line.Width0,line.Width1=width,width
            line.Color,tail.Color=ColorSequence.new(color),ColorSequence.new(color)
            line.Transparency=NumberSequence.new(alpha)
            tail.Transparency=NumberSequence.new(.48+alpha*.5,1)
        end
    end
    if not ext.ringOwner then
        for _,node in ipairs(ext.ring) do node.Line.Enabled=true node.Tail.Enabled=true end
    end
    ext.ringColor,ext.opacity,ext.lineWidth=color,alpha,width
    ext.ringOwner,ext.center=t.char,mid
end
-- Embedded PNGs are decoded once, outside RenderStepped.
function ext.assets()
    local register=getcustomasset or getsynasset
    if type(writefile)~="function" or type(register)~="function" then
        ext.error="Нет writefile / getcustomasset"
        return
    end
    local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local map={}
    for i=1,#alphabet do map[alphabet:byte(i)]=i-1 end
    local function decode(s)
        local bytes={}
        for i=1,#s,4 do
            local a,b,c,d=s:byte(i,i+3)
            local n=map[a]*262144+map[b]*4096+(map[c] or 0)*64+(map[d] or 0)
            local v=string.char(math.floor(n/65536),math.floor(n/256)%256,n%256)
            bytes[#bytes+1]=v:sub(1,c==61 and 1 or d==61 and 2 or 3)
        end
        return table.concat(bytes)
    end
    for i,s in ipairs(ext.png()) do
        if closed then return end
        local name="Monday_Lite11_ESP_"..i..".png"
        local ok,uri=pcall(function()
            writefile(name,decode(s))
            return register(name)
        end)
        if ok and type(uri)=="string" and uri~="" then ext.images[i]=uri
        else ext.error="Не загружена текстура "..i warn("[Monday] PNG",i,uri) end
        task.wait()
    end
end
function ext.hide()
    ext.target=nil ringOff()
    if ext.sprite then ext.sprite.Visible=false end
    if ext.nodes then
        for _,b in ipairs(ext.beams) do b.Enabled=false end
    end
end
function ext.set(item)
    ext.target=item
    ext.untilTime=os.clock()+.25
    ext.hudItem,ext.hudUntil=item,ext.untilTime
end
function ext.draw(dt)
    local c,t=ext.cfg,ext.target
    local cam=workspace.CurrentCamera

    if closed or not c.esp or not t or not cam or paused() or os.clock()>ext.untilTime or
        t.char~=t.player.Character or not enemy(t.player) then ext.hide() return end
    local mid,w,h=t.mid,t.w,t.h
    local pos,on=cam:WorldToScreenPoint(mid)
    if not on or pos.Z<.05 then ext.hide() return end
    if ext.mode~=c.style then
        ext.hide()
        ext.target=t
        ext.mode=c.style
    end
    ext.shown=true
    ext.time=ext.time+math.min(dt,.1)*({.6,1.4,2.6,4})[c.speed]
    local a=ext.time
    local color=ext.colors[c.color]
    local scale=({.65,1,1.35,1.7})[c.size]
    local alpha=({0,.2,.4,.6})[c.fade]
    local uri=ext.images[c.style]

    if c.style==6 then ring(t,mid,w,h,a,color,scale,alpha) return end
    if c.style==5 then
        if not ext.nodes then
            ext.nodes,ext.beams={},{}
            for i=1,16 do
                local n=Instance.new("Attachment")
                n.Name=id.."_Link"
                n.Parent=workspace.Terrain
                ext.nodes[i]=n
            end
            for i,n in ipairs(ext.nodes) do
                local b=Instance.new("Beam")
                b.Enabled=false
                b.Attachment0,b.Attachment1=n,ext.nodes[i%16+1]
                b.FaceCamera=true
                b.TextureMode=Enum.TextureMode.Stretch
                b.TextureSpeed=0
                b.LightEmission=.35
                b.LightInfluence=0
                b.Segments=1
                b.Parent=n
                ext.beams[i]=b
            end
        end
        local radius=w+.32*scale
        local width=radius*({.2,.3,.42})[c.thick]
        for i,n in ipairs(ext.nodes) do
            local u=i*math.pi/8+a
            n.WorldPosition=mid+Vector3.new(radius*math.cos(u),h*.18*math.sin(2*u-a*3),radius*math.sin(u))
            local b=ext.beams[i]
            if ext.paintKey~=uri or ext.tint~=color or alpha~=ext.alpha or width~=ext.width then
                b.Texture=uri or ""
                b.TextureLength=1
                b.Width0,b.Width1=uri and width or .04,uri and width or .04
                b.Color=ColorSequence.new(color)
                b.Transparency=NumberSequence.new(alpha)
            end
            b.Enabled=true
        end
        ext.paintKey,ext.tint,ext.alpha,ext.width=uri,color,alpha,width
        return
    end
    local image=ext.sprite
    local span=math.clamp(cam.ViewportSize.Y*math.max(h,1.4)*scale/(2*pos.Z*math.tan(math.rad(cam.FieldOfView/2))),26,320)
    image.Position=UDim2.fromOffset(pos.X,pos.Y)
    image.Size=UDim2.fromOffset(span,span)
    image.Image=uri or ""
    image.ImageColor3=color
    image.ImageTransparency=alpha
    image.Rotation=math.sin(a)*({45,100,180,360})[c.arc]
    ext.symbol.Text=uri and image.IsLoaded and "" or ({"◇","◎","★","❄"})[c.style]
    ext.symbol.TextColor3=color
    ext.symbol.TextTransparency=alpha
    image.Visible=true
end
function ext.init()
    local img=Instance.new("ImageLabel")
    img.BackgroundTransparency=1
    img.AnchorPoint=Vector2.new(.5,.5)
    img.Visible=false
    img.Name="TargetESP"
    img.Parent=screen
    ext.sprite=img
    local s=Instance.new("TextLabel")
    s.Size=UDim2.fromScale(1,1)
    s.BackgroundTransparency=1
    s.TextScaled=true
    s.Parent=img
    ext.symbol=s
    task.spawn(ext.assets)
    listen(Run.RenderStepped,function(dt)
        if closed or (ext.failed and ext.failed==c.style) then return end
        local ok,err=pcall(ext.draw,dt)
        if not ok then
            ext.failed=c.style
            ext.hide()
            ext.error="Ошибка отрисовки"
            warn("[Monday] ESP",err)
        end
    end)
end
function ext.png()
    return {
        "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"
    }
end

local E,bodyState,stamp,charge,seen=nil,nil,0,0,0
local function install(env,k,value)
    local old=env[k]
    table.insert(undo,function() if env[k]==value then env[k]=old end end)
    env[k]=value
    assert(env[k]==value,k)
end
local function proxy(t,k,f) return setmetatable({[k]=f},{__index=t}) end
-- Dump 84283700565315: ClientScript 1193-1198,45953-46099;
-- LocalEntity 622,1563-1655,2126. All displacement is in blocks per 50 ms.
local candidate,visibleTargets=nil,{}
local horizontal=Vector3.new(1,0,1)
local plan,holdOwner
local function orbit(st)
    local t=candidate
    if not (c.strafe and c.aura and t and t.at and os.clock()-t.at<.18) then return end
    if not enemy(t.player) or t.char~=t.player.Character or t.owner~=me.Character then return end
    local row=E.localentities[t.player]
    local ent=row and row.Entity
    if not ent or ent.Player~=t.player or not finite(ent.Health) or ent.Health<=0
        or typeof(row.Pos)~="Vector3" or E.CombatReach.gamemodeOf(t.player)==3 then return end
    local delta=(st.Pos-row.Pos)*horizontal
    local d=delta.Magnitude
    if not finite(d) or d>t.reach+1 or math.abs(st.Pos.Y-row.Pos.Y)>t.reach+2 then return end
    local step=c.orbitRate/20
    if c.radius==0 then
        if d<.001 then return Vector3.new(0,0,0) end
        return delta*(-math.min(1,step/d))
    end
    local radial=d>.001 and delta.Unit or Vector3.new(1,0,0)
    local tangent=Vector3.new(-radial.Z,0,radial.X)
    -- Spend part of the step closing the radius error, then follow a circular chord.
    local correction=math.clamp(c.radius-d,-step*.8,step*.8)
    local nextRadius=d+correction
    local arc=math.sqrt(math.max(0,step*step-correction*correction))
    local angle=math.min(1.25,arc/math.max(.001,math.sqrt(d*nextRadius)))
    if c.direction==2 then angle=-angle end
    local out=(radial*math.cos(angle)+tangent*math.sin(angle))*nextRadius-delta
    if out.Magnitude>step then return out.Unit*step end
    return out
end
local function prepare(st,input)
    plan=nil
    if not c.phase then holdOwner=nil end
    if ext.noTick or not (c.fly or c.phase or (c.strafe and c.aura)) or paused() or input.sitting or st.Fly or st.ElytraFlying
        or E.isMenuBlockingGameplay() or typeof(st.Pos)~="Vector3" or not finite(st.Pos.Magnitude)
        or typeof(st.Motion)~="Vector3" or not finite(st.Motion.Magnitude) then return end
    local char=me.Character
    local human=char and char.Parent and char:FindFirstChildOfClass("Humanoid")
    if not human or (finite(human.Health) and human.Health<=0) then return end
    local down=input.sneakKey==true or st.Sneak==true
    local step=orbit(st)
    if c.fly or c.phase then
        if c.fly then holdOwner=nil
        elseif down then holdOwner=char elseif st.jump then holdOwner=nil end
        if not step then
            local d=human.MoveDirection*horizontal
            if input.moving and finite(d.Magnitude) and d.Magnitude>.01 then
                step=d.Unit*((c.fly and c.flyRate or c.run and c.rate or c.phaseRate)/20)
            else step=Vector3.new(0,0,0) end
        end
    end
    if not step or not finite(step.Magnitude) then return end
    local up=st.jump==true or human.Jump==true
    local vertical=((up and 1 or 0)-(down and 1 or 0))*c.lift/20
    plan={st=st,char=char,fly=c.fly,vertical=vertical,phase=c.phase,step=step,down=down,lock=holdOwner==char}
    return true
end
local function finishPhase(st,before,p)
    if closed or not c.phase or me.Character~=p.char or typeof(st.Pos)~="Vector3"
        or typeof(st.Motion)~="Vector3" or not finite(st.Pos.Magnitude) then return end
    local dy=st.Pos.Y-before.Y
    local vy=st.Motion.Y
    if p.fly then dy=p.vertical vy=0
    elseif p.down then dy=-c.dropRate/20 vy=0
    elseif p.lock then dy=0 vy=0
    elseif dy>0 and not st.jump and vy<=0 then dy=0 end
    local displacement=p.step+Vector3.new(0,dy,0)
    st.Pos=before+displacement
    st.lastPos=st.Pos
    st.LastMove=displacement
    st.Motion=Vector3.new(0,vy,0)
    st.Wall,st.MinorWall=false,false
end
local function move(st,input)
    bodyState,stamp=st,os.clock()
    if prepare(st,input) then return end
    if not c.run or paused() or not input.moving or input.sitting or st.Fly or st.ElytraFlying
        or st.Swimming or st.Sneak or st.Crawling or st.InWater or input.usingItem then return end
    local char=me.Character
    local human=char and char:FindFirstChildOfClass("Humanoid")
    if not human or typeof(st.Motion)~="Vector3" then return end
    local d=human.MoveDirection*Vector3.new(1,0,1)
    if d.Magnitude<.01 or not finite(d.Magnitude) then return end
    local v=st.Motion
    if not finite(v.Magnitude) or v.Magnitude>4 then return end
    local speed=c.rate/20
    if Vector3.new(v.X,0,v.Z).Magnitude>speed*1.8 then return end
    st.Motion=d.Unit*speed+Vector3.new(0,v.Y,0)
end
local function readyHit()
    local m,r=E.MeleeClient,E.MeleeRules
    if not c.aura or paused() or not me.Character or not me.Character.Parent or E.isMenuBlockingGameplay() or os.clock()-stamp>.3
        or m.isUsingItem() or m.handsBusy() or not r.canStartAttack(m.missTime)
        or m.strength(.5)<1 or E.CombatReach.gamemodeOf(me)==3 then return false end
    local st=bodyState
    if not st then return false end
    if c.mode==1 then return true end
    if c.mode==2 then return m.predictsCrit(true,m.effects()) end
    if not st.OnGround or st.sprint or r.kind(m.mainId())~="sword" or typeof(st.lastPos)~="Vector3" then return false end
    return ((st.Pos-st.lastPos)*Vector3.new(1,0,1)).Magnitude*.6<r.moveSpeed(m.effects(),false)
end

local function choose(frame)
    candidate=nil
    table.clear(visibleTargets)
    if paused() or not (c.aura or c.esp or c.targetHud) or E.isMenuBlockingGameplay() then return end
    charge=E.MeleeClient.strength(.5)
    local reach=E.CombatReach
    local best=math.huge
    local scale=E.b_size
    if not finite(scale) or scale<=0 then return end
    local lerp=math.clamp(E.partialTick(),0,1)
    for p,row in pairs(E.localentities) do
        local ent=row.Entity
        if typeof(p)=="Instance" and ent and ent.Player==p and enemy(p) and finite(ent.Health) and ent.Health>0
            and typeof(row.Pos)=="Vector3" and (row.Pos-frame.eye).Magnitude<frame.eReach+3 and reach.gamemodeOf(p)~=3 then
            local pos=typeof(row.lastPos)=="Vector3" and row.lastPos:Lerp(row.Pos,lerp) or row.Pos
            local lo,hi=reach.pickBoxOf("player",ent,pos,reach.playerPoseOfSnapshot(ent))
            local center=(lo+hi)*.5
            local delta=center-frame.eye
            if delta.Magnitude>.001 then
                local dir=delta.Unit
                local dist=reach.rayAABB(frame.eye,dir,frame.eReach,lo,hi)
                if dist and dist<frame.eReach and dist>=(frame.eMin or 0) then
                    visibleTargets[p]={at=os.clock(),owner=me.Character,reach=frame.eReach,player=p,char=p.Character,entity=ent,dir=dir,mid=(center-Vector3.new(.5,.5,.5))*scale,
                        h=(hi.Y-lo.Y)*scale,w=(hi.X-lo.X)*scale*.5}
                    if dist<best then best=dist candidate=visibleTargets[p] end
                end
            end
        end
    end
    if candidate and c.aura then
        ext.set(candidate)
        if readyHit() then frame.dir=candidate.dir candidate.aimed=true end
    end
end
local function observe(hit,dist,offset)
    seen=seen+1
    local n,t=seen,candidate
    if not c.aura and hit then t=visibleTargets[hit.Player] end
    if not t or not hit or hit.Player~=t.player or not offset or not dist or dist>=E.CombatPickFrameData.eReach then return end
    ext.set(t)
    if not c.aura or charge<1 then return end
    task.defer(function()
        if closed or n~=seen or candidate~=t or E.CombatTargetHitOffset~=offset or E.targetCrystal then return end
        local ok,err=pcall(function()
            if t.char==t.player.Character and enemy(t.player) and t.entity.Health>0 and readyHit() then E.attemptAttack() end
        end)
        if not ok then status="Ошибка атаки" warn(err) end
    end)
end
-- ClientScript 283-339,42114-42294,43215-43285,44372-44379.
local function renderOptions()
    local gui=me:WaitForChild("PlayerGui")
    local hidden={}
    local function mask(key,obj,field,want)
        local old=hidden[key]
        if old and (not want or old.obj~=obj) then
            if old.obj.Parent and old.obj[field]==false then old.obj[field]=old.value end
            hidden[key]=nil
        end
        if want and obj and obj[field] then
            hidden[key]={obj=obj,value=obj[field]}
            obj[field]=false
        end
    end
    local function paint(off)
        local enabled=not off and c.noRender
        local main=gui:FindFirstChild("MainGui")
        mask("fire",main and main:FindFirstChild("Fire"),"Visible",enabled and c.fire)
        mask("block",main and main:FindFirstChild("SuffocationOverlay"),"Visible",enabled and c.block)
        mask("pop",gui:FindFirstChild("TotemActivation"),"Enabled",enabled and c.pop)
    end
    table.insert(undo,function() paint(true) end)
    local function update()
        if closed then return end
        if c.noRender or next(hidden) then paint(false) end
        if not (c.noRender and c.camera and E and (E.F5Mode==1 or E.F5Mode==2)) then return end
        local cam=workspace.CurrentCamera
        local aim=E.CamAimCF
        local zoom=me.CameraMaxZoomDistance
        if not cam or not aim or not finite(zoom) or zoom<1 or not me.Character then return end
        -- Keep the game's front/rear orientation and camera bob, change only the clipped distance.
        local wanted=cam.Focus.Position-aim.LookVector*zoom
        local delta=wanted-aim.Position
        if finite(delta.Magnitude) and delta.Magnitude>.001 and delta.Magnitude<=zoom+1 then
            cam.CFrame=cam.CFrame+delta
        end
    end
    if Run.BindToRenderStep then
        local key=id.."_Display"
        Run:BindToRenderStep(key,Enum.RenderPriority.Last.Value,update)
        table.insert(undo,function() Run:UnbindFromRenderStep(key) end)
    else listen(Run.RenderStepped,update) end
end
renderOptions()
local function localPop(soundId)
    local audio=Instance.new("Sound")
    audio.Name="TotemUse"
    audio.SoundId="rbxassetid://"..tostring(soundId or 127854195349115)
    audio.Volume=1
    audio.Parent=game:GetService("SoundService")
    game:GetService("Debris"):AddItem(audio,5)
    audio:Play()
end
local function connect()
    assert(type(getsenv)=="function","Delta: getsenv недоступен")
    local client=me:WaitForChild("PlayerScripts"):WaitForChild("ClientScript",30)
    assert(client,"ClientScript не найден")
    for i=1,120 do
        if closed then return end
        local ok,e=pcall(getsenv,client)
        if ok and e and e.attemptAttack and e.isMenuBlockingGameplay and e.CombatPickFrame and e.partialTick then E=e break end
        task.wait(.5)
    end
    if closed then return end
    assert(E and E.MovementRules and E.CombatPick and E.MeleeClient and E.CombatReach,"API клиента не найден")
    local movement,picker,frame=E.MovementRules,E.CombatPick,E.CombatPickFrame
    local function check(ok,err)
        if not ok and not ext.warned then ext.warned=true status="Ошибка API" warn("[Monday]",err) end
    end
    if type(E.showTotemActivation)=="function" then
        local original=E.showTotemActivation
        install(E,"showTotemActivation",function(name,pos,extra,sound,...)
            if not closed and c.noRender and c.pop and name==me.Name then
                pcall(localPop,sound)
                return
            end
            return original(name,pos,extra,sound,...)
        end)
    end
    if type(E.LET)=="function" then
        local physics=E.LET
        install(E,"LET",function(st,world,dt)
            local p=plan
            plan=nil
            if closed or not p or p.st~=st or p.char~=me.Character or paused() or dt~=.05 then
                return physics(st,world,dt)
            end
            local before=st.Pos
            local forward,side=st.moveForward,st.moveStrafe
            st.moveForward,st.moveStrafe=0,0
            local v=st.Motion
            local jump=st.jump
            if p.fly then
                st.jump=false
                st.Motion=p.phase and Vector3.new(0,0,0) or p.step+Vector3.new(0,p.vertical,0)
            elseif p.phase then
                st.Motion=Vector3.new(0,v.Y,0)
            else
                st.Motion=p.step+Vector3.new(0,v.Y,0)
            end
            local result=physics(st,world,dt)
            if p.fly then
                st.jump=jump
                st.Motion=Vector3.new(0,0,0)
            end
            st.moveForward,st.moveStrafe=forward,side
            if p.phase then check(pcall(finishPhase,st,before,p)) end
            return result
        end)
    else
        ext.noTick=true
    end
    install(E,"MovementRules",proxy(movement,"clientMovementInput",function(st,input)
        local result,side=movement.clientMovementInput(st,input)
        if not closed then check(pcall(move,st,input)) end
        return result,side
    end))
    install(E,"CombatPickFrame",function()
        local f=frame()
        if not closed then check(pcall(choose,f)) end
        return f
    end)
    install(E,"CombatPick",proxy(picker,"pick",function(args)
        local hit,d,o=picker.pick(args)
        -- ClientScript 48543-48584: the normal pick is shortened by blockDist.
        local t=candidate
        if not hit and not closed and c.aura and c.walls and t and t.aimed
            and args.dir==t.dir and finite(args.maxT) and args.maxT<t.reach and not paused() then
            local copy={}
            for k,v in pairs(args) do copy[k]=v end
            copy.maxT=t.reach
            local ok,target,dist,offset=pcall(picker.pick,copy)
            if ok and target and target.Player==t.player and finite(dist) and dist<t.reach and offset then
                hit,d,o=target,dist,offset
            end
        end
        if not closed then check(pcall(observe,hit,d,o)) end
        return hit,d,o
    end))
    status=ext.noTick and "Нет LET" or "Готово"
end
-- Player ESP uses the same interpolated block coordinates as ClientScript.
local function installPlayers()
    local layer=Instance.new("Frame")
    layer.Name="PlayerOverlay"
    layer.Size=UDim2.fromScale(1,1)
    layer.BackgroundTransparency=1
    layer.Parent=screen
    local boxes={}
    local tick=0
    local px=UDim2.fromOffset
    local dark=Color3.fromRGB(12,12,19)
    local function rect(parent,name,color)
        local a=Instance.new("Frame")
        a.Name=name
        a.BackgroundColor3=color
        a.BorderSizePixel=0
        a.Parent=parent
        return a
    end
    local function create()
        local root=rect(layer,"PlayerBox",dark)
        root.BackgroundTransparency=1
        local lines={}
        for i=1,8 do
            local bg=rect(root,"Shadow",dark)
            bg.BackgroundTransparency=.14
            local fg=rect(bg,"Edge",ext.colors[c.color])
            fg.Position=px(1,1)
            fg.Size=UDim2.new(1,-2,1,-2)
            lines[i]={bg,fg}
        end
        local rail=rect(root,"HealthRail",dark)
        rail.Position=px(-7,-1)
        rail.Size=UDim2.new(0,4,1,2)
        local bar=rect(rail,"HP",dark)
        bar.AnchorPoint=Vector2.new(0,1)
        bar.Position=UDim2.new(0,1,1,-1)
        local tag=Instance.new("TextLabel")
        tag.Name="PlayerTag"
        tag.AnchorPoint=Vector2.new(.5,1)
        tag.Position=UDim2.new(.5,0,0,-4)
        tag.BackgroundColor3=dark
        tag.BackgroundTransparency=.18
        tag.BorderSizePixel=0
        tag.Font=Enum.Font.GothamMedium
        tag.TextSize=12
        tag.TextColor3=Color3.new(1,1,1)
        tag.Parent=root
        local corner=Instance.new("UICorner")
        corner.CornerRadius=UDim.new(0,5)
        corner.Parent=tag
        return {root=root,tag=tag,lines=lines,rail=rail,bar=bar}
    end
    local function paint(cam,p,row,ent,scale,k,origin)
        local pos=typeof(row.lastPos)=="Vector3" and row.lastPos:Lerp(row.Pos,k) or row.Pos
        local dist=(pos-origin).Magnitude
        if not finite(dist) or dist>({32,64,128,256,512})[c.limit] then return end
        local r=E.CombatReach
        local lo,hi=r.pickBoxOf("player",ent,pos,r.playerPoseOfSnapshot(ent))
        local center=((lo+hi)*.5-Vector3.new(.5,.5,.5))*scale
        local projected,on=cam:WorldToScreenPoint(center)
        if not on or projected.Z<.2 then return end
        local factor=scale*cam.ViewportSize.Y/(2*projected.Z*math.tan(math.rad(cam.FieldOfView)*.5))
        local h=math.max(10,math.round((hi.Y-lo.Y)*factor))
        local w=math.max(7,math.round((hi.X-lo.X)*factor*1.18))
        if not finite(h+w) or h>cam.ViewportSize.Y*2 then return end
        local b=boxes[p] or create()
        boxes[p]=b
        b.tick=tick
        b.root.Position=px(math.round(projected.X-w*.5),math.round(projected.Y-h*.5))
        b.root.Size=px(w,h)
        local color=ext.colors[c.color]
        local full=c.box==2
        local dx=full and w or math.max(3,math.round(w*.27))
        local dy=full and h or math.max(3,math.round(h*.21))
        if b.w~=w or b.h~=h or b.color~=color or b.style~=c.box then
            b.w,b.h,b.color,b.style=w,h,color,c.box
            for i,line in ipairs(b.lines) do
                local horizontal=i%2==1
                local right=(i-1)%4>=2
                local bottom=i>4
                local a=horizontal and dx or 1
                local z=horizontal and 1 or dy
                line[1].Visible=c.box~=3 and not (full and ((horizontal and right) or (not horizontal and bottom)))
                line[1].Position=px((right and w-a or 0)-1,(bottom and h-z or 0)-1)
                line[1].Size=px(a+2,z+2)
                line[2].BackgroundColor3=color
            end
        end
        local max=finite(ent.MaxHealth) and ent.MaxHealth>0 and ent.MaxHealth or 20
        local ratio=math.clamp(ent.Health/max,0,1)
        b.rail.Visible=c.bars
        b.bar.Size=px(2,math.max(1,math.round(h*ratio)))
        b.bar.BackgroundColor3=Color3.fromRGB(math.round(250-160*ratio),math.round(70+160*ratio),112)
        local text=c.names and p.Name or ""
        if c.bars then text=text.."  "..math.ceil(ent.Health).." HP" end
        if c.distance then text=text.."  "..math.round(dist).." бл." end
        b.tag.Visible=text~=""
        if b.tag.Text~=text then
            b.tag.Text=text
            b.tag.Size=px(math.ceil(b.tag.TextBounds.X)+14,19)
            if b.tag.TextBounds.X<2 then b.tag.Size=px(#text*8+12,19) end
        end
    end
    local function update()
        tick=tick+1
        local cam=workspace.CurrentCamera
        local enabled=c.players and E and E.localentities and cam and not menuOpen and not editing and focused
        layer.Visible=enabled and true or false
        if enabled and finite(E.b_size) and E.b_size>0 then
            local origin=bodyState and bodyState.Pos
            if typeof(origin)~="Vector3" then origin=cam.CFrame.Position*(1/E.b_size)+Vector3.new(.5,.5,.5) end
            local k=math.clamp(E.partialTick(),0,1)
            for p,row in pairs(E.localentities) do
                if typeof(p)=="Instance" and enemy(p) and typeof(row.Pos)=="Vector3" then
                    local ent=row.Entity
                    if ent and ent.Player==p and finite(ent.Health) and ent.Health>0 and E.CombatReach.gamemodeOf(p)~=3 then
                        paint(cam,p,row,ent,E.b_size,k,origin)
                    end
                end
            end
        end
        for player,b in pairs(boxes) do
            if b.tick~=tick then b.root:Destroy() boxes[player]=nil end
        end
    end
    listen(Run.RenderStepped,function()
        if closed then return end
        local ok,err=pcall(update)
        if not ok then
            layer.Visible=false
            if not ext.playerWarning then warn("[Monday] Player ESP",err) ext.playerWarning=true end
        end
    end)
end
installPlayers()
ext.init()

-- Morfoze Hack / black and yellow mobile sidebar
local function mountMenu()
    local ui,paint,widgets={},{},{}
    local rgb,px=Color3.fromRGB,UDim2.fromOffset
    local base,deep,tile,edge=rgb(12,12,13),rgb(7,7,8),rgb(24,24,25),rgb(44,44,45)
    local side,control,outline=rgb(18,18,19),rgb(35,35,37),rgb(56,56,58)
    local white,muted,dim=rgb(249,249,247),rgb(204,204,205),rgb(155,155,158)
    local palette={rgb(255,222,39),rgb(255,138,63),rgb(107,154,255),rgb(181,141,255),rgb(84,224,184),rgb(255,127,171)}
    local paletteIndex=1
    local accent,ink,tint=palette[1],palette[1],tile
    local tweens=game:GetService("TweenService")
    local ease=TweenInfo.new(.13,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
    local onLeft,capturing,gesture=false,false,nil
    local save,refresh,openMenu,editLayout,layout,place
    local center,right=Enum.TextXAlignment.Center,Enum.TextXAlignment.Right
    local inputType=Enum.UserInputType
    local function make(kind,parent,name,props)
        local instance = Instance.new(kind)
        instance.Name = name
        for k,v in pairs(props) do instance[k] = v end
        instance.Parent = parent
        return instance
    end
    local function corners(obj,radius)
        make("UICorner",obj,"Radius",{CornerRadius=UDim.new(0,radius)})
    end
    local function panel(parent,name,x,y,w,h,color,radius,clickable)
        local p = make(clickable and "TextButton" or "Frame",parent,name,{
            Position=px(x,y), Size=px(w,h), BorderSizePixel=0,
            BackgroundColor3=color or base, BackgroundTransparency=color and 0 or 1
        })
        if clickable then
            p.Text = ""
            p.AutoButtonColor = false
        end
        if radius then corners(p,radius) end
        return p
    end
    local function label(parent,name,value,x,y,width,h,size,color,bold,align)
        return make("TextLabel",parent,name,{
            Text=value,TextColor3=color,TextSize=size,BackgroundTransparency=1,
            Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium,
            TextXAlignment=align or Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,
            Position=px(x,y),Size=UDim2.new(1,width,0,h)
        })
    end
    local function stroke(o,color)
        return make("UIStroke",o,"Edge",{Thickness=1,Color=color or edge,
            ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
    end
    local function click(o,f)
        listen(o.Activated,function() if not closed then f() end end)
    end
    local function mark(o,x,y,w,h,col,angle)
        local p=panel(o,"Mark",x,y,w,h,col,math.min(w,h)/2)
        p.Rotation=angle or 0
        return p
    end
    local function cross(o,x,y,c)
        for _,a in ipairs({45,-45}) do mark(o,x-7,y-1,14,2,c,a) end
    end
    screen.DisplayOrder=60
    screen.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    local root=make("Frame",screen,"Viewport",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
    local shade=panel(root,"Backdrop",0,0,0,0,rgb(0,0,0),nil,true)
    shade.Size=UDim2.fromScale(1,1)
    shade.BackgroundTransparency=.52
    shade.Modal=true
    shade.Visible=false
    shade.ZIndex=2
    local tray=panel(root,"Floating",0,0,0,0)
    tray.Size=UDim2.fromScale(1,1)
    tray.ZIndex=3
    local function lower(text)
        local out={}
        for _,cp in utf8.codes(string.lower(text)) do
            if cp>=1040 and cp<=1071 then cp=cp+32 end
            if cp==1025 or cp==1105 then cp=1077 end
            table.insert(out,utf8.char(cp))
        end
        return table.concat(out)
    end
    local menu={percent=75}
    function menu.baseScale()
        local size=root.AbsoluteSize
        return math.clamp(math.min((size.X-16)/266,(size.Y-16)/148),.05,1)
    end
    function menu.maxScale()
        local size=root.AbsoluteSize
        return math.max(.01,math.min((size.X-16)/260,(size.Y-16)/78))
    end
    local body
    local function stopGesture()
        local old=gesture
        if old and old.widget then old.widget.box.ZIndex=old.widget.layer end
        if menu.editStatus then menu.editStatus() end
        gesture=nil
        if old and (old.slide or (editing and old.moved)) then save() end
        body.ScrollingEnabled=true
    end
    local function themed(f) table.insert(paint,f) end
    -- A small set of stroke icons drawn locally, shared by the sidebar and cards.
    local function symbol(parent,index,x,y,scale)
        local holder=panel(parent,"Icon",x,y,24,24)
        make("UIScale",holder,"Scale",{Scale=scale or 1})
        local parts,rims={},{}
        local function line(a,b,d,e,t)
            local dx,dy=d-a,e-b
            local l=mark(holder,0,0,math.sqrt(dx*dx+dy*dy)+1,t or 1.9,ink,math.deg(math.atan2(dy,dx)))
            l.AnchorPoint=Vector2.new(.5,.5)
            l.Position=px((a+d)/2,(b+e)/2)
            table.insert(parts,l)
        end
        local function path(...)
            local p={...}
            for i=1,#p-2,2 do line(p[i],p[i+1],p[i+2],p[i+3]) end
        end
        local function ring(a,b,w,h,r)
            local rim=stroke(panel(holder,"Outline",a,b,w,h,nil,r),ink)
            rim.Thickness=1.8
            table.insert(rims,rim)
        end
        if index==1 or index=="esp" then
            ring(3,3,18,18,9)
            line(1,12,6,12) line(18,12,23,12) line(12,1,12,6) line(12,18,12,23)
            line(12,12,12,12,3)
        elseif index==2 then
            path(8,20,3,17,1,8,23,4,19,10,7,12,11,16,16,15,19,12)
        elseif index==3 or index=="noRender" then
            path(1,12,6,7,12,5,18,7,23,12,18,17,12,19,6,17,1,12)
            ring(9,9,6,6,3)
            if index=="noRender" then line(3,3,21,21) end
        elseif index==4 or index=="players" then
            ring(7.5,2,9,9,5) ring(3,14,18,8,4)
        elseif index==5 then
            for _,p in ipairs({{3,3},{14,3},{3,14},{14,14}}) do ring(p[1],p[2],7,7,2) end
        elseif index==6 or index=="Theme" then
            for i=0,2 do
                local y=5+7*i
                local a=i==1 and 15 or 8
                line(2,y,a-3,y) line(a+3,y,22,y) ring(a-2.5,y-2.5,5,5,3)
            end
        elseif index=="aura" then
            path(7,14,17,4,22,2,20,8,10,17)
            line(4,11,13,20,2.4) line(7,17,3,21,2.4) line(2,19,5,22)
        elseif index=="strafe" then
            path(3,12,4,8,7,5,12,3,17,4,21,8)
            path(21,3,21,8,16,8)
            path(21,12,20,16,17,19,12,21,7,20,3,16)
            path(3,21,3,16,8,16)
            line(12,12,12,12,4)
        elseif index=="run" then
            path(14,2,4,14,11,14,9,22,20,9,13,9,14,2)
        elseif index=="phase" then
            path(2,8,12,3,22,8,12,13,2,8) path(2,13,12,18,22,13) path(2,17,12,22,22,17)
        elseif index=="fly" then
            path(2,11,22,2,14,22,11,14,2,11) line(11,14,22,2)
        elseif index=="targetHud" then
            path(3,9,4,5,8,4,12,7,16,4,20,5,21,9,20,13,12,21,4,13,3,9)
        elseif index=="hud" or index=="EditLayout" then
            ring(2,4,20,16,3) line(3,9,21,9) line(10,9,10,19)
        elseif index=="Touch" then
            ring(5,2,14,20,3) line(10,19,14,19)
        elseif index=="Keybinds" then
            ring(1,5,22,14,2) line(8,15,16,15)
            for i=0,3 do line(6+4*i,10,6+4*i,10,2) end
        elseif index=="ResetLayout" then
            path(3,4,3,10,9,10) path(3,10,7,5,12,3,18,5,21,10,20,16,16,20,10,21,5,18)
        elseif index=="Unload" then
            path(7,4,3,8,3,15,7,20,12,21,17,20,21,15,21,8,17,4)
            line(12,2,12,11,2.4)
        else
            -- Slanted M on the yellow launcher and brand tile.
            line(2,19,6,5,3.8) line(6,5,11,15,3.8)
            line(11,15,21,5,3.8) line(21,5,17,19,3.8)
        end
        local last
        local function paintIcon(color)
            if color==last then return end
            last=color
            for _,v in ipairs(parts) do v.BackgroundColor3=color end
            for _,v in ipairs(rims) do v.Color=color end
        end
        return holder,paintIcon
    end
    local function monogram(parent,x,y,size)
        local _,paintIcon=symbol(parent,"brand",x,y,size/24)
        paintIcon(deep)
    end
    local function chevron(parent,offset,flip)
        local a=panel(parent,"Chevron",0,0,14,14)
        a.Position=UDim2.new(1,offset,.5,-7)
        mark(a,1,6,7,1.7,muted,40)
        mark(a,6,6,7,1.7,muted,-40)
        a.Rotation=flip or 0
        return a
    end
    local function rule(parent,x,y)
        local line=panel(parent,"Rule",x,y,0,1,edge)
        line.Size=UDim2.new(1,-2*x,0,1)
        return line
    end
    local window=panel(root,"Morfoze",0,0,0,0,base,16)
    window.Active=true
    window.ZIndex=4
    stroke(window,outline)
    local rail=panel(window,"Sidebar",0,0,0,0,side,16)
    local seam=panel(rail,"Seam",0,0,16,0,side)
    seam.Position=UDim2.new(1,-16,0,0)
    seam.Size=UDim2.new(0,16,1,0)
    local edgeLine=panel(rail,"Divider",0,0,1,0,edge)
    edgeLine.Position=UDim2.new(1,-1,0,0)
    edgeLine.Size=UDim2.new(0,1,1,0)
    local logo=panel(rail,"Logo",13,12,36,36,accent,10)
    monogram(logo,6,6,24)
    local brand=label(rail,"Brand","Morfoze Hack",58,8,-61,24,15,white,true)
    local version=label(rail,"Connection","Загрузка клиента",70,31,-72,17,11,muted)
    local connectionDot=panel(rail,"Indicator",58,37,6,6,accent,4)
    stroke(connectionDot,side).Thickness=2
    local function scroll(parent,name)
        return make("ScrollingFrame",parent,name,{
            CanvasSize=px(0,0),ScrollingDirection=Enum.ScrollingDirection.Y,
            BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,
            ScrollBarImageColor3=accent,ClipsDescendants=true
        })
    end
    local tabs=scroll(rail,"Tabs")
    tabs.Position=px(0,60)
    tabs.Size=UDim2.new(1,0,1,-65)
    tabs.ScrollBarThickness=1
    local header=panel(window,"Header",0,0,0,60)
    local slashes=panel(header,"Stripes",19,21,18,18)
    local s1=mark(slashes,2,0,4,18,accent,18)
    local s2=mark(slashes,10,0,4,18,accent,18)
    local crumb=label(header,"Page","",46,0,-48,60,19,white,true)
    local close=panel(header,"Close",0,0,44,44,nil,nil,true)
    close.Position=UDim2.new(1,-52,0,8)
    local cap=panel(close,"Cap",5,5,34,34,control,10)
    cross(cap,17,17,muted)
    local top=panel(header,"SearchBar",0,11,224,38,side,10)
    local searchEdge=stroke(top,outline)
    stroke(panel(top,"Lens",12,11,12,12,nil,6),muted).Thickness=1.6
    mark(top,21,23,7,2,muted,45)
    local searching=false
    local search=make("TextBox",top,"Search",{
        Size=UDim2.new(1,-70,1,0),Position=px(34,0),BackgroundTransparency=1,
        ClearTextOnFocus=false,Text="",TextSize=13,Font=Enum.Font.GothamMedium,
        TextColor3=white,PlaceholderText="Поиск модулей",PlaceholderColor3=dim,
        TextXAlignment=Enum.TextXAlignment.Left
    })
    local clear=panel(top,"Clear",0,0,40,38,nil,nil,true)
    clear.Position=UDim2.new(1,-40,0,0)
    cross(clear,20,19,muted)
    rule(header,0,59)
    body=scroll(window,"Categories")
    local empty=label(body,"Empty","Ничего не найдено",0,12,0,48,14,muted,true,center)
    local groups,active,dropdown={},1,nil
    local function query() return lower(search.Text):match("^%s*(.-)%s*$") end
    local rowH=UIS.TouchEnabled and 44 or 38
    local headH=rowH+8
    for i,name in ipairs({"Combat","Movement","Render","Player","Misc","Client"}) do
        local b=panel(tabs,name,0,0,0,0,accent,10,true)
        local icon,paintIcon=symbol(b,i,12,12,.84)
        local title=label(b,"Caption",name,43,0,-64,44,14,white,true)
        local selectedMark=panel(b,"Stripe",0,0,14,14)
        selectedMark.Position=UDim2.new(1,-24,.5,-7)
        for k=0,1 do
            mark(selectedMark,4+k*5,1,2.5,12,deep,18).BackgroundTransparency=.62
        end
        local g={name=name,tab=b,title=title,icon=icon,paint=paintIcon,sign=selectedMark,rows={}}
        groups[i]=g
        if i%2==1 then
            g.section=label(tabs,"Section",({"ИГРА","ОТОБРАЖЕНИЕ","НАСТРОЙКИ"})[(i+1)/2],19,0,-20,22,10,dim,true)
        end
        click(b,function()
            stopGesture()
            search:ReleaseFocus()
            active,capturing,dropdown=i,false,nil
            search.Text=""
            body.CanvasPosition=Vector2.zero
            refresh()
        end)
    end
    local footer=panel(window,"Footer",0,0,0,44)
    local footerLine=rule(footer,0,0)
    local meter=panel(footer,"Meter",17,16,58,12)
    local ticks={}
    local summary=label(footer,"Count","",85,0,-88,44,12,muted)
    local fold=panel(footer,"Fold",0,0,143,44,nil,nil,true)
    fold.Position=UDim2.new(1,-149,0,0)
    local foldText=label(fold,"Caption","",0,0,-29,44,12,muted,true,right)
    local foldIcon=chevron(fold,-23)
    local anyOpen=false
    click(fold,function()
        local q=query()
        dropdown,capturing=nil,false
        for _,g in ipairs(groups) do
            for _,r in ipairs(g.rows) do
                if r.box.Visible and r.arrow then
                    r.open=not anyOpen
                    r.dismissed=anyOpen and q or nil
                end
            end
        end
        body.CanvasPosition=Vector2.zero
        refresh()
    end)
    themed(function()
        logo.BackgroundColor3=accent
        s1.BackgroundColor3=ink
        s2.BackgroundColor3=accent
        s2.BackgroundTransparency=.35
    end)
    local function reflow()
        local w,h=root.AbsoluteSize.X,root.AbsoluteSize.Y
        local ww=math.max(1,math.min(1000,w-(w<570 and 12 or 32)))
        local hh=math.max(1,math.min(630,h-(h<460 and 16 or 44)))
        window.Position=px(math.floor((w-ww)/2),math.floor((h-hh)/2))
        window.Size=px(ww,hh)
        local slim=ww<530 or (ww>=588 and ww<700 and hh<440)
        local left=slim and 60 or ww<740 and 172 or 184
        local width=ww-left
        local q=query()
        rail.Size=px(left,hh)
        brand.Visible=not slim
        brand.TextSize=left<180 and 14 or 15
        version.Visible=not slim
        logo.Position=px(slim and 12 or 13,12)
        connectionDot.Position=slim and px(42,41) or px(58,37)
        local headings=not slim and hh>=395
        local tabH=math.clamp(math.floor((hh-65)/6),38,44)
        local separation=math.clamp(math.floor((hh-65-tabH*6)/2),0,6)
        local y=0
        for i,g in ipairs(groups) do
            if g.section then
                g.section.Visible=headings
                g.section.Position=px(19,y)
                if headings then y=y+22 elseif i>1 then y=y+separation end
            end
            local selected=i==active and q==""
            g.tab.BackgroundTransparency=selected and 0 or 1
            g.tab.BackgroundColor3=accent
            g.tab.Position=px(8,y)
            g.tab.Size=px(left-16,tabH)
            g.icon.Position=px(12,math.floor((tabH-20)/2))
            g.title.Size=UDim2.new(1,-64,0,tabH)
            g.title.Visible=not slim
            g.title.TextColor3=selected and deep or muted
            g.title.TextSize=left<180 and 13 or 14
            g.paint(selected and deep or dim)
            g.sign.Visible=selected and not slim
            y=y+tabH
        end
        tabs.ScrollBarImageColor3=ink
        tabs.CanvasSize=px(0,y)
        header.Position=px(left,0)
        header.Size=px(width,60)
        local compact=width<372
        local below=hh>=345
        local inline=not below and width>=490
        -- A small portrait screen keeps the title until the search field takes focus.
        local lens=width<285 and not searching and search.Text==""
        local reserve=inline and 366 or width<285 and 68 or compact and 176 or 222
        local sw=lens and 38 or math.min(220,math.max(1,width-reserve))
        top.Size=px(sw,38)
        top.Position=px(width-sw-57,11)
        search.PlaceholderText=lens and "" or sw<182 and "Поиск" or "Поиск модулей"
        clear.Visible=search.Text~=""
        search.Position=px(lens and 0 or 34,0)
        search.Size=UDim2.new(1,lens and 0 or clear.Visible and -72 or -43,1,0)
        slashes.Visible=not compact
        crumb.Visible=width>=285 or lens
        crumb.Position=px(compact and 13 or 46,0)
        crumb.TextSize=compact and 16 or 19
        crumb.Text=q~="" and "Поиск" or groups[active].name
        footer.Visible=below or inline
        footerLine.Visible=below
        footer.Position=inline and px(left+width-sw-209,8) or px(left,hh-44)
        footer.Size=px(inline and 152 or width,44)
        meter.Visible=below and width>=375
        summary.Visible=below
        summary.Position=px(meter.Visible and 86 or 12,0)
        summary.Size=px(math.max(1,width-(meter.Visible and 86 or 12)-142),44)
        body.Position=px(left,60)
        body.Size=px(width,math.max(1,hh-60-(below and 44 or 6)))
        local cols=width>=528 and 2 or 1
        local gap=(width<350 or hh<345) and 10 or 15
        local cw=math.max(1,math.floor((width-gap*(cols+1))/cols))
        local heights={gap,gap}
        local count,on,total,expandable=0,0,0,0
        anyOpen=false
        for i,g in ipairs(groups) do
            local match=q~="" and string.find(lower(g.name),q,1,true)
            for _,r in ipairs(g.rows) do
                if r.enabled then
                    total=total+1
                    if r.enabled() then on=on+1 end
                end
                local main=q~="" and (match or string.find(r.words,q,1,true))
                local sub=q~="" and string.find(r.terms,q,1,true)
                local show=(q=="" and active==i) or main or sub
                r.box.Visible=not not show
                local details=r.open or (sub and not main and r.dismissed~=q) or false
                if r.arrow then
                    r.arrow.Rotation=details and 180 or 0
                    r.rule.Visible=details
                    if show then
                        expandable=expandable+1
                        if details then anyOpen=true end
                    end
                end
                local rh=headH
                for _,v in ipairs(r.options) do
                    v.box.Visible=details and (not v.parent or v.parent==dropdown)
                    if v.box.Visible then
                        v.box.Position=px(6,rh)
                        rh=rh+v.h
                    end
                end
                if details then rh=rh+6 end
                if show then
                    local lane=count%cols+1
                    r.box.Position=px(gap+(lane-1)*(cw+gap),heights[lane])
                    r.box.Size=px(cw,rh)
                    r.icon.Visible=cw>=243
                    r.caption.Position=px(r.icon.Visible and 48 or 12,0)
                    r.caption.Size=UDim2.new(1,-r.caption.Position.X.Offset-(r.enabled and 54 or 20),1,0)
                    r.caption.TextSize=cw<275 and 14 or 15
                    count=count+1
                    heights[lane]=heights[lane]+rh+gap
                end
            end
        end
        for i=1,total do
            if not ticks[i] then ticks[i]=mark(meter,(i-1)*6,0,4,12,edge,0) end
            ticks[i].BackgroundColor3=i<=on and accent or outline
        end
        summary.Text=(width<265 and "" or "Активно  ")..on.." / "..total
        fold.Visible=expandable>0
        foldIcon.Rotation=anyOpen and 180 or 0
        foldText.Text=anyOpen and "Свернуть всё" or "Развернуть всё"
        empty.Visible=count==0
        body.CanvasSize=px(0,math.max(heights[1],heights[2]))
    end
    listen(search:GetPropertyChangedSignal("Text"),function()
        stopGesture()
        dropdown=nil
        body.CanvasPosition=Vector2.zero
        for _,g in ipairs(groups) do
            for _,r in ipairs(g.rows) do r.dismissed=nil end
        end
        reflow()
    end)
    listen(search.Focused,function()
        searching,capturing=true,false
        refresh()
        searchEdge.Color=ink
    end)
    listen(search.FocusLost,function()
        searching=false
        searchEdge.Color=outline
        reflow()
    end)
    click(clear,function() search.Text="" end)
    local current
    local function toggleView(b,get,offset)
        local track=panel(b,"Track",0,0,38,22,deep,11)
        track.Position=UDim2.new(1,offset or -49,.5,-11)
        local knob=panel(track,"Handle",3,3,16,16,white,8)
        local last
        themed(function()
            local on=get()
            local goal=px(on and 19 or 3,3)
            if last~=nil and last~=on and window.Visible then
                tweens:Create(knob,ease,{Position=goal}):Play()
            elseif last==nil or not window.Visible then
                knob.Position=goal
            end
            track.BackgroundColor3=on and accent or rgb(56,56,59)
            knob.BackgroundColor3=on and deep or rgb(183,183,187)
            last=on
        end)
    end
    local function row(group,key,name,get,action,options)
        local g=groups[group]
        local box=panel(body,key,0,0,0,headH,tile,13)
        local border=stroke(box,outline)
        local r={box=box,words=lower(key.." "..name),options={},terms="",enabled=get,open=get~=nil or key=="Theme"}
        current=r
        table.insert(g.rows,r)
        local b=panel(box,"Toggle",0,0,0,headH,nil,nil,true)
        b.Size=UDim2.new(1,options and -42 or 0,0,headH)
        local icon=panel(b,"Badge",11,0,28,28,tint,8)
        icon.Position=UDim2.new(0,11,.5,-14)
        local _,paintIcon=symbol(icon,key,5,5,.75)
        local text=label(b,"Caption",name,48,0,-48,headH,15,white,true)
        text.TextWrapped=true
        r.caption,r.icon=text,icon
        themed(function()
            local on=get and get()
            border.Color=on and base:Lerp(accent,.38) or outline
            icon.BackgroundColor3=on and accent or tile:Lerp(accent,.108)
            paintIcon(on and deep or ink)
        end)
        if get then toggleView(b,get,-42) end
        local function expand()
            local q=query()
            r.open=r.arrow.Rotation==0
            r.dismissed=not r.open and q or nil
            dropdown=nil
        end
        if options then
            local more=panel(box,"Options",0,0,42,headH,nil,nil,true)
            more.Position=UDim2.new(1,-42,0,0)
            r.arrow=chevron(more,-28)
            r.rule=rule(box,12,headH-1)
            click(more,function() capturing=false expand() refresh() end)
        else
            chevron(b,-28,-90)
        end
        click(b,function()
            capturing=false
            if action then action() else expand() end
            if closed then return end
            refresh()
            if action then save() end
        end)
        return r
    end
    local function option(key,title,h,action)
        local r=current
        local b=panel(r.box,key,0,0,0,h,nil,7,action~=nil)
        b.Size=UDim2.new(1,-12,0,h)
        local t=label(b,"Title",title,9,0,-18,h,13,muted)
        table.insert(r.options,{box=b,h=h})
        r.terms=r.terms.." "..lower(title.." "..key)
        if action then
            click(b,function()
                capturing=false
                action()
                refresh()
                save()
            end)
        end
        return b,t
    end
    local function switch(key,title,get,set)
        local b,t=option(key,title,rowH,set)
        t.Size=UDim2.new(1,-61,1,0)
        t.TextWrapped=true
        toggleView(b,get,-48)
    end
    local function setting(key,title,opts)
        local b,t=option(key,title,rowH+4,function()
            if dropdown==key then dropdown=nil else dropdown=key end
        end)
        t.Size=UDim2.new(.54,-10,1,0)
        t.TextWrapped=true
        local pill=panel(b,"Choice",0,0,0,34,control,8)
        pill.Size=UDim2.new(.46,-9,0,34)
        pill.Position=UDim2.new(.54,0,.5,-17)
        local border=stroke(pill,outline)
        local value=label(pill,"Value","",4,0,-24,34,12,white,false,center)
        value.TextWrapped=true
        local arrow=chevron(pill,-20)
        themed(function()
            value.Text=opts[c[key]]
            arrow.Rotation=dropdown==key and 180 or 0
            border.Color=dropdown==key and accent or outline
        end)
        for i,name in ipairs(opts) do
            local pick,caption=option(key..i,name,rowH,function()
                c[key]=i
                dropdown=nil
            end)
            current.options[#current.options].parent=key
            pick.BackgroundTransparency=.18
            local check=panel(pick,"Check",0,0,14,12)
            check.Position=UDim2.new(1,-28,.5,-6)
            local tail=mark(check,0,7,6,2,accent,45)
            local stem=mark(check,3,5,12,2,accent,-45)
            themed(function()
                check.Visible=c[key]==i
                tail.BackgroundColor3=accent
                stem.BackgroundColor3=accent
                caption.TextColor3=c[key]==i and ink or muted
                pick.BackgroundColor3=c[key]==i and tint or deep
            end)
        end
    end
    local function slider(key,title,min,max,step,suffix)
        local b,t=option(key,title,66)
        t.Size=UDim2.new(1,-90,0,36)
        t.TextWrapped=true
        local chip=panel(b,"Readout",0,6,72,24,deep,7)
        chip.Position=UDim2.new(1,-81,0,6)
        local value=label(chip,"Value","",0,0,0,24,12,ink,true,center)
        local area=panel(b,"Adjust",16,29,0,36,nil,nil,true)
        area.Size=UDim2.new(1,-32,0,36)
        local line=panel(area,"Track",0,16,0,4,outline,2)
        line.Size=UDim2.new(1,0,0,4)
        local fill=panel(line,"Fill",0,0,0,4,accent,2)
        local knob=panel(line,"Knob",0,0,14,14,accent,7)
        local halo=stroke(knob,accent)
        halo.Thickness=3
        halo.Transparency=.84
        panel(knob,"Core",5,5,4,4,deep,2)
        local function update()
            local k=(c[key]-min)/(max-min)
            fill.Size=UDim2.new(k,0,1,0)
            knob.Position=UDim2.new(k,-7,0,-5)
            fill.BackgroundColor3=accent
            knob.BackgroundColor3=accent
            halo.Color=accent
            value.TextColor3=ink
            value.Text=string.format(step<1 and "%.1f" or "%.0f",c[key])..suffix
        end
        local function move(x)
            local w=area.AbsoluteSize.X
            if w<=0 then return end
            local k=math.clamp((x-area.AbsolutePosition.X)/w,0,1)
            local n=math.clamp(min+math.floor(k*(max-min)/step+.5)*step,min,max)
            if c[key]~=n then c[key]=n update() end
        end
        listen(area.InputBegan,function(input)
            local mouse=input.UserInputType==inputType.MouseButton1
            if closed or gesture or not menuOpen or not focused or not b.Visible then return end
            if not mouse and input.UserInputType~=inputType.Touch then return end
            gesture={input=input,mouse=mouse,slide=move}
            body.ScrollingEnabled=false
            move(input.Position.X)
        end)
        table.insert(paint,update)
    end
    local pins={}
    local function feature(page,k,title,icon,visible)
        local function get() return c[k] end
        local function flip()
            c[k]=not c[k]
            if k=="phase" or k=="fly" then holdOwner=nil plan=nil end
            if k=="aura" or k=="strafe" or k=="phase" then candidate=nil plan=nil end
            ext.hide()
            ext.hudItem=nil
            refresh()
        end
        row(page,k,title,get,flip,true)
        table.insert(pins,{key=k,title=title,icon=icon,visible=visible,size=2,get=get,act=flip})
    end
    feature(1,"aura","KillAura","KA",true)
    switch("walls","Удары через блоки",function() return c.walls end,function() c.walls=not c.walls end)
    setting("mode","Режим удара",{"По КД","Криты","Сплеш"})
    do
        local info,tip=option("Profile","Крит — на падении без спринта.\nСплеш — меч, шаг или стоп.",68)
        local note=panel(info,"Note",5,5,0,58,side,9)
        note.Size=UDim2.new(1,-10,1,-10)
        local ring=stroke(panel(note,"Hint",10,21,15,15,nil,8),ink)
        local sign=label(note,"Info","i",10,21,0,15,11,ink,true,center)
        sign.Size=px(15,15)
        tip.Size=UDim2.new(1,-49,1,0)
        tip.Position=px(38,0)
        tip.TextSize=12
        tip.TextWrapped=true
        tip.ZIndex=2
        themed(function()
            ring.Color=ink
            sign.TextColor3=ink
        end)
    end
    feature(2,"run","Speed","SP",true)
    slider("rate","Скорость",1,60,.5," BPS")
    feature(3,"esp","TargetESP","ESP",true)
    setting("style","Текстура",{"Углы","Вихрь","Звезда","Снежинка","Цепь","Кольцо"})
    setting("speed","Скорость",{"0.6","1.4","2.6","4"})
    setting("arc","Размах",{"45°","100°","180°","360°"})
    setting("size","Размер",{"65%","100%","135%","170%"})
    setting("thick","Толщина",{"Тонкая","Средняя","Толстая"})
    setting("color","Цвет ESP",{"Мята","Сирень","Коралл","Белый"})
    setting("fade","Прозрачность",{"0%","20%","40%","60%"})

    feature(4,"targetHud","Target HUD","TH",false)
    setting("hudColor","Кольцо HP",{"Тема","По HP"})
    setting("hudDigits","Числа HP",{"Целые","Десятые"})
    feature(5,"hud","HUD","HUD",false)
    switch("Compact","Компактный HUD",function() return c.compact end,function() c.compact=not c.compact end)
    feature(4,"players","Player ESP","PE",false)
    setting("box","Рамка игроков",{"Уголки","Полная","Выкл."})
    setting("limit","Дальность ESP",{"32 бл.","64 бл.","128 бл.","256 бл.","512 бл."})
    for _,opt in ipairs({{"names","Ники"},{"bars","Здоровье"},{"distance","Дистанция"}}) do
        local k=opt[1]
        switch(k,opt[2],function() return c[k] end,function() c[k]=not c[k] end)
    end
    feature(2,"phase","Phase","PH",false)
    slider("phaseRate","Сквозь блоки",1,20,.5," BPS")
    slider("dropRate","Вниз при приседе",1,20,.5," BPS")
    feature(1,"strafe","Target Strafe","TS",false)
    slider("radius","Радиус",0,3,.1," бл.")
    slider("orbitRate","Скорость обхода",1,30,.5," BPS")
    setting("direction","Направление",{"По часовой","Против"})
    feature(2,"fly","Fly","FL",false)
    slider("flyRate","Скорость Fly",1,60,.5," BPS")
    slider("lift","Подъём и спуск",1,30,.5," BPS")
    feature(3,"noRender","NoRender","NR",false)
    for _,item in ipairs({{"fire","Скрыть огонь"},{"pop","Скрыть тотем"},{"block","Скрыть блок на экране"},{"camera","F5 сквозь блоки"}}) do
        local key=item[1]
        switch(key,item[2],function() return c[key] end,function() c[key]=not c[key] end)
    end
    row(5,"EditLayout","Расстановка HUD",nil,function() editLayout(true) end)
    row(5,"ResetLayout","Сброс позиций",nil,function()
        for _,v in ipairs(widgets) do v.x,v.y=nil,nil end
        for _,p in ipairs(pins) do p.size=2 end
        menu.percent=75
    end)
    row(6,"Theme","Тема меню",nil,nil,true)
    local colors=option("Palette","",52)
    current.terms=" цвет меню тема палитра"
    for i,color in ipairs(palette) do
        local pick=panel(colors,"Color"..i,0,0,0,52,nil,nil,true)
        pick.Position=UDim2.fromScale((i-1)/#palette,0)
        pick.Size=UDim2.fromScale(1/#palette,1)
        local swatch=panel(pick,"Swatch",0,0,18,18,color,9)
        swatch.Position=UDim2.new(.5,-9,.5,-9)
        local rim=panel(pick,"Selected",0,0,26,26,nil,13)
        rim.Position=UDim2.new(.5,-13,.5,-13)
        stroke(rim,color).Thickness=1.6
        themed(function() rim.Visible=i==paletteIndex end)
        click(pick,function() paletteIndex=i refresh() save() end)
    end
    setting("shade","Затемнение",{"18%","36%","55%","75%"})
    row(6,"Touch","Кнопки на экране",nil,nil,true)
    for _,p in ipairs(pins) do
        switch("Pin"..p.key,p.title,function() return p.visible end,function() p.visible=not p.visible end)
    end
    row(6,"Keybinds","Горячие клавиши",nil,nil,true)
    local _,hint=option("Help","Клавиша или M3 · Esc отменяет, Backspace снимает",58)
    hint.TextWrapped=true
    for _,p in ipairs(pins) do
        local b,t=option(p.key.."Bind",p.title,rowH)
        t.Size=UDim2.new(.6,-8,1,0)
        local hit=panel(b,"Bind",0,0,0,0,nil,nil,true)
        hit.Size=UDim2.fromScale(1,1)
        local key=label(b,"Key","",0,0,-8,rowH,11,ink,true,right)
        key.Position=UDim2.fromScale(.6,0)
        key.Size=UDim2.new(.4,-8,1,0)
        click(hit,function()
            capturing=capturing~=p and p or false
            refresh()
        end)
        themed(function()
            key.TextColor3=ink
            key.Text=capturing==p and "..." or (p.keybind==inputType.MouseButton3 and "M3" or (p.keybind and p.keybind.Name or "—"))
        end)
    end
    row(6,"Unload","Выгрузить",nil,function() cleanup() screen:Destroy() end)
    local function toggle() pins[1].act() end
    local function floating(name,w,h,dx,dy,action)
        local b=panel(tray,name,0,0,w,h,base,11,true)
        b.Selectable=false
        local layer=name=="MenuButton" and 3 or 1
        b.ZIndex=layer
        local v={box=b,layer=layer,w=w,h=h,dx=dx,dy=dy,action=action,scale=make("UIScale",b,"Zoom",{Scale=1})}
        v.border=stroke(b)
        table.insert(widgets,v)
        listen(b.InputBegan,function(input)
            local mouse=input.UserInputType==inputType.MouseButton1
            if not mouse and input.UserInputType~=inputType.Touch then return end
            if closed or not focused or not tray.Visible or not b.Visible then return end
            if gesture then
                if gesture.widget==v and menu.beginPinch then menu.beginPinch(input) end
                return
            end
            gesture={input=input,mouse=mouse,widget=v,origin=input.Position,
                x=b.Position.X.Offset,y=b.Position.Y.Offset,moved=false}
            if editing then b.ZIndex=5 end
        end)
        return v
    end
    local launcher=floating("MenuButton",44,44,0,0,function() openMenu(true) end)
    monogram(launcher.box,8,8,28)
    themed(function()
        launcher.box.BackgroundColor3=accent
        launcher.border.Color=ink
    end)
    local hud=floating("AuraHUD",214,55,52,0,function() toggle() ui.sync() save("KillAura") end)
    local dot=mark(hud.box,12,15,7,7,muted)
    local headline=label(hud.box,"State","KillAura 360°",26,7,-75,22,13,white,true)
    local stateTag=label(hud.box,"Status","OFF",0,7,-12,22,11,muted,true,right)
    local detail=label(hud.box,"Detail","",12,27,-22,21,11,muted)
    local warning=label(hud.box,"Vitals","",12,46,-22,19,11,rgb(255,183,123),true)
        for i,p in ipairs(pins) do
        local v
            local slot=i-1
            v=floating("Touch_"..p.key,48,48,slot%5*58,78+math.floor(slot/5)*62,function()
                p.act()
                refresh()
                save(p.key)
            end)
        p.widget=v
        v.pin=p
        p.text=
            label(v.box,"Icon",p.icon,0,0,0,48,13,white,true,center)
    end
    local function drawPins()
        for _,p in ipairs(pins) do
            local v=p.widget
            v.box.Visible=p.visible
            local on=p.get()
            v.box.BackgroundColor3=on and tint or base
            v.border.Color=(editing or on) and accent or edge
            p.text.TextColor3=on and ink or white
            p.text.Text=p.icon..(on and " •" or "")
        end
    end


    local targetPanel=floating("TargetHUD",260,78,0,0)
    targetPanel.box.Visible=false
    do
        local box=targetPanel.box
        local face=panel(box,"Portrait",10,12,54,54,deep,9)
        local initial=label(face,"Initial","?",0,0,0,54,20,muted,true,center)
        local function picture(parent,key,x,y,s)
            return make("ImageLabel",parent,key,{BackgroundTransparency=1,BorderSizePixel=0,
                Position=px(x,y),Size=px(s,s),Image="",ResampleMode=Enum.ResamplerMode.Pixelated})
        end
        local front=picture(face,"Face",3,3,48)
        local hat=picture(face,"Hat",1,1,52)
        hat.ZIndex=2
        local name=label(box,"Nickname","",75,10,-144,21,15,white,true)
        local bonus=label(box,"Absorption","",75,31,-144,13,10,rgb(255,206,110),true)
        local hands={}
        for i,side in ipairs({"Л","П"}) do
            local slot=panel(box,"Hand"..i,75+(i-1)*57,43,53,28,deep,6)
            label(slot,"Side",side,5,0,-31,28,11,muted,true)
            local icon=picture(slot,"Item",24,2,24)
            local txt=label(slot,"ItemName","—",17,0,-19,28,10,white,true,center)
            hands[i]={icon=icon,txt=txt}
        end
        local dial=panel(box,"Health",193,10,58,58,deep,29)
        local arcs={}
        for i=1,60 do
            local t=(i-.5)*math.pi/30
            local part=panel(dial,"Arc"..i,0,0,3.3,4,edge,1)
            part.AnchorPoint=Vector2.new(.5,.5)
            part.Position=px(29+26*math.sin(t),29-26*math.cos(t))
            part.Rotation=math.deg(t)
            arcs[i]=part
        end
        local hp=label(dial,"Number","—",0,11,0,23,15,white,true,center)
        local units=label(dial,"Unit","HP",0,32,0,14,9,muted,true,center)
        local lastSkin,lastOwner,elapsed,ratio,goal,haveHp=nil,nil,1,0,0,false

        local function setPortrait(p)
            if lastSkin==p.UserId then return end
            lastSkin=p.UserId
            front.Image="rbxthumb://type=AvatarHeadShot&id="..p.UserId.."&w=150&h=150"
        end
        local function setHand(slot,item)
            local key=item and item.id
            if slot.id==key then return end
            slot.id=key
            local data=E and E.idinfo and E.idinfo[key]
            local text=key and key~=0 and tostring(key) or "—"
            if data and E.TooltipItemName then
                local ok,value=pcall(E.TooltipItemName,key,data)
                if ok and type(value)=="string" then text=value:gsub("&%w","") end
            end
            slot.txt.Text=text
            slot.txt.TextScaled=true
        end
        local function paintPanel(dt)
            local t=ext.hudItem
            local preview=editing
            if not preview and (not ext.cfg.targetHud or menuOpen or not t or
                os.clock()>ext.hudUntil or t.char~=t.player.Character or not enemy(t.player)) then
                box.Visible=false
                lastOwner=nil
                return
            end
            local p=preview and me or t.player
            local char=p.Character
            if not char then box.Visible=false return end
            local bot=false
            local changed=lastOwner~=char
            box.Visible=true
            elapsed=elapsed+dt
            if changed or elapsed>=.1 then
                elapsed=0
                if changed then
                    lastOwner,lastSkin=char,nil
                    name.Text=bot and tostring(char:GetAttribute("Label") or "Dummy") or p.Name
                    initial.Text=name.Text~="" and utf8.char(utf8.codepoint(name.Text,1)):upper() or "?"
                end
                setPortrait(p,char,bot)

                local ent=preview and {Health=20} or t.entity
                local cur,cap=ent.Health,ent.MaxHealth
                if not finite(cap) or cap<=0 then cap=20 end -- ClientScript 43328,48769 default
                haveHp=finite(cur)
                cur=haveHp and math.max(0,cur) or 0
                goal=math.clamp(cur/cap,0,1)
                if changed then ratio=goal end
                hp.Text=not haveHp and "—" or (ext.cfg.hudDigits==2 and string.format("%.1f",cur) or tostring(math.ceil(cur)))
                hp.TextSize=#hp.Text>4 and 12 or 15

                local absorb=ent.Absorption
                bonus.Text=finite(absorb) and absorb>0 and ("+"..math.ceil(absorb).." HP") or ""
                setHand(hands[1],ent.SelectedOffhand)
                setHand(hands[2],ent.SelectedItem)
            end
            ratio=ratio+(goal-ratio)*(1-math.exp(-15*dt))
            local color=ext.cfg.hudColor==1 and ink or (ratio<.25 and rgb(255,99,121) or
                ratio<.5 and rgb(255,190,92) or rgb(93,229,174))
            local filled=math.round(ratio*60)
            if haveHp and goal>0 then filled=math.max(1,filled) end
            if targetPanel.count~=filled or targetPanel.color~=color then
                targetPanel.count,targetPanel.color=filled,color
                for i,a in ipairs(arcs) do a.BackgroundColor3=i<=filled and color or edge end
                units.TextColor3=color
            end
        end
        local warned=false
        listen(Run.RenderStepped,function(dt)
            if closed then return end
            local ok,err=pcall(paintPanel,dt)
            if not ok then
                box.Visible=false
                if not warned then warned=true warn("[Monday] Target HUD",err) end
            end
        end)
    end

    local done=panel(root,"Done",0,0,280,38,base,9,true)
    done.AnchorPoint=Vector2.new(.5,1)
    done.Position=UDim2.new(.5,0,1,-8)
    done.ZIndex=2
    done.Visible=false
    local doneText=label(done,"Title","",0,0,0,38,13,ink,true,center)
    function menu.editStatus()
        doneText.Text="Два пальца — масштаб   ·   Готово"
    end
    menu.editStatus()
    local doneBorder=stroke(done)
    themed(function()
        doneBorder.Color=base:Lerp(accent,.48)
        doneText.TextColor3=ink
    end)
    click(done,function() if not gesture then editLayout(false) end end)
    place=function(v,x,y)
        local w,h=root.AbsoluteSize.X,root.AbsoluteSize.Y
        if w<=0 or h<=0 then return end
        local k=menu.baseScale()
        if v.pin then k=k*({.8,1,1.25,1.5})[v.pin.size] end
        if v==targetPanel then k=math.min(k*menu.percent/100,menu.maxScale()) end
        v.scale.Scale=k
        local dx,dy=math.max(0,w-16-v.w*k),math.max(0,h-16-(v==hud and 71 or v.h)*k)
        if x and editing then
            v.x=math.clamp((x-8)/math.max(1,dx),0,1)
            v.y=math.clamp((y-8)/math.max(1,dy),0,1)
        end
        local left=v.x and v.x*dx or (onLeft and v.dx*k or dx-v.dx*k)
        local topY=v.y and v.y*dy or v.dy*k
        if v==targetPanel and not v.x then left,topY=dx*.5,dy*.79 end
        v.box.Position=px(math.round(8+math.clamp(left,0,dx)),math.round(8+math.clamp(topY,0,dy)))
    end
    layout=function()
        if closed then return end
        local w,h=root.AbsoluteSize.X,root.AbsoluteSize.Y
        if w<20 or h<20 then return end
        reflow()
        for _,v in ipairs(widgets) do place(v) end
    end
    function menu.beginPinch(input)
        local g=gesture
        if not editing or not g or g.mouse or g.widget~=targetPanel or g.other
            or input==g.input or input.UserInputType~=inputType.Touch then return end
        local a,b=g.input.Position,input.Position
        local dx,dy=a.X-b.X,a.Y-b.Y
        local span=math.sqrt(dx*dx+dy*dy)
        local k=targetPanel.scale.Scale
        if span>math.max(220,targetPanel.w*k+72) then return end
        g.other=input
        g.moved=true
        g.span=math.max(8,span)
        g.mx,g.my=(a.X+b.X)*.5,(a.Y+b.Y)*.5
        g.cx=targetPanel.box.Position.X.Offset+targetPanel.w*k*.5
        g.cy=targetPanel.box.Position.Y.Offset+targetPanel.h*k*.5
        local baseK=menu.baseScale()
        g.startPct=k/baseK*100
        doneText.Text="Target HUD   "..math.round(g.startPct).."%   ·   Готово"
    end
    function menu.pinch(g)
        local a,b=g.input.Position,g.other.Position
        local dx,dy=a.X-b.X,a.Y-b.Y
        local span=math.sqrt(dx*dx+dy*dy)
        local maxPct=math.min(160,math.floor(menu.maxScale()/menu.baseScale()*100))
        local percent=math.clamp(math.round(g.startPct*span/g.span),50,math.max(50,maxPct))
        local k=menu.baseScale()*percent/100
        local x=g.cx+(a.X+b.X)*.5-g.mx-targetPanel.w*k*.5
        local y=g.cy+(a.Y+b.Y)*.5-g.my-targetPanel.h*k*.5
        menu.percent=percent
        place(targetPanel,x,y)
        doneText.Text="Target HUD   "..percent.."%   ·   Готово"
    end
    function menu.endPinch(g,input,cancelled)
        if cancelled then stopGesture() return end
        local keep=input==g.input and g.other or g.input
        g.input,g.other=keep,nil
        g.origin=keep.Position
        g.x,g.y=targetPanel.box.Position.X.Offset,targetPanel.box.Position.Y.Offset
        g.moved=true
    end
    local function track(input,g)
        if g.slide then
            g.slide(input.Position.X)
            return
        end
        local x=input.Position.X-g.origin.X
        local y=input.Position.Y-g.origin.Y
        local threshold=g.mouse and 5 or 9
        if not g.moved and x*x+y*y<threshold*threshold then return end
        g.moved=true
        if editing then place(g.widget,g.x+x,g.y+y) end
    end
    listen(UIS.InputChanged,function(input)
        local g=gesture
        if g and g.other then
            if input==g.input or input==g.other then menu.pinch(g) end
            return
        end
        if g and ((not g.mouse and input==g.input) or (g.mouse and input.UserInputType==inputType.MouseMovement)) then
            track(input,g)
        end
    end)
    local function bindingOf(input)
        if input.UserInputType==inputType.MouseButton3 then return inputType.MouseButton3 end
        if input.UserInputType==inputType.Keyboard and input.KeyCode~=Enum.KeyCode.Unknown then return input.KeyCode end
    end
    listen(UIS.InputEnded,function(input)
        local g=gesture
        if g and g.other then
            if input==g.input or input==g.other then
                menu.endPinch(g,input,input.UserInputState==Enum.UserInputState.Cancel)
            end
            return
        end
        if not g or (input~=g.input and not (g.mouse and input.UserInputType==inputType.MouseButton1)) then return end
        local cancelled=input.UserInputState==Enum.UserInputState.Cancel
        -- A mouse button can keep the original press coordinates on release.
        if not cancelled and not (g.mouse and (g.moved or g.slide)) then track(input,g) end
        stopGesture()
        if cancelled or not focused or closed or g.moved or not g.widget then return end
        local v=g.widget
        if editing then
            if v==launcher then editLayout(false)
            elseif v.pin then
                v.pin.size=v.pin.size%4+1
                place(v)
                save()
            end
        elseif not menuOpen and v.action and v.box.Visible then
            v.action()
        end
    end)

    local path=id.."_"..me.UserId..".json"
    local function restore()
        local data=http:JSONDecode(readfile(path))
        -- Older palettes have different slot numbers. Keep the saved legacy theme intact.
        if finite(data.sidebarAccent) and palette[data.sidebarAccent] then
            paletteIndex=data.sidebarAccent
        end
        for _,p in ipairs(pins) do
            local d=data.pins[p.key]
            if d then
                p.visible=d.visible==true
                p.size=math.clamp(math.floor(d.size),1,4)
                if d.key then p.keybind=d.key=="MouseButton3" and inputType.MouseButton3 or Enum.KeyCode[d.key] end
            end
        end
        for _,v in ipairs(widgets) do
            local pos=data.pos[v.box.Name]
            if pos and finite(pos[1]) and finite(pos[2]) then v.x,v.y=math.clamp(pos[1],0,1),math.clamp(pos[2],0,1) end
        end
        menu.percent=math.clamp(data.percent,50,160)
        for k,limit in pairs({direction=2,box=3,limit=5,theme=5,shade=4,style=6,color=4,arc=4,speed=4,fade=4,thick=3,size=4,mode=3,hudColor=2,hudDigits=2}) do
            local x=data.options[k]
            if finite(x) then c[k]=math.clamp(math.floor(x),1,limit) end
        end
        for key,r in pairs({flyRate={1,60},lift={1,30},radius={0,3},orbitRate={1,30},phaseRate={1,20},dropRate={1,20}}) do
            local x=data.options[key]
            if finite(x) then c[key]=math.clamp(x,r[1],r[2]) end
        end
        if finite(data.options.rate) then c.rate=math.clamp(data.options.rate,1,60) end
        for _,k in ipairs({"fire","pop","block","camera","walls","noRender","compact","hud","esp","targetHud","players","names","bars","distance"}) do
            if type(data.options[k])=="boolean" then c[k]=data.options[k] end
        end
    end
    pcall(restore)
    save=function()
        if type(writefile)~="function" then return end
        local data={pins={},pos={},percent=menu.percent,options=c,sidebarAccent=paletteIndex}
        for _,p in ipairs(pins) do data.pins[p.key]={visible=p.visible,size=p.size,key=p.keybind and p.keybind.Name} end
        for _,v in ipairs(widgets) do if v.x then data.pos[v.box.Name]={v.x,v.y} end end
        pcall(function() writefile(path,http:JSONEncode(data)) end)
    end
    refresh=function()
        accent=palette[paletteIndex]
        ink=accent:Lerp(white,.075)
        tint=base:Lerp(accent,.115)
        shade.BackgroundTransparency=({.82,.64,.45,.25})[c.shade]
        body.ScrollBarImageColor3=ink
        for _,f in ipairs(paint) do f() end
        dot.BackgroundColor3=c.aura and ink or muted
        stateTag.Text=c.aura and "ON" or "OFF"
        stateTag.TextColor3=dot.BackgroundColor3
        hud.box.Visible=c.hud or editing
        hud.box.Size=px(214,c.compact and 36 or 55)
        detail.Visible=not c.compact
        done.Visible=editing
        tray.Visible=not menuOpen
        shade.Visible=menuOpen
        window.Visible=menuOpen
        drawPins()
        layout()
    end
    ui.sync=refresh
    openMenu=function(want)
        stopGesture()
        search:ReleaseFocus()
        menuOpen,editing,capturing=want,false,false
        refresh()
    end
    editLayout=function(yes)
        openMenu(not yes)
        editing=yes
        refresh()
        save()
    end
    click(close,function() openMenu(false) end)
    click(shade,function() openMenu(false) end)
    listen(root:GetPropertyChangedSignal("AbsoluteSize"),layout)
    listen(UIS.WindowFocusReleased,function() focused=false stopGesture() end)
    listen(UIS.WindowFocused,function() focused=true end)
    listen(UIS.InputBegan,function(input,processed)
        if gesture and editing then menu.beginPinch(input) end
        local key=bindingOf(input)
        if not key or UIS:GetFocusedTextBox() then return end
        if capturing then
            if key~=Enum.KeyCode.Escape and key~=Enum.KeyCode.M and key~=Enum.KeyCode.RightShift then
                for _,p in ipairs(pins) do if p.keybind==key then p.keybind=nil end end
                capturing.keybind=key
                if key==Enum.KeyCode.Backspace then capturing.keybind=nil end
                save()
            end
            capturing=false refresh() return
        end
        if processed then return end
        if key==Enum.KeyCode.M or key==Enum.KeyCode.RightShift then openMenu(not menuOpen) return end
        if not paused() then
            for _,p in ipairs(pins) do if p.keybind==key then p.act() save() end end
        end
    end)
    local clock=0
    listen(Run.Heartbeat,function(dt)
        clock=clock+dt
        if clock<.12 then return end
        clock=0
        local text=status
        if status=="Готово" then
            text=string.format("%s  ·  %d%%  ·  %s",({"КД","Крит","Сплеш"})[c.mode],math.floor(charge*100),c.fly and "Fly "..c.flyRate or c.run and c.rate.." BPS" or "Speed OFF")
            if c.aura and seen==0 then text="Ожидаю CombatPick" end
        end
        detail.Text=text
        version.Text=status
        connectionDot.BackgroundColor3=status=="Готово" and accent or rgb(253,153,82)
    end)
    refresh()
end
mountMenu()
task.spawn(function()
    local ok,err=pcall(connect)
    if not ok then
        for i=#undo,1,-1 do pcall(undo[i]) end
        status=type(getsenv)=="function" and "Нет API" or "Нет getsenv"
        warn("[Monday]",err)
    end
end)
