-- oxy.ui mobile compact — complete, returns OxyUI
local OxyUI = {}
OxyUI.__index = OxyUI
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local MOB = UIS.TouchEnabled and not UIS.MouseEnabled

local function mk(c,p)
    local i = Instance.new(c)
    for k,v in p or {} do if k~="Parent" then i[k]=v end end
    if p and p.Parent then i.Parent=p.Parent end
    return i
end
local function tw(i,p,t) TS:Create(i,TweenInfo.new(t or 0.15),p):Play() end
local function tx(inp) return inp.UserInputType==Enum.UserInputType.Touch or inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.MouseMovement end

local C = {
    bg=Color3.fromRGB(18,18,22), pn=Color3.fromRGB(24,24,30),
    pns=Color3.fromRGB(30,30,38), pnh=Color3.fromRGB(38,38,48),
    ac=Color3.fromRGB(140,120,255), acs=Color3.fromRGB(90,78,180),
    tx=Color3.fromRGB(235,235,245), txd=Color3.fromRGB(150,150,165),
    txm=Color3.fromRGB(110,110,125), st=Color3.fromRGB(44,44,54),
    sts=Color3.fromRGB(34,34,42),
}
local F=Enum.Font.GothamMedium
local FB=Enum.Font.GothamBold

local function defSize()
    if MOB then
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(720,1280)
        return UDim2.fromOffset(math.clamp(math.floor(vp.X*0.9),300,520), math.clamp(math.floor(vp.Y*0.78),360,640))
    end
    return UDim2.fromOffset(560,380)
end

function OxyUI.new(o)
    o = o or {}
    local s = setmetatable({}, OxyUI)
    s.tabs = {}; s.tabBtns = {}; s.active = nil; s.conns = {}; s.open = true
    s.mob = MOB; s.tabsOpen = false; s.tabW = MOB and 82 or 150
    s.size = o.Size or defSize()

    s.gui = mk("ScreenGui",{Name="oxy_ui",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=100,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,Parent=PG})

    s.root = mk("Frame",{Name="root",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=s.size,BackgroundColor3=C.bg,BorderSizePixel=0,ClipsDescendants=true,Active=true,Parent=s.gui})
    mk("UICorner",{CornerRadius=UDim.new(0,12),Parent=s.root})
    mk("UIStroke",{Color=C.st,Thickness=1,Parent=s.root})

    local topH = MOB and 48 or 42
    s.topbar = mk("Frame",{Name="topbar",Size=UDim2.new(1,0,0,topH),BackgroundTransparency=1,Active=true,Parent=s.root})

    if MOB then
        s.burger = mk("TextButton",{Name="burger",Size=UDim2.new(0,32,0,32),Position=UDim2.new(0,8,0.5,-16),BackgroundColor3=C.pns,Text="☰",TextColor3=C.tx,Font=FB,TextSize=16,AutoButtonColor=false,Parent=s.topbar})
        mk("UICorner",{CornerRadius=UDim.new(0,8),Parent=s.burger})
        s.burger.MouseButton1Click:Connect(function() s:_togMobile() end)
    end

    local titleX = MOB and 48 or 14
    mk("TextLabel",{Size=UDim2.new(1,-(titleX+110),1,0),Position=UDim2.new(0,titleX+12,0,0),BackgroundTransparency=1,Font=FB,Text=o.Title or "oxy",TextColor3=C.tx,TextSize=MOB and 14 or 15,TextXAlignment=Enum.TextXAlignment.Left,Parent=s.topbar})

    s.closeBtn = mk("TextButton",{Size=UDim2.new(0,24,0,24),Position=UDim2.new(1,-32,0.5,-12),BackgroundColor3=C.pns,Text="×",TextColor3=C.txd,Font=FB,TextSize=16,AutoButtonColor=false,Parent=s.topbar})
    mk("UICorner",{CornerRadius=UDim.new(0,8),Parent=s.closeBtn})
    s.minBtn = mk("TextButton",{Size=UDim2.new(0,24,0,24),Position=UDim2.new(1,-60,0.5,-12),BackgroundColor3=C.pns,Text="−",TextColor3=C.txd,Font=FB,TextSize=16,AutoButtonColor=false,Parent=s.topbar})
    mk("UICorner",{CornerRadius=UDim.new(0,8),Parent=s.minBtn})

    s.tabList = mk("Frame",{Name="tabList",Size=UDim2.new(0,s.tabW,1,-topH),Position=UDim2.new(0,0,0,topH),BackgroundTransparency=1,ClipsDescendants=true,Parent=s.root})
    mk("UIListLayout",{Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder,HorizontalAlignment=Enum.HorizontalAlignment.Center,Parent=s.tabList})

    s.divider = mk("Frame",{Size=UDim2.new(0,1,1,-(topH+18)),Position=UDim2.new(0,s.tabW,0,topH+6),BackgroundColor3=C.sts,BorderSizePixel=0,Parent=s.root})

    s.content = mk("ScrollingFrame",{Name="content",Size=UDim2.new(1,-(s.tabW+16),1,-(topH+16)),Position=UDim2.new(0,s.tabW+8,0,topH+6),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollBarImageColor3=C.st,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,ScrollingEnabled=true,Parent=s.root})
    mk("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder,Parent=s.content})
    mk("UIPadding",{PaddingTop=UDim.new(0,4),PaddingBottom=UDim.new(0,8),PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4),Parent=s.content})

    if MOB then
        s.tabList.Visible=false; s.divider.Visible=false
        s.content.Position=UDim2.new(0,8,0,topH+6)
        s.content.Size=UDim2.new(1,-16,1,-(topH+16))
    end

    -- drag
    local dragging,dragInput,dragStart,startPos
    s.topbar.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
            dragging=true; dragInput=i; dragStart=i.Position; startPos=s.root.Position
        end
    end)
    s.topbar.InputChanged:Connect(function(i)
        if not dragging then return end
        if i~=dragInput and i.UserInputType~=Enum.UserInputType.MouseMovement and i.UserInputType~=Enum.UserInputType.Touch then return end
        local d=i.Position-dragStart
        s.root.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
    end)
    local ce = UIS.InputEnded:Connect(function(i) if i==dragInput then dragging=false end end)
    table.insert(s.conns,ce)

    s.minBtn.MouseButton1Click:Connect(function() s:_togMin() end)
    s.closeBtn.MouseButton1Click:Connect(function() s:Destroy() end)
    return s
end

function OxyUI:_togMobile()
    if not self.mob then return end
    self.tabsOpen = not self.tabsOpen
    local topH = self.topbar.AbsoluteSize.Y
    if self.tabsOpen then
        if not self.overlay then
            self.overlay = mk("TextButton",{Size=UDim2.new(1,0,1,-topH),Position=UDim2.new(0,0,0,topH),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.45,Text="",AutoButtonColor=false,ZIndex=4,Parent=self.root})
            self.overlay.MouseButton1Click:Connect(function() if self.tabsOpen then self:_togMobile() end end)
        end
        self.tabList.Visible=true; self.tabList.ZIndex=5
        self.tabList.Position=UDim2.new(0,-self.tabW,0,topH)
        tw(self.tabList,{Position=UDim2.new(0,0,0,topH)},0.18)
    else
        tw(self.tabList,{Position=UDim2.new(0,-self.tabW,0,topH)},0.18)
        task.delay(0.2,function() if not self.tabsOpen then self.tabList.Visible=false end end)
        if self.overlay then self.overlay:Destroy(); self.overlay=nil end
    end
end

function OxyUI:_setActive(name)
    for n,b in self.tabBtns do
        local on = n==name
        tw(b,{BackgroundColor3=on and C.pns or C.pn,TextColor3=on and C.tx or C.txd},0.14)
    end
    for n,c in self.tabs do c.Visible = n==name end
    self.active = name
    if self.mob and self.tabsOpen then self:_togMobile() end
end

function OxyUI:_togMin()
    self.minimized = not self.minimized
    local sz = self.root.AbsoluteSize
    if self.minimized then
        self.prevSize = self.size
        tw(self.root,{Size=UDim2.fromOffset(sz.X, self.topbar.AbsoluteSize.Y)},0.18)
        self.tabList.Visible=false; self.content.Visible=false; self.divider.Visible=false
    else
        tw(self.root,{Size=self.prevSize or defSize()},0.18)
        self.tabList.Visible=not self.mob
        self.content.Visible=true; self.divider.Visible=not self.mob
        self.size = self.prevSize or defSize()
    end
end

function OxyUI:Destroy()
    if not self.open then return end
    self.open=false
    for _,c in self.conns do pcall(function() c:Disconnect() end) end
    if self.gui then self.gui:Destroy() end
end

function OxyUI:AddTab(title)
    local h = self.mob and 40 or 32
    local btn = mk("TextButton",{Size=UDim2.new(1,-16,0,h),BackgroundColor3=C.pn,Text=title,TextColor3=C.txd,Font=F,TextSize=self.mob and 11 or 12,AutoButtonColor=false,TextXAlignment=self.mob and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,TextWrapped=true,Parent=self.tabList})
    mk("UICorner",{CornerRadius=UDim.new(0,8),Parent=btn})
    mk("UIStroke",{Color=C.sts,Thickness=1,Parent=btn})
    self.tabBtns[title]=btn

    local container = mk("Frame",{Size=UDim2.new(1,0,0,0),BackgroundTransparency=1,Visible=false,Parent=self.content})
    mk("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder,Parent=container})
    self.tabs[title]=container

    btn.MouseButton1Click:Connect(function() self:_setActive(title) end)
    if not self.active then self:_setActive(title) end

    local T = {_c=container, _lib=self, _title=title}

    function T:AddSection(text)
        local w = mk("Frame",{Size=UDim2.new(1,0,0,22),BackgroundTransparency=1,Parent=container})
        mk("TextLabel",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Font=FB,Text=string.upper(text or ""),TextColor3=C.txm,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,Parent=w})
        return w
    end

    function T:AddParagraph(title, content)
        local w = mk("Frame",{Size=UDim2.new(1,0,0,44),BackgroundColor3=C.pn,Parent=container})
        mk("UICorner",{CornerRadius=UDim.new(0,8),Parent=w})
        mk("UIStroke",{Color=C.sts,Thickness=1,Parent=w})
        mk("TextLabel",{Size=UDim2.new(1,-20,0,18),Position=UDim2.new(0,10,0,6),BackgroundTransparency=1,Font=F,Text=title or "",TextColor3=C.tx,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,Parent=w})
        local lbl = mk("TextLabel",{Size=UDim2.new(1,-20,0,14),Position=UDim2.new(0,10,0,24),BackgroundTransparency=1,Font=F,Text=content or "",TextColor3=C.txm,TextSize=10,TextXAlignment=Enum.TextXAlignment.Left,Parent=w})
        return {SetDesc=function(_,v) lbl.Text=v end}
    end

    function T:AddButton(title, cb)
        local h2 = self.mob and 44 or 34
        local b = mk("TextButton",{Size=UDim2.new(1,0,0,h2),BackgroundColor3=C.pn,Text="",AutoButtonColor=false,Parent=container})
        mk("UICorner",{CornerRadius=UDim.new(0,8),Parent=b})
        mk("UIStroke",{Color=C.sts,Thickness=1,Parent=b})
        mk("TextLabel",{Size=UDim2.new(1,-20,1,0),Position=UDim2.new(0,10,0,0),BackgroundTransparency=1,Font=F,Text=title or "",TextColor3=C.tx,TextSize=self.mob and 13 or 12,TextXAlignment=Enum.TextXAlignment.Left,Parent=b})
        b.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
        return b
    end

    function T:AddToggle(title, o)
        o = o or {}
        local val = o.Default and true or false
        local h2 = self.mob and 44 or 34
        local w = mk("Frame",{Size=UDim2.new(1,0,0,h2),BackgroundColor3=C.pn,Parent=container})
        mk("UICorner",{CornerRadius=UDim.new(0,8),Parent=w})
        mk("UIStroke",{Color=C.sts,Thickness=1,Parent=w})
        mk("TextLabel",{Size=UDim2.new(1,-66,1,0),Position=UDim2.new(0,10,0,0),BackgroundTransparency=1,Font=F,Text=title or "",TextColor3=C.tx,TextSize=self.mob and 13 or 12,TextXAlignment=Enum.TextXAlignment.Left,Parent=w})
        local tr = mk("Frame",{Size=UDim2.new(0,34,0,18),Position=UDim2.new(1,-46,0.5,-9),BackgroundColor3=val and C.acs or C.pns,Parent=w})
        mk("UICorner",{CornerRadius=UDim.new(1,0),Parent=tr})
        local kn = mk("Frame",{Size=UDim2.new(0,14,0,14),Position=val and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7),BackgroundColor3=C.tx,Parent=tr})
        mk("UICorner",{CornerRadius=UDim.new(1,0),Parent=kn})
        local hit = mk("TextButton",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Text="",Parent=w})
        local function set(v)
            val=v
            tw(tr,{BackgroundColor3=v and C.acs or C.pns},0.15)
            tw(kn,{Position=v and UDim2.new(1,-16,0.5,-7) or UDim2.new(0,2,0.5,-7)},0.15)
            if o.Callback then pcall(o.Callback,v) end
        end
        hit.MouseButton1Click:Connect(function() set(not val) end)
        if o.Callback and val then task.defer(function() pcall(o.Callback,val) end) end
        return {SetValue=function(_,v) set(v) end,GetValue=function() return val end}
    end

    function T:AddSlider(title, o)
        o = o or {}
        local mn,mx = o.Min or 0, o.Max or 100
        local val = o.Default or mn
        local h2 = self.mob and 60 or 48
        local w = mk("Frame",{Size=UDim2.new(1,0,0,h2),BackgroundColor3=C.pn,Parent=container})
        mk("UICorner",{CornerRadius=UDim.new(0,8),Parent=w})
        mk("UIStroke",{Color=C.sts,Thickness=1,Parent=w})
        mk("TextLabel",{Size=UDim2.new(1,-80,0,18),Position=UDim2.new(0,10,0,6),BackgroundTransparency=1,Font=F,Text=title or "",TextColor3=C.tx,TextSize=self.mob and 13 or 12,TextXAlignment=Enum.TextXAlignment.Left,Parent=w})
        local vl = mk("TextLabel",{Size=UDim2.new(0,60,0,18),Position=UDim2.new(1,-70,0,6),BackgroundTransparency=1,Font=F,Text=tostring(val),TextColor3=C.ac,TextSize=self.mob and 13 or 12,TextXAlignment=Enum.TextXAlignment.Right,Parent=w})
        local trH = self.mob and 8 or 4
        local tr = mk("Frame",{Size=UDim2.new(1,-20,0,trH),Position=UDim2.new(0,10,0,self.mob and 40 or 32),BackgroundColor3=C.pns,Parent=w})
        mk("UICorner",{CornerRadius=UDim.new(1,0),Parent=tr})
        local fl = mk("Frame",{Size=UDim2.new((val-mn)/(mx-mn),0,1,0),BackgroundColor3=C.ac,Parent=tr})
        mk("UICorner",{CornerRadius=UDim.new(1,0),Parent=fl})
        local ks = self.mob and 16 or 10
        local kn = mk("Frame",{Size=UDim2.new(0,ks,0,ks),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new((val-mn)/(mx-mn),0,0.5,0),BackgroundColor3=C.tx,Parent=tr})
        mk("UICorner",{CornerRadius=UDim.new(1,0),Parent=kn})
        local drag=false
        local function upd(x)
            if tr.AbsoluteSize.X<=0 then return end
            local rel=math.clamp((x-tr.AbsolutePosition.X)/tr.AbsoluteSize.X,0,1)
            local raw=mn+(mx-mn)*rel
            if o.Rounding then raw=math.floor(raw/o.Rounding+0.5)*o.Rounding end
            val=math.clamp(raw,mn,mx)
            tw(fl,{Size=UDim2.new(rel,0,1,0)},0.05)
            tw(kn,{Position=UDim2.new(rel,0,0.5,0)},0.05)
            vl.Text=tostring(val)
            if o.Callback then pcall(o.Callback,val) end
        end
        local hit = mk("TextButton",{Size=UDim2.new(1,0,0,self.mob and 28 or 20),Position=UDim2.new(0,0,0,self.mob and 30 or 26),BackgroundTransparency=1,Text="",Parent=w})
        hit.InputBegan:Connect(function(i) if tx(i) then drag=true; upd(i.Position.X) end end)
        local c1=UIS.InputChanged:Connect(function(i) if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then upd(i.Position.X) end end)
        local c2=UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=false end end)
        table.insert(self.conns,c1); table.insert(self.conns,c2)
        return {SetValue=function(_,v) local r=math.clamp((v-mn)/(mx-mn),0,1); upd(tr.AbsolutePosition.X+tr.AbsoluteSize.X*r) end,GetValue=function() return val end}
    end

    function T:AddDropdown(title, o)
        o = o or {}
        local vals = o.Values or {}
        local cur = o.Default or vals[1] or "—"
        local h2 = self.mob and 44 or 34
        local w = mk("Frame",{Size=UDim2.new(1,0,0,h2),BackgroundColor3=C.pn,Parent=container})
        mk("UICorner",{CornerRadius=UDim.new(0,8),Parent=w})
        mk("UIStroke",{Color=C.sts,Thickness=1,Parent=w})
        mk("TextLabel",{Size=UDim2.new(1,-120,1,0),Position=UDim2.new(0,10,0,0),BackgroundTransparency=1,Font=F,Text=title or "",TextColor3=C.tx,TextSize=self.mob and 13 or 12,TextXAlignment=Enum.TextXAlignment.Left,Parent=w})
        local vb = mk("TextButton",{Size=UDim2.new(0,100,0,self.mob and 28 or 22),Position=UDim2.new(1,-110,0.5,self.mob and -14 or -11),BackgroundColor3=C.pns,Text=tostring(cur),TextColor3=C.tx,Font=F,TextSize=self.mob and 12 or 11,AutoButtonColor=false,Parent=w})
        mk("UICorner",{CornerRadius=UDim.new(0,6),Parent=vb})

        local dd = mk("Frame",{Size=UDim2.new(0,0,0,0),BackgroundColor3=C.pn,Visible=false,ClipsDescendants=true,ZIndex=10,Parent=self.content})
        mk("UICorner",{CornerRadius=UDim.new(0,8),Parent=dd})
        mk("UIStroke",{Color=C.st,Thickness=1,Parent=dd})
        mk("UIListLayout",{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder,Parent=dd})
        mk("UIPadding",{PaddingTop=UDim.new(0,4),PaddingBottom=UDim.new(0,4),PaddingLeft=UDim.new(0,4),PaddingRight=UDim.new(0,4),Parent=dd})

        local function build()
            for _,c in dd:GetChildren() do if c:IsA("TextButton") then c:Destroy() end end
            for i,v in vals do
                local it = mk("TextButton",{Size=UDim2.new(1,0,0,self.mob and 32 or 24),BackgroundColor3=v==cur and C.pns or C.pn,Text=tostring(v),TextColor3=v==cur and C.ac or C.tx,Font=F,TextSize=self.mob and 12 or 11,AutoButtonColor=false,TextXAlignment=Enum.TextXAlignment.Left,LayoutOrder=i,Parent=dd})
                mk("UICorner",{CornerRadius=UDim.new(0,4),Parent=it})
                mk("UIPadding",{PaddingLeft=UDim.new(0,6),Parent=it})
                it.MouseButton1Click:Connect(function()
                    cur=v; vb.Text=tostring(v)
                    dd.Visible=false; tw(dd,{Size=UDim2.new(0,0,0,0)},0.12)
                    build()
                    if o.Callback then pcall(o.Callback,v) end
                end)
            end
        end

        local open=false
        vb.MouseButton1Click:Connect(function()
            if open then
                open=false; dd.Visible=false; tw(dd,{Size=UDim2.new(0,0,0,0)},0.12); return
            end
            open=true
            local wp=w.AbsolutePosition; local ws=w.AbsoluteSize
            local cp=self.content.CanvasPosition
            local rp=wp-self.content.AbsolutePosition+cp
            dd.Position=UDim2.fromOffset(rp.X,rp.Y+ws.Y+2)
            dd.Size=UDim2.fromOffset(ws.X,0)
            dd.Visible=true; build()
            tw(dd,{Size=UDim2.fromOffset(ws.X,#vals*(self.mob and 32 or 24)+8)},0.16)
        end)

        return {SetValue=function(_,v) cur=v; vb.Text=tostring(v); build() end,GetValue=function() return cur end}
    end

    function T:AddKeybind(title, o)
        o = o or {}
        local cur = o.Default or Enum.KeyCode.Unknown
        local h2 = self.mob and 44 or 34
        local w = mk("Frame",{Size=UDim2.new(1,0,0,h2),BackgroundColor3=C.pn,Parent=container})
        mk("UICorner",{CornerRadius=UDim.new(0,8),Parent=w})
        mk("UIStroke",{Color=C.sts,Thickness=1,Parent=w})
        mk("TextLabel",{Size=UDim2.new(1,-110,1,0),Position=UDim2.new(0,10,0,0),BackgroundTransparency=1,Font=F,Text=title or "",TextColor3=C.tx,TextSize=self.mob and 13 or 12,TextXAlignment=Enum.TextXAlignment.Left,Parent=w})
        local b = mk("TextButton",{Size=UDim2.new(0,90,0,self.mob and 28 or 22),Position=UDim2.new(1,-100,0.5,self.mob and -14 or -11),BackgroundColor3=C.pns,Text=cur.Name,TextColor3=C.tx,Font=F,TextSize=self.mob and 12 or 11,AutoButtonColor=false,Parent=w})
        mk("UICorner",{CornerRadius=UDim.new(0,6),Parent=b})
        local listen=false
        b.MouseButton1Click:Connect(function() listen=true; b.Text="press..."; b.TextColor3=C.ac end)
        local c = UIS.InputBegan:Connect(function(i,gp)
            if not listen then return end
            if i.UserInputType~=Enum.UserInputType.Keyboard and i.UserInputType~=Enum.UserInputType.Gamepad1 then return end
            listen=false; cur=i.KeyCode; b.Text=cur.Name; b.TextColor3=C.tx
            if o.Callback then pcall(o.Callback,cur) end
        end)
        table.insert(self.conns,c)
        return {GetValue=function() return cur end}
    end

    return T
end

return OxyUI
