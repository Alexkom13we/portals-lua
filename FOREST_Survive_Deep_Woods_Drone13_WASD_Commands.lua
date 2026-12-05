-- SURVIVE DEEP IN THE WOODS (ROBLOX) | FOREST HUD + DRONE 13
-- Drone GUI is initialized FIRST so the panel appears even if a legacy module fails.
-- Drone: Alt+J menu, Alt+M camera, Alt+H manual WASD; Space/Ctrl/Shift.
-- Forest mode: F5; original toggles remain.

do
-- DRONE 13 / independent Roblox client-side camera drone
-- Alt+J commands; Alt+H piloting; Alt+M drone camera; WASD Space Ctrl Shift
local Players = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local RunService = game:GetService('RunService')
local CAS = game:GetService('ContextActionService')
local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild('PlayerGui', 15)
if not playerGui then warn('[DRONE13] PlayerGui unavailable'); return end
local old = playerGui:FindFirstChild('Drone13IndependentGUI')
if old then old:Destroy() end
local oldPart=workspace:FindFirstChild('Drone13IndependentPart')
if oldPart then oldPart:Destroy() end
pcall(function() RunService:UnbindFromRenderStep('Drone13IndependentCamera') end)
pcall(function() CAS:UnbindAction('Drone13IndependentSink') end)
local gui=Instance.new('ScreenGui')
gui.Name='Drone13IndependentGUI';gui.ResetOnSpawn=false;gui.DisplayOrder=10010;gui.Parent=playerGui
local part=Instance.new('Part')
part.Name='Drone13IndependentPart';part.Shape=Enum.PartType.Ball;part.Size=Vector3.new(1.5,1.5,1.5)
part.Material=Enum.Material.Neon;part.Color=Color3.fromRGB(160,80,255);part.Anchored=true
part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.Parent=workspace
local root=player.Character and player.Character:FindFirstChild('HumanoidRootPart')
part.Position=(root and root.Position or Vector3.new(0,10,0))+Vector3.new(0,12,0)
local home=part.Position
local panel=Instance.new('Frame'); panel.Size=UDim2.fromOffset(370,260);panel.Position=UDim2.new(.5,-185,.5,-130)
panel.BackgroundColor3=Color3.fromRGB(19,25,45);panel.Visible=true;panel.Parent=gui
Instance.new('UICorner',panel).CornerRadius=UDim.new(0,12)
local function text(parent,value,pos,size)
 local t=Instance.new('TextLabel');t.BackgroundTransparency=1;t.Position=pos;t.Size=size;t.Text=value;t.TextColor3=Color3.new(1,1,1)
 t.TextWrapped=true;t.TextSize=15;t.Font=Enum.Font.Gotham;t.Parent=parent;return t
end
text(panel,'FOREST | DRONE 13 | WASD + COMMANDS',UDim2.fromOffset(8,8),UDim2.new(1,-16,0,35))
text(panel,'Alt+M камера | Alt+H пилот | Alt+J команды\nSpace вверх, Ctrl вниз, Shift ускорить',UDim2.fromOffset(8,41),UDim2.new(1,-16,0,56))
local input=Instance.new('TextBox');input.Size=UDim2.new(1,-20,0,38);input.Position=UDim2.fromOffset(10,102)
input.PlaceholderText='вперёд 30 / вверх 20 / к Nick / следуй Nick';input.Text='';input.TextSize=14
input.BackgroundColor3=Color3.fromRGB(41,54,90);input.TextColor3=Color3.new(1,1,1);input.Parent=panel
local status=text(panel,'READY',UDim2.fromOffset(10,187),UDim2.new(1,-20,0,40))
local function btn(label,x,onClick)
 local b=Instance.new('TextButton');b.Size=UDim2.fromOffset(108,36);b.Position=UDim2.fromOffset(x,147)
 b.Text=label;b.TextSize=14;b.TextColor3=Color3.new(1,1,1);b.BackgroundColor3=Color3.fromRGB(52,88,145)
 b.Parent=panel;b.MouseButton1Click:Connect(onClick);return b
end
local hud=text(gui,'DRONE 13 READY | Alt+J menu | Alt+M camera',UDim2.new(.5,-180,0,14),UDim2.fromOffset(360,36))
hud.BackgroundTransparency=.25;hud.BackgroundColor3=Color3.fromRGB(15,20,45)
local cameraOn=false
local manual=false
local speed=45
local yaw=0
local pitch=0
local heading=Vector3.new(0,0,-1)
local targetPos=part.Position
local followTarget=nil
local mouseHeld=false
local oldCameraType, oldSubject
local lastMouse=UIS:GetMouseLocation()
local function findTarget(name)
 if not name or name=='' then return nil end
 name=name:lower()
 for _,p in ipairs(Players:GetPlayers()) do
  if p~=player and (p.Name:lower():find(name,1,true) or p.DisplayName:lower():find(name,1,true)) then
   return p.Character and (p.Character:FindFirstChild('HumanoidRootPart') or p.Character:FindFirstChild('Head'))
  end
 end
 for _,x in ipairs(workspace:GetDescendants()) do
  if x:IsA('Humanoid') and x.Parent:IsA('Model') and not Players:GetPlayerFromCharacter(x.Parent) and x.Parent.Name:lower():find(name,1,true) then
   return x.Parent:FindFirstChild('HumanoidRootPart') or x.Parent:FindFirstChild('Head')
  end
 end
end
local function setCamera(on)
 cameraOn=on
 local cam=workspace.CurrentCamera
 if not cam then return end
 if on then
  oldCameraType=cam.CameraType;oldSubject=cam.CameraSubject
  cam.CameraType=Enum.CameraType.Scriptable
 else
  manual=false
  cam.CameraType=oldCameraType or Enum.CameraType.Custom
  if oldSubject and oldSubject.Parent then cam.CameraSubject=oldSubject
  else
   local humanoid=player.Character and player.Character:FindFirstChildOfClass('Humanoid')
   if humanoid then cam.CameraSubject=humanoid end
  end
  CAS:UnbindAction('Drone13IndependentSink')
 end
end
local function execute(raw)
 local cmd,arg=raw:match('^%s*(%S+)%s*(.-)%s*$');if not cmd then return end
 cmd=cmd:lower();local n=tonumber(arg) or 10
 manual=false;followTarget=nil
 local forward=Vector3.new(math.sin(yaw),0,-math.cos(yaw))
 local right=Vector3.new(math.cos(yaw),0,math.sin(yaw))
 local direction
 if cmd=='вперёд' or cmd=='вперед' or cmd=='forward' then direction=forward
 elseif cmd=='назад' or cmd=='back' then direction=-forward
 elseif cmd=='влево' or cmd=='left' then direction=-right
 elseif cmd=='вправо' or cmd=='right' then direction=right
 elseif cmd=='вверх' or cmd=='up' then direction=Vector3.yAxis
 elseif cmd=='вниз' or cmd=='down' then direction=-Vector3.yAxis end
 if direction then targetPos=part.Position+direction*math.clamp(n,0,1000);status.Text='MOVING '..cmd..' '..n
 elseif cmd=='домой' or cmd=='home' then targetPos=home;status.Text='GOING HOME'
 elseif cmd=='стоп' or cmd=='stop' then targetPos=part.Position;status.Text='STOP'
 elseif cmd=='скорость' or cmd=='speed' then speed=math.clamp(n,1,250);status.Text='SPEED '..speed
 elseif cmd=='поверни' or cmd=='turn' then yaw=yaw+math.rad(n);status.Text='TURN '..n
 elseif cmd=='к' or cmd=='goto' then local t=findTarget(arg);if t then targetPos=t.Position+Vector3.new(0,7,0);status.Text='GO TO '..t.Parent.Name else status.Text='NOT FOUND' end
 elseif cmd=='следуй' or cmd=='follow' then followTarget=arg;status.Text='FOLLOW '..arg
 else status.Text='UNKNOWN COMMAND' end
end
btn('ВЫПОЛНИТЬ',10,function()execute(input.Text);input.Text='' end)
btn('КАМЕРА',131,function()setCamera(not cameraOn);status.Text=cameraOn and 'CAMERA ON' or 'CAMERA OFF' end)
btn('ЗАКРЫТЬ',252,function()panel.Visible=false end)
local pilotButton=Instance.new('TextButton');pilotButton.Parent=panel;pilotButton.Size=UDim2.fromOffset(150,28);pilotButton.Position=UDim2.fromOffset(10,226);pilotButton.BackgroundColor3=Color3.fromRGB(40,100,90);pilotButton.TextColor3=Color3.new(1,1,1);pilotButton.Text='РУЧНОЙ ПИЛОТ: OFF';pilotButton.TextSize=13
pilotButton.MouseButton1Click:Connect(function() if not cameraOn then setCamera(true) end;manual=not manual;if manual then targetPos=part.Position;followTarget=nil end;pilotButton.Text='РУЧНОЙ ПИЛОТ: '..(manual and 'ON' or 'OFF');status.Text=manual and 'Закрой панель для WASD' or 'Ручной режим выключен' end)
input.FocusLost:Connect(function(enter)if enter then execute(input.Text);input.Text='' end end)
local function sink()return Enum.ContextActionResult.Sink end
UIS.InputBegan:Connect(function(key,processed)
 if UIS:GetFocusedTextBox() then return end
 if not (UIS:IsKeyDown(Enum.KeyCode.LeftAlt) or UIS:IsKeyDown(Enum.KeyCode.RightAlt)) then return end
 if key.KeyCode==Enum.KeyCode.J then panel.Visible=not panel.Visible
 elseif key.KeyCode==Enum.KeyCode.M then setCamera(not cameraOn)
 elseif key.KeyCode==Enum.KeyCode.H then
  if not cameraOn then setCamera(true) end
  manual=not manual
  if manual then targetPos=part.Position;followTarget=nil end
 end
end)
RunService.Heartbeat:Connect(function(dt)
 if not gui.Parent or not part.Parent then return end
 local piloting=cameraOn and manual and not panel.Visible and not UIS:GetFocusedTextBox()
 if piloting then
  CAS:BindActionAtPriority('Drone13IndependentSink',sink,false,3000,
   Enum.KeyCode.W,Enum.KeyCode.A,Enum.KeyCode.S,Enum.KeyCode.D,Enum.KeyCode.Space,Enum.KeyCode.LeftControl,Enum.KeyCode.RightControl)
  local f=Vector3.new(math.sin(yaw),0,-math.cos(yaw))
  local r=Vector3.new(math.cos(yaw),0,math.sin(yaw))
  local x=(UIS:IsKeyDown(Enum.KeyCode.D) and 1 or 0)-(UIS:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
  local z=(UIS:IsKeyDown(Enum.KeyCode.W) and 1 or 0)-(UIS:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
  local y=(UIS:IsKeyDown(Enum.KeyCode.Space) and 1 or 0)-((UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) and 1 or 0)
  local d=f*z+r*x+Vector3.new(0,y,0)
  if d.Magnitude>0 then part.Position=part.Position+d.Unit*speed*((UIS:IsKeyDown(Enum.KeyCode.LeftShift)) and 2.5 or 1)*math.min(dt,.08) end
  targetPos=part.Position
 else
  CAS:UnbindAction('Drone13IndependentSink')
  if not manual then
   if followTarget then local t=findTarget(followTarget);if t then targetPos=t.Position+Vector3.new(0,7,0) end end
   local delta=targetPos-part.Position
   if delta.Magnitude>.03 then part.Position=part.Position+delta.Unit*math.min(delta.Magnitude,speed*math.min(dt,.08)) end
  end
 end
 hud.Text='DRONE 13 | '..(cameraOn and (manual and 'PILOT WASD' or 'COMMANDS') or 'CAM OFF')..' | Alt+J / Alt+M / Alt+H'
end)
RunService:BindToRenderStep('Drone13IndependentCamera',Enum.RenderPriority.Camera.Value+90,function()
 if cameraOn and manual and not panel.Visible then
  local delta=UIS:GetMouseDelta()
  yaw=yaw-delta.X*0.0025
  pitch=math.clamp(pitch-delta.Y*0.0025,-1.45,1.45)
 end
 if not cameraOn or not part.Parent then return end
 local cam=workspace.CurrentCamera;if not cam then return end
 cam.CameraType=Enum.CameraType.Scriptable
 local f=Vector3.new(math.sin(yaw)*math.cos(pitch),math.sin(pitch),-math.cos(yaw)*math.cos(pitch))
 cam.CFrame=CFrame.lookAt(part.Position,part.Position+f)
 cam.Focus=CFrame.new(part.Position+f*30)
end)
warn('[DRONE13] GUI VISIBLE. Alt+J commands; Alt+M camera; Alt+H WASD pilot')

end

-- Original Forest Survival Xeno functions follow unchanged.
-- XENO DESKTOP EDITION | MENU CURSOR FIX | RightShift open/close | B manual mouse toggle
-- CUSTOM MOVEMENT SETTINGS: edit these two numbers directly.
-- SPEED = target WalkSpeed / horizontal speed in studs per second (Z toggles).
-- JUMP = target JumpPower / upward velocity (X toggles).
-- Very high values may be ignored by the game's server or destabilize physics.
local SPEED = 150
local JUMP = 75

-- Roblox shooter utility: client-side visual HUD, ESP and camera aim assist.
-- Uses standard Roblox APIs; works best with ordinary Player.Character rigs.
-- PORTALS by PORTALVERSE compatibility profile. Client-side features only.
-- F/Q/E/L/R reserved for native gadget/portal/loadout/reload controls; T toggles Fly.
-- RMB target lock is optional/off by default so regular ADS remains available.
local Players = game:GetService('Players')
local RunService = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local Camera = workspace.CurrentCamera
local me = Players.LocalPlayer
if not me then return end
local state = {esp=true, names=true, distance=true, health=true, skeleton=true, tracers=true, aim=false, team=true, fov=180, maxDistance=1500, smoothing=0.18, boxes=true, crosshair=true, fovCircle=true, radar=true, targetInfo=true, rainbow=true, aimPartHead=true}
local playerGui=me:WaitForChild('PlayerGui',15)
if not playerGui then warn('[PORTALS] PlayerGui not available'); return end
local priorGui = playerGui:FindFirstChild('ShooterVisualHUD')
if priorGui then priorGui:Destroy() end
local gui = Instance.new('ScreenGui')
gui.Name='ShooterVisualHUD'
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true
gui.Parent=playerGui
gui.DisplayOrder=10000
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
warn('[PORTALS] HUD loaded into PlayerGui')
-- 30-function scrollable control center. RightShift opens the menu.
local defaults = {
 esp=true,names=true,distance=true,health=true,skeleton=true,tracers=true,
 aim=false,hardAim=false,oneTap=false,wallbang=false,team=true,fov=180,maxDistance=1500,smoothing=0.18,boxes=true,
 crosshair=true,fovCircle=true,radar=true,targetInfo=true,rainbow=true,
 aimPartHead=true,fly=false,noclip=false,fps=true,coordinates=true,
 fullbright=false,noFog=false,flySpeed=50,flyBoost=120,
 walkSpeed=16,jumpPower=50,cameraFov=70,megaHit=false,
 hitmarker=true,hitSound=false,shotPulse=true,dynamicCrosshair=true,crosshairRainbow=false,
 crosshairSize=18,crosshairGap=5,centerDot=true,sniperLines=false,enemyCounter=true,
 nearestEnemy=true,speedometer=true,altitude=true,compass=true,weaponLabel=true,
 lowHealth=true,damageFlash=true,aimIndicator=true,autoSprint=false,shoulderCamera=false,
 antiKatana=false,logViewer=true,speedX1000=false,jumpX100=false,rmbAimLock=true,infiniteAmmo=false,freecam=false,macroPeek=true,scoutDrones=false,mm2Mode=false,mm2AirJump=true,mm2RoleESP=true,killAura=false,killAuraRange=12,killAuraAPS=6,forestMode=false,forestRoleESP=true,forestResources=true,forestRange=90
}
for k,v in pairs(defaults) do state[k]=v end
-- Full-screen RGB control center. The gameplay overlays remain outside it.
local LightingMenu=game:GetService('Lighting')
local TweenService=game:GetService('TweenService')
local menuBlur=Instance.new('BlurEffect')
menuBlur.Name='ShooterArenaMenuBlur'
menuBlur.Size=0
menuBlur.Parent=LightingMenu
local panel=Instance.new('Frame',gui)
panel.Name='ArenaFullscreenMenu'
panel.Size=UDim2.fromScale(1,1)
panel.Position=UDim2.fromScale(0,0)
panel.BackgroundColor3=Color3.fromRGB(8,16,36)
panel.BackgroundTransparency=0.08
panel.BorderSizePixel=0
panel.ZIndex=50
panel.Visible=false
panel.AnchorPoint=Vector2.new(0.5,0.5)
panel.Position=UDim2.fromScale(0.5,0.5)
local tint=Instance.new('UIGradient',panel)
tint.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(8,34,87)),ColorSequenceKeypoint.new(.55,Color3.fromRGB(14,22,50)),ColorSequenceKeypoint.new(1,Color3.fromRGB(91,12,31))})
tint.Rotation=17
local header=Instance.new('TextLabel',panel)
header.Size=UDim2.new(1,-60,0,58)
header.Position=UDim2.fromOffset(25,12)
header.BackgroundTransparency=1
header.Text='PORTALS  /  SHOOTER CONTROL CENTER'
header.TextColor3=Color3.fromRGB(245,250,255)
header.TextSize=28
header.TextXAlignment=Enum.TextXAlignment.Left
header.Font=Enum.Font.GothamBold
header.ZIndex=52
local sub=Instance.new('TextLabel',panel)
sub.Position=UDim2.fromOffset(26,70)
sub.Size=UDim2.new(1,-40,0,25)
sub.BackgroundTransparency=1
sub.Text='RSHIFT MENU | U FREECAM | M PEEK | F7 12 SCOUTS | ALT+M CAMERAS | T FLY | N NOCLIP | B MOUSE | F8 LOGS'
sub.TextColor3=Color3.fromRGB(194,217,247)
sub.TextXAlignment=Enum.TextXAlignment.Left
sub.TextSize=13
sub.Font=Enum.Font.Gotham
sub.ZIndex=52
local close=Instance.new('TextButton',panel)
close.AnchorPoint=Vector2.new(1,0)
close.Position=UDim2.new(1,-24,0,18)
close.Size=UDim2.fromOffset(110,36)
close.Text='CLOSE  X'
close.BackgroundColor3=Color3.fromRGB(178,34,58)
close.TextColor3=Color3.new(1,1,1)
close.Font=Enum.Font.GothamBold
close.TextSize=13
close.ZIndex=53
Instance.new('UICorner',close).CornerRadius=UDim.new(0,8)
local columnHosts={}
local columnFrames={}
local columnHeaders={'MOVEMENT & VISUALS','AIM & SETTINGS','SHOOTER & HUD'}
local columnColors={Color3.fromRGB(28,84,168),Color3.fromRGB(222,234,250),Color3.fromRGB(176,39,66)}
for i=1,3 do
 local holder=Instance.new('Frame',panel)
 holder.Position=UDim2.new((i-1)/3,14,0,108)
 columnFrames[i]=holder
 holder.Size=UDim2.new(1/3,-28,1,-125)
 holder.BackgroundColor3=Color3.fromRGB(13,21,43)
 holder.BackgroundTransparency=.10
 holder.BorderSizePixel=0
 holder.ZIndex=51
 Instance.new('UICorner',holder).CornerRadius=UDim.new(0,10)
 local stroke=Instance.new('UIStroke',holder)
 stroke.Color=columnColors[i]
 stroke.Thickness=2
 local heading=Instance.new('TextLabel',holder)
 heading.Size=UDim2.new(1,-12,0,39)
 heading.Position=UDim2.fromOffset(6,2)
 heading.BackgroundTransparency=1
 heading.Text=columnHeaders[i]
 heading.TextColor3=columnColors[i]
 heading.TextSize=14
 heading.Font=Enum.Font.GothamBold
 heading.ZIndex=52
 local scroll=Instance.new('ScrollingFrame',holder)
 scroll.Position=UDim2.fromOffset(8,43)
 scroll.Size=UDim2.new(1,-16,1,-53)
 scroll.ScrollBarThickness=5
 scroll.ScrollBarImageColor3=columnColors[i]
 scroll.BackgroundTransparency=1
 scroll.BorderSizePixel=0
 scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
 scroll.CanvasSize=UDim2.fromOffset(0,0)
 scroll.ZIndex=52
 local layout=Instance.new('UIListLayout',scroll)
 layout.Padding=UDim.new(0,7)
 layout.SortOrder=Enum.SortOrder.LayoutOrder
 columnHosts[i]=scroll
end
local controlIndex=0
local function chooseColumn()
 controlIndex+=1
 if controlIndex<=18 then return 1 end
 if controlIndex<=35 then return 2 end
 return 3
end
local controls={}
local addArenaLog=function() end
local resetFlight, resetNoclip, setFreecam
local function button(title)
 local b=Instance.new('TextButton',columnHosts[chooseColumn()])
 b.Size=UDim2.new(1,-9,0,30)
 b.BackgroundColor3=Color3.fromRGB(31,48,81)
 b.TextColor3=Color3.fromRGB(240,243,250)
 b.TextSize=13
 b.ZIndex=53
 b.Font=Enum.Font.Gotham
 b.AutoButtonColor=true
 Instance.new('UICorner',b).CornerRadius=UDim.new(0,6)
 return b
end
local function toggle(title,key,action)
 local b=button(title)
 local function refresh()
  b.Text=title..'  ['..(state[key] and 'ON' or 'OFF')..']'
  b.BackgroundColor3=state[key] and Color3.fromRGB(28,89,92) or Color3.fromRGB(37,45,62)
 end
 b.Activated:Connect(function()
  if action then action(not state[key]) else state[key]=not state[key] end
  refresh()
  addArenaLog(title..': '..(state[key] and 'ON' or 'OFF'))
 end)
 table.insert(controls,refresh)
 refresh()
 return b
end
local function setting(title,key,step,minv,maxv)
 local b=button(title)
 local function refresh()
  local val=state[key]
  b.Text=title..'  ['..(type(val)=='number' and string.format('%.2f',val):gsub('0+$',''):gsub('%.$','') or tostring(val))..']'
 end
 b.Activated:Connect(function()
  local n=state[key]+step
  if n>maxv+1e-5 then n=minv end
  state[key]=math.floor(n*100+0.5)/100
  refresh()
 end)
 table.insert(controls,refresh)
 refresh()
end
-- (1-2) Movement: implemented below; callbacks are bound later.
local flyButton=toggle('01  Fly  | T','fly',function(v) if resetFlight then resetFlight(v) end end)
local noclipButton=toggle('02  Noclip  | N','noclip',function(v) if resetNoclip then resetNoclip(v) end end)
-- (3-21) Visuals, targeting and environment.
-- 59: Hold RMB to lock only the player selected on initial press.
toggle('03  ESP','esp')
toggle('04  Names','names')
toggle('05  Distance','distance')
toggle('06  Health','health')
toggle('07  Skeleton','skeleton')
toggle('08  Tracers (players only)','tracers')
toggle('09  Boxes','boxes')
toggle('10  Crosshair','crosshair')
toggle('11  FOV Circle','fovCircle')
toggle('12  Radar','radar')
toggle('13  Target Info','targetInfo')
toggle('14  Rainbow Highlight','rainbow')
local aimButton=toggle('15  Aim  | F6','aim')
toggle('62  FREECAM  | U','freecam',function(v) if setFreecam then setFreecam(v) end end)
toggle('52  HARD AIM / RMB HOLD','rmbAimLock')
toggle('53  ONE TAP  | O','oneTap')
toggle('54  WALLBANG  | P','wallbang')
toggle('55  ANTI-KATANA  | V','antiKatana')
toggle('56  LOG VIEWER  | F8','logViewer')
toggle('57  CUSTOM SPEED  | Z','speedX1000')
toggle('58  CUSTOM JUMP  | X','jumpX100')
-- RMB hold controls HARD AIM; no duplicate toggle
toggle('61  INFINITE AMMO  | I','infiniteAmmo')
toggle('67  HEAD-ONLY MACRO PEEK  | M','macroPeek')
toggle('68  12 SCOUT DRONES  | F7','scoutDrones')
-- MM2 features; independent of the PORTALS controls.
toggle('71  MM2 MODE  | F9','mm2Mode')
-- Minecraft-style melee aura; toggle F10, adjustable reach and swings per second.
toggle('75  KILLAURA  | F10','killAura')
setting('KILLAURA RANGE (studs)','killAuraRange',2,4,24)
setting('KILLAURA SWINGS / SEC','killAuraAPS',1,1,12)
toggle('72  MM2 AIR JUMP','mm2AirJump')
toggle('73  MM2 ROLE ESP','mm2RoleESP')
local mm2GunButton=button('74  MM2 FIND GUN + RETURN  | Y')
-- Survive Deep in the Woods compatibility profile (place 139020444733179).
toggle('76  FOREST SURVIVAL  | F5','forestMode')
toggle('77  FOREST ROLE HIGHLIGHTS','forestRoleESP')
toggle('78  FOREST RESOURCES','forestResources')
setting('79  FOREST SCAN RANGE','forestRange',30,30,210)

toggle('16  Team Filter','team')
toggle('17  Aim Head','aimPartHead')
toggle('18  FPS Counter','fps')
toggle('19  Coordinates','coordinates')
toggle('20  Fullbright','fullbright')
toggle('21  Disable Fog','noFog')
-- (22-29) Numeric values cycle on click.
-- FOV circle size controller: actual value is the radius in screen pixels.
local function circleSizeControl()
 local host=columnHosts[chooseColumn()]
 local row=Instance.new('Frame')
 row.Name='FOVCircleSizeController'
 row.Size=UDim2.new(1,-9,0,38)
 row.BackgroundColor3=Color3.fromRGB(31,48,81)
 row.BorderSizePixel=0
 row.ZIndex=53
 row.Parent=host
 Instance.new('UICorner',row).CornerRadius=UDim.new(0,6)
 local minus=Instance.new('TextButton')
 minus.Size=UDim2.fromOffset(36,30)
 minus.Position=UDim2.fromOffset(4,4)
 minus.Text='−'
 minus.TextSize=22
 minus.Font=Enum.Font.GothamBold
 minus.TextColor3=Color3.fromRGB(255,255,255)
 minus.BackgroundColor3=Color3.fromRGB(176,39,66)
 minus.ZIndex=54
 minus.Parent=row
 Instance.new('UICorner',minus).CornerRadius=UDim.new(0,5)
 local plus=minus:Clone()
 plus.Text='+'
 plus.AnchorPoint=Vector2.new(1,0)
 plus.Position=UDim2.new(1,-4,0,4)
 plus.BackgroundColor3=Color3.fromRGB(28,84,168)
 plus.Parent=row
 local value=Instance.new('TextLabel')
 value.BackgroundTransparency=1
 value.Position=UDim2.fromOffset(43,3)
 value.Size=UDim2.new(1,-86,1,-6)
 value.Font=Enum.Font.GothamSemibold
 value.TextColor3=Color3.fromRGB(245,250,255)
 value.TextScaled=true
 value.ZIndex=54
 value.Parent=row
 local limit=Instance.new('UITextSizeConstraint',value)
 limit.MinTextSize=10
 limit.MaxTextSize=14
 local function refresh()
  value.Text='Круг FOV: '..math.floor(state.fov)..' px'
 end
 minus.Activated:Connect(function()
  state.fov=math.clamp(state.fov-10,10,500)
  refresh()
 end)
 plus.Activated:Connect(function()
  state.fov=math.clamp(state.fov+10,10,500)
  refresh()
 end)
 table.insert(controls,refresh)
 refresh()
end
circleSizeControl()
setting('23  ESP Range','maxDistance',250,250,3000)
setting('24  Aim Smooth','smoothing',0.1,0.1,1)
setting('25  Fly Speed','flySpeed',10,20,150)
setting('26  Fly Boost','flyBoost',20,60,300)
setting('27  Walk Speed','walkSpeed',4,8,48)
setting('28  Jump Power','jumpPower',10,30,120)
setting('29  Camera FOV','cameraFov',5,50,110)
-- Optional arena physics impulse (local-only, subject to server ownership).
toggle('31  MEGA HIT  | 1000000','megaHit')
-- (32-51) Shooter HUD extensions (all computed locally).
toggle('32  Hitmarker on hit','hitmarker')
toggle('33  Hitmarker sound','hitSound')
toggle('34  Shot crosshair pulse','shotPulse')
toggle('35  Dynamic crosshair','dynamicCrosshair')
toggle('36  Rainbow crosshair','crosshairRainbow')
setting('37  Crosshair size','crosshairSize',2,8,34)
setting('38  Crosshair gap','crosshairGap',1,1,14)
toggle('39  Center dot','centerDot')
toggle('40  Sniper guide lines','sniperLines')
toggle('41  Enemy counter','enemyCounter')
toggle('42  Nearest enemy range','nearestEnemy')
toggle('43  Speedometer','speedometer')
toggle('44  Altitude meter','altitude')
toggle('45  Compass','compass')
toggle('46  Equipped weapon name','weaponLabel')
toggle('47  Low HP warning','lowHealth')
toggle('48  Damage screen flash','damageFlash')
toggle('49  Aim target marker','aimIndicator')
toggle('50  Auto sprint','autoSprint')
toggle('51  Shoulder camera','shoulderCamera')
-- (30) Restore defaults.
local resetButton=button('30  RESET DEFAULTS')
resetButton.BackgroundColor3=Color3.fromRGB(105,55,60)
resetButton.Activated:Connect(function()
 if resetFlight then resetFlight(false) end
 if resetNoclip then resetNoclip(false) end
 for k,v in pairs(defaults) do state[k]=v end
 for _,refresh in ipairs(controls) do refresh() end
end)
local function refreshControls()
 for _,refresh in ipairs(controls) do refresh() end
end
-- Keep every hotkey active even after the fullscreen menu is closed.
local menuOpen=false
local mouseUnlocked=false -- Gameplay locks cursor by default; B explicitly toggles gameplay unlock.
local menuTransition=0
local menuAnimating=false
local menuTween=TweenInfo.new(0.32,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
local blurTween=TweenInfo.new(0.35,Enum.EasingStyle.Sine,Enum.EasingDirection.Out)
local function setMenuOpen(open)
 menuOpen=open
 menuTransition+=1
 local transition=menuTransition
 menuAnimating=true
 if open then
  panel.Visible=true
  panel.BackgroundTransparency=1
  panel.Size=UDim2.fromScale(0.94,0.91)
  header.TextTransparency=1
  sub.TextTransparency=1
  for i,holder in ipairs(columnFrames) do
   holder.Position=UDim2.new((i-1)/3,14,0,152)
   holder.BackgroundTransparency=0.75
  end
 end
 -- Opening the menu always releases the cursor; closing respects the B setting.
 UIS.MouseBehavior=(open or (mouseUnlocked and not state.freecam)) and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
 UIS.MouseIconEnabled=open or (mouseUnlocked and not state.freecam)
 TweenService:Create(menuBlur,blurTween,{Size=open and 19 or 0}):Play()
 local mainTween=TweenService:Create(panel,menuTween,{
  Size=open and UDim2.fromScale(1,1) or UDim2.fromScale(0.96,0.94),
  BackgroundTransparency=open and 0.08 or 1
 })
 mainTween:Play()
 TweenService:Create(header,menuTween,{TextTransparency=open and 0 or 1}):Play()
 TweenService:Create(sub,menuTween,{TextTransparency=open and 0 or 1}):Play()
 for i,holder in ipairs(columnFrames) do
  local delayIndex=i
  task.delay(open and (delayIndex-1)*0.045 or 0,function()
   if transition~=menuTransition then return end
   TweenService:Create(holder,menuTween,{
    Position=UDim2.new((i-1)/3,14,0,open and 108 or 152),
    BackgroundTransparency=open and 0.10 or 0.75
   }):Play()
  end)
 end
 task.delay(0.37,function()
  if transition~=menuTransition then return end
  menuAnimating=false
  if not open then panel.Visible=false end
 end)
end
close.Activated:Connect(function() setMenuOpen(false) end)
-- Roblox's default camera can reapply LockCenter after input, especially in
-- first-person mode. Only while the menu is open, reassert free cursor AFTER
-- camera updates, so the full-screen GUI can always be clicked.
RunService:BindToRenderStep('Portals_Xeno_MenuCursor', Enum.RenderPriority.Last.Value + 100, function()
 if menuOpen then
  if UIS.MouseBehavior ~= Enum.MouseBehavior.Default then
   UIS.MouseBehavior = Enum.MouseBehavior.Default
  end
  if not UIS.MouseIconEnabled then UIS.MouseIconEnabled = true end
 end
end)
-- When menu is closed, standard gameplay mouse capture is restored.
-- B can explicitly override that behavior outside the menu.
setMenuOpen(true)

local overlay=Instance.new('Frame',gui)
overlay.Size=UDim2.fromScale(1,1)
overlay.BackgroundTransparency=1
overlay.ZIndex=1
local function visual(color)
 local f=Instance.new('Frame',overlay)
 f.BackgroundColor3=color or Color3.new(1,1,1)
 f.BorderSizePixel=0
 f.Visible=false
 return f
end
local crossH=visual(Color3.fromRGB(80,255,160))
local crossV=visual(Color3.fromRGB(80,255,160))
local fovRing=Instance.new('Frame',overlay)
fovRing.BackgroundTransparency=1
fovRing.AnchorPoint=Vector2.new(0.5,0.5)
fovRing.Visible=false
local fovCorner=Instance.new('UICorner',fovRing)
fovCorner.CornerRadius=UDim.new(1,0)
local fovStroke=Instance.new('UIStroke',fovRing)
fovStroke.Color=Color3.fromRGB(255,255,255)
fovStroke.Thickness=1.5
local targetLabel=Instance.new('TextLabel',overlay)
targetLabel.Size=UDim2.fromOffset(250,26)
targetLabel.BackgroundColor3=Color3.fromRGB(20,23,31)
targetLabel.BackgroundTransparency=.2
targetLabel.TextColor3=Color3.fromRGB(255,255,255)
targetLabel.TextSize=13
targetLabel.Visible=false
local radar=Instance.new('Frame',overlay)
radar.Size=UDim2.fromOffset(145,145)
radar.Position=UDim2.new(1,-155,0,15)
radar.BackgroundColor3=Color3.fromRGB(15,20,30)
radar.BackgroundTransparency=.2
local radarCorner=Instance.new('UICorner',radar)
radarCorner.CornerRadius=UDim.new(1,0)
local radarStroke=Instance.new('UIStroke',radar)
radarStroke.Color=Color3.fromRGB(120,130,150)
local radarDots={}
for i=1,40 do
 local dot=Instance.new('Frame',radar)
 dot.Size=UDim2.fromOffset(5,5)
 dot.AnchorPoint=Vector2.new(.5,.5)
 dot.BackgroundColor3=Color3.fromRGB(255,75,75)
 dot.BorderSizePixel=0
 Instance.new('UICorner',dot).CornerRadius=UDim.new(1,0)
 dot.Visible=false
 radarDots[i]=dot
end

local records={}
local jointsR15={{'Head','UpperTorso'},{'UpperTorso','LowerTorso'},{'UpperTorso','LeftUpperArm'},{'LeftUpperArm','LeftLowerArm'},{'LeftLowerArm','LeftHand'},{'UpperTorso','RightUpperArm'},{'RightUpperArm','RightLowerArm'},{'RightLowerArm','RightHand'},{'LowerTorso','LeftUpperLeg'},{'LeftUpperLeg','LeftLowerLeg'},{'LeftLowerLeg','LeftFoot'},{'LowerTorso','RightUpperLeg'},{'RightUpperLeg','RightLowerLeg'},{'RightLowerLeg','RightFoot'}}
local jointsR6={{'Head','Torso'},{'Torso','Left Arm'},{'Torso','Right Arm'},{'Torso','Left Leg'},{'Torso','Right Leg'}}
local function makeLine()
 local l=Instance.new('Frame',gui)
 l.BorderSizePixel=0;l.BackgroundColor3=Color3.fromRGB(255,215,55);l.Visible=false
 return l
end
local function drawLine(frame,a,b,thickness)
 local d=b-a
 frame.Size=UDim2.fromOffset(d.Magnitude,thickness or 2)
 frame.Position=UDim2.fromOffset((a.X+b.X)/2,(a.Y+b.Y)/2)
 frame.AnchorPoint=Vector2.new(0.5,0.5)
 frame.Rotation=math.deg(math.atan2(d.Y,d.X))
 frame.Visible=true
end
local function makeRecord(p)
 if p==me or records[p] then return end
 local r={lines={},tracer=makeLine(),box={}}
 for i=1,#jointsR15 do r.lines[i]=makeLine() end
 for i=1,4 do r.box[i]=makeLine() end
 local h=Instance.new('Highlight')
 h.Name='ShooterHUDHighlight';h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
 h.FillColor=Color3.fromRGB(255,45,35);h.OutlineColor=Color3.fromRGB(255,245,60)
 h.FillTransparency=0.35;h.OutlineTransparency=0;h.Enabled=false
 r.highlight=h
 local tag=Instance.new('TextLabel',gui)
 tag.BackgroundColor3=Color3.fromRGB(10,10,10);tag.BackgroundTransparency=0.3
 tag.TextColor3=Color3.new(1,1,1);tag.TextSize=13;tag.Size=UDim2.fromOffset(170,36);tag.Visible=false
 r.tag=tag
 records[p]=r
end
local function cleanup(p)
 local r=records[p];if not r then return end
 r.highlight:Destroy();r.tag:Destroy();r.tracer:Destroy()
 for _,line in ipairs(r.lines) do line:Destroy() end
 for _,line in ipairs(r.box) do line:Destroy() end
 records[p]=nil
end
for _,p in ipairs(Players:GetPlayers()) do makeRecord(p) end
Players.PlayerAdded:Connect(makeRecord)
Players.PlayerRemoving:Connect(cleanup)
-- NPCs are Model instances with Humanoids, not associated with a Player.
local function registerNPC(model)
 if not model:IsA('Model') or records[model] or model == me.Character then return end
 if Players:GetPlayerFromCharacter(model) then return end
 if model:FindFirstChildOfClass('Humanoid') then makeRecord(model) end
end
for _,inst in ipairs(workspace:GetDescendants()) do
 if inst:IsA('Humanoid') and inst.Parent then registerNPC(inst.Parent) end
end
workspace.DescendantAdded:Connect(function(inst)
 if inst:IsA('Humanoid') and inst.Parent then registerNPC(inst.Parent) end
end)
workspace.DescendantRemoving:Connect(function(inst)
 if records[inst] then cleanup(inst) end
end)
local function enemy(p)
 return p ~= me and (not state.team or not (me.Team ~= nil and p.Team ~= nil and me.Team == p.Team)) and (not state.team or not (me.Neutral == false and p.Neutral == false and me.TeamColor == p.TeamColor))
end
local function project(pos)
 local v,visible=Camera:WorldToViewportPoint(pos)
 return Vector2.new(v.X,v.Y),visible,v.Z
end
local function hide(r)
 r.highlight.Enabled=false;r.tag.Visible=false;r.tracer.Visible=false
 for _,line in ipairs(r.lines) do line.Visible=false end
 for _,line in ipairs(r.box) do line.Visible=false end
end
-- Right mouse target lock: selected once per press, never switches automatically.
local rmbHeld=false
local rmbLockedPlayer=nil
local rmbLockLabel=Instance.new('TextLabel',overlay)
rmbLockLabel.Name='RMBTargetLock'
rmbLockLabel.Size=UDim2.fromOffset(340,30)
rmbLockLabel.AnchorPoint=Vector2.new(.5,0)
rmbLockLabel.BackgroundColor3=Color3.fromRGB(14,25,54)
rmbLockLabel.BackgroundTransparency=.15
rmbLockLabel.TextColor3=Color3.fromRGB(245,245,255)
rmbLockLabel.Font=Enum.Font.GothamBold
rmbLockLabel.TextSize=14
rmbLockLabel.Visible=false
Instance.new('UICorner',rmbLockLabel).CornerRadius=UDim.new(0,7)

-- Choose the nearest enemy to the reticle inside FOV, without demanding an exact ray hit.
-- This also handles NPCs and character models whose heads are not raycast targets.
local function targetUnderMouse()
 local cam=workspace.CurrentCamera
 if not cam then return nil end
 local pointer=UIS.MouseBehavior==Enum.MouseBehavior.LockCenter
  and cam.ViewportSize/2 or UIS:GetMouseLocation()
 local best=nil
 local maxPixels=math.max(10,tonumber(state.fov) or 180)
 local closest=maxPixels
 for entity,_ in pairs(records) do
  local isNPC=entity:IsA('Model')
  local character=isNPC and entity or entity.Character
  local hum=character and character:FindFirstChildOfClass('Humanoid')
  local part=character and (character:FindFirstChild('Head') or character:FindFirstChild('HumanoidRootPart'))
  local valid=isNPC or (entity~=me and enemy(entity))
  if valid and character~=me.Character and hum and hum.Health>0 and part then
   local projected,visible=cam:WorldToViewportPoint(part.Position)
   if visible and projected.Z>0 then
    local diff=(Vector2.new(projected.X,projected.Y)-pointer).Magnitude
    if diff<closest then
     closest=diff
     best=character
    end
   end
  end
 end
 return best
end
UIS.InputBegan:Connect(function(input,processed)
 if input.UserInputType~=Enum.UserInputType.MouseButton2 then return end
 if panel.Visible or state.freecam or UIS:GetFocusedTextBox() or not state.rmbAimLock then return end
 rmbHeld=true
 rmbLockedPlayer=targetUnderMouse()
 addArenaLog(rmbLockedPlayer and ('RMB LOCK: '..rmbLockedPlayer.Name) or 'RMB LOCK: no player/NPC under cursor')
end)
UIS.InputEnded:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.MouseButton2 then
  rmbHeld=false
  rmbLockedPlayer=nil
  rmbLockLabel.Visible=false
 end
end)

local function update()
 Camera=workspace.CurrentCamera or Camera
 if not Camera then return end
 local center=Camera.ViewportSize/2
 local target=nil;local targetName=nil;local targetScore=state.fov
 local hue=(os.clock()*.13)%1
 local espColor=state.rainbow and Color3.fromHSV(hue,1,1) or Color3.fromRGB(255,45,35)
 crossH.Visible=state.crosshair;crossV.Visible=state.crosshair
 crossH.Size=UDim2.fromOffset(17,2)
 crossH.Position=UDim2.fromOffset(center.X-8.5,center.Y-1)
 crossV.Size=UDim2.fromOffset(2,17)
 crossV.Position=UDim2.fromOffset(center.X-1,center.Y-8.5)
 fovRing.Visible=state.fovCircle
 fovRing.Size=UDim2.fromOffset(state.fov*2,state.fov*2)
 fovRing.Position=UDim2.fromOffset(center.X,center.Y)
 radar.Visible=state.radar
 for _,dot in ipairs(radarDots) do dot.Visible=false end
 local radarIndex=0
 local myChar=me.Character
 local myRoot=myChar and myChar:FindFirstChild('HumanoidRootPart')
 for p,r in pairs(records) do
  local isNPC=p:IsA('Model')
  local c=isNPC and p or p.Character
  local hum=c and c:FindFirstChildOfClass('Humanoid')
  local root=c and (c:FindFirstChild('HumanoidRootPart') or c:FindFirstChild('Head'))
  local dist=(root and myRoot) and (root.Position-myRoot.Position).Magnitude or math.huge
  if not state.esp or not c or not hum or hum.Health<=0 or not root or (not isNPC and not enemy(p)) or dist>state.maxDistance then
   hide(r)
  else
   if not r.highlight.Parent and not r.highlight:IsDescendantOf(game) then
    -- Recreate a Highlight if its former character was destroyed on respawn.
    pcall(function() r.highlight.Parent=c end)
   elseif r.highlight.Parent~=c then r.highlight.Parent=c end
   r.highlight.Adornee=c;r.highlight.Enabled=true
   r.highlight.FillColor=espColor
   r.highlight.OutlineColor=state.rainbow and espColor or Color3.fromRGB(255,245,60)
   for _,line in ipairs(r.box) do line.Visible=false end
   if state.radar and myRoot and radarIndex<#radarDots then
    radarIndex=radarIndex+1
    local delta=myRoot.CFrame:VectorToObjectSpace(root.Position-myRoot.Position)
    local rx=math.clamp(delta.X/150,-1,1)*65
    local ry=math.clamp(delta.Z/150,-1,1)*65
    local dot=radarDots[radarIndex]
    dot.Position=UDim2.fromOffset(72+rx,72+ry)
    dot.BackgroundColor3=espColor
    dot.Visible=true
   end
   local pos,visible,depth=project(root.Position)
   r.tag.Visible=visible and depth>0
   if r.tag.Visible then
    local name=state.names and (isNPC and c.Name or p.DisplayName) or 'Target'
    local extra=(state.distance and (' | '..math.floor(dist)..'m') or '')
    local hp=(state.health and (' | '..math.floor(hum.Health)..'HP') or '')
    r.tag.Text=name..extra..hp
    r.tag.Position=UDim2.fromOffset(pos.X-85,pos.Y-75)
   end
   if state.boxes and visible and depth>0 then
    local top,topSeen,topZ=project(root.Position+Vector3.new(0,3,0))
    local bottom,bottomSeen,bottomZ=project(root.Position-Vector3.new(0,3,0))
    if topZ>0 and bottomZ>0 then
     local height=math.clamp(math.abs(bottom.Y-top.Y),12,900)
     local width=height*.5
     local left=pos.X-width/2;local right=pos.X+width/2
     local upper=top.Y;local lower=bottom.Y
     drawLine(r.box[1],Vector2.new(left,upper),Vector2.new(right,upper),2)
     drawLine(r.box[2],Vector2.new(right,upper),Vector2.new(right,lower),2)
     drawLine(r.box[3],Vector2.new(right,lower),Vector2.new(left,lower),2)
     drawLine(r.box[4],Vector2.new(left,lower),Vector2.new(left,upper),2)
    end
   end
   r.tracer.Visible=state.tracers and not isNPC and visible and depth>0
   if r.tracer.Visible then drawLine(r.tracer,Vector2.new(center.X,Camera.ViewportSize.Y),pos,2) end
   for _,line in ipairs(r.lines) do line.Visible=false end
   if state.skeleton then
    local pairsList=hum.RigType==Enum.HumanoidRigType.R6 and jointsR6 or jointsR15
    for i,pair in ipairs(pairsList) do
     local a=c:FindFirstChild(pair[1]);local b=c:FindFirstChild(pair[2]);local line=r.lines[i]
     if a and b and line then
      local av,_,az=project(a.Position);local bv,_,bz=project(b.Position)
      if az>0 and bz>0 then drawLine(line,av,bv,2) end
     end
    end
   end
   local head=c:FindFirstChild('Head') or root
   local hp,seen,z=project(head.Position)
   local score=(hp-center).Magnitude
   if state.aim and seen and z>0 and score<targetScore then
    targetScore=score;target=(state.aimPartHead and head or root);targetName=isNPC and c.Name or p.DisplayName
   end
  end
 end
 -- RMB holds a single player/NPC model selected on initial press.
 if rmbHeld then
  target=nil
  targetName=nil
  local character=rmbLockedPlayer
  local hum=character and character:FindFirstChildOfClass('Humanoid')
  local part=character and (character:FindFirstChild('Head') or character:FindFirstChild('HumanoidRootPart'))
  if character and character:IsDescendantOf(workspace) and hum and hum.Health>0 and part then
   target=part
   local p=Players:GetPlayerFromCharacter(character)
   targetName=p and p.DisplayName or character.Name
  else
   rmbLockedPlayer=nil
  end
 end
 rmbLockLabel.Visible=rmbHeld and target~=nil and not panel.Visible
 if rmbLockLabel.Visible then
  rmbLockLabel.Position=UDim2.fromOffset(center.X,center.Y+95)
  rmbLockLabel.Text='RMB LOCK  •  '..tostring(targetName)
 end
 targetLabel.Visible=state.targetInfo and target~=nil
 if targetLabel.Visible then
  targetLabel.Position=UDim2.fromOffset(center.X-125,center.Y+state.fov+12)
  targetLabel.Text='TARGET: '..tostring(targetName)..' | '..math.floor(targetScore)..'px'
 end
 if target and state.aim and not state.freecam and not rmbHeld and not panel.Visible then
  local from=Camera.CFrame.Position
  local goal=CFrame.lookAt(from,target.Position)
  Camera.CFrame=Camera.CFrame:Lerp(goal,state.smoothing)
 end
end
-- FREECAM: local spectator camera. No character teleportation or collisions.
-- U toggles it; WASD moves; Space/LeftControl ascend/descend; Shift boosts.
local freecamPosition, freecamPitch, freecamYaw
local freecamSavedType, freecamSavedSubject, freecamSavedMouse
local freecamSpeed=85
local freecamBoost=3
local freecamSensitivity=0.0025
local freecamHint=Instance.new('TextLabel',gui)
freecamHint.Name='FreecamHint'
freecamHint.AnchorPoint=Vector2.new(0.5,1)
freecamHint.Position=UDim2.new(0.5,0,1,-25)
freecamHint.Size=UDim2.fromOffset(620,30)
freecamHint.BackgroundColor3=Color3.fromRGB(12,25,57)
freecamHint.BackgroundTransparency=.15
freecamHint.TextColor3=Color3.fromRGB(244,249,255)
freecamHint.TextSize=14
freecamHint.Font=Enum.Font.GothamBold
freecamHint.ZIndex=15
freecamHint.Text='FREECAM | WASD - MOVE | SPACE / CTRL - UP / DOWN | SHIFT - BOOST | U - EXIT'
freecamHint.Visible=false
Instance.new('UICorner',freecamHint).CornerRadius=UDim.new(0,8)

setFreecam=function(enabled)
 enabled=not not enabled
 if state.freecam==enabled then return end
 local cam=workspace.CurrentCamera
 if not cam then return end
 state.freecam=enabled
 if enabled then
  freecamSavedType=cam.CameraType
  freecamSavedSubject=cam.CameraSubject
  freecamSavedMouse=UIS.MouseBehavior
  freecamPosition=cam.CFrame.Position
  freecamPitch,freecamYaw=cam.CFrame:ToOrientation()
  -- Use fixed camera ownership while in freecam; body stays where it is.
  cam.CameraType=Enum.CameraType.Scriptable
  rmbHeld=false
  rmbLockedPlayer=nil
  rmbLockLabel.Visible=false
  if not menuOpen then
   UIS.MouseBehavior=Enum.MouseBehavior.LockCenter
   UIS.MouseIconEnabled=false
  end
 else
  cam.CameraType=freecamSavedType or Enum.CameraType.Custom
  if freecamSavedSubject and freecamSavedSubject.Parent then
   cam.CameraSubject=freecamSavedSubject
  end
  UIS.MouseBehavior=menuOpen and Enum.MouseBehavior.Default or (freecamSavedMouse or Enum.MouseBehavior.Default)
  UIS.MouseIconEnabled=menuOpen or UIS.MouseBehavior~=Enum.MouseBehavior.LockCenter
 end
 freecamHint.Visible=enabled and not menuOpen
 addArenaLog('FREECAM: '..(enabled and 'ON' or 'OFF'))
end
RunService:BindToRenderStep('Portals_Freecam',Enum.RenderPriority.Camera.Value+30,function(dt)
 if not state.freecam then return end
 local cam=workspace.CurrentCamera
 if not cam then return end
 cam.CameraType=Enum.CameraType.Scriptable
 freecamHint.Visible=not menuOpen
 if menuOpen then return end
 UIS.MouseBehavior=Enum.MouseBehavior.LockCenter
 UIS.MouseIconEnabled=false
 local delta=UIS:GetMouseDelta()
 freecamYaw=freecamYaw-delta.X*freecamSensitivity
 freecamPitch=math.clamp(freecamPitch-delta.Y*freecamSensitivity,-math.rad(89),math.rad(89))
 local rotation=CFrame.fromOrientation(freecamPitch,freecamYaw,0)
 local forward=(UIS:IsKeyDown(Enum.KeyCode.W) and 1 or 0)-(UIS:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
 local strafe=(UIS:IsKeyDown(Enum.KeyCode.D) and 1 or 0)-(UIS:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
 local lift=(UIS:IsKeyDown(Enum.KeyCode.Space) and 1 or 0)-(UIS:IsKeyDown(Enum.KeyCode.LeftControl) and 1 or 0)
 local move=rotation.LookVector*forward+rotation.RightVector*strafe+Vector3.new(0,lift,0)
 if move.Magnitude>1 then move=move.Unit end
 local boost=(UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)) and freecamBoost or 1
 freecamPosition=freecamPosition+move*freecamSpeed*boost*math.min(dt,0.1)
 cam.CFrame=CFrame.new(freecamPosition)*rotation
 cam.Focus=cam.CFrame*CFrame.new(0,0,-30)
end)

RunService.RenderStepped:Connect(update)
-- Run after Roblox camera controls so the game camera cannot immediately overwrite RMB aim.
RunService:BindToRenderStep('Portals_RMB_Aim_Fix', Enum.RenderPriority.Camera.Value+10, function()
 if state.freecam or not rmbHeld or not state.rmbAimLock or panel.Visible then return end
 local character=rmbLockedPlayer
 if not character then return end
 local humanoid=character:FindFirstChildOfClass('Humanoid')
 local part=character:FindFirstChild('Head') or character:FindFirstChild('HumanoidRootPart')
 local camera=workspace.CurrentCamera
 if not camera or not part or not humanoid or humanoid.Health<=0 then return end
 local pos=camera.CFrame.Position
 if (part.Position-pos).Magnitude>0.05 then
  camera.CFrame=CFrame.lookAt(pos,part.Position)
 end
end)

UIS.InputBegan:Connect(function(input,processed)
 if input.KeyCode==Enum.KeyCode.RightShift then
  setMenuOpen(not menuOpen)
  addArenaLog('MENU: '..(menuOpen and 'OPEN' or 'CLOSED'))
  return
 end
 if input.KeyCode==Enum.KeyCode.B and not UIS:GetFocusedTextBox() then
  mouseUnlocked=not mouseUnlocked
  if not menuOpen then
   UIS.MouseBehavior=mouseUnlocked and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
   UIS.MouseIconEnabled=mouseUnlocked
  end
  addArenaLog('MOUSE: '..(mouseUnlocked and 'UNLOCKED' or 'LOCKED'))
  return
 end
 if processed or panel.Visible then return end
 if input.KeyCode==Enum.KeyCode.V then
  state.antiKatana=not state.antiKatana
  addArenaLog('ANTI-KATANA: '..(state.antiKatana and 'ON' or 'OFF'))
  refreshControls()
 elseif input.KeyCode==Enum.KeyCode.F8 then
  state.logViewer=not state.logViewer
  refreshControls()
 elseif input.KeyCode==Enum.KeyCode.U then
  setFreecam(not state.freecam)
  refreshControls()
 elseif input.KeyCode==Enum.KeyCode.F6 then
  state.aim=not state.aim
  refreshControls()

 elseif input.KeyCode==Enum.KeyCode.O then
  state.oneTap=not state.oneTap
  refreshControls()
 elseif input.KeyCode==Enum.KeyCode.Z then
  state.speedX1000=not state.speedX1000
  addArenaLog('CUSTOM SPEED ('..SPEED..'): '..(state.speedX1000 and 'ON' or 'OFF'))
  refreshControls()
 elseif input.KeyCode==Enum.KeyCode.X then
  state.jumpX100=not state.jumpX100
  addArenaLog('CUSTOM JUMP ('..JUMP..'): '..(state.jumpX100 and 'ON' or 'OFF'))
  refreshControls()
 end
end)

-- Flight controller for local development/testing.
local flyRoot, flyHum, flyAttachment, flyVelocity, flyOrientation, oldRotate
local function clearFlight()
 if flyVelocity then flyVelocity:Destroy() end
 if flyOrientation then flyOrientation:Destroy() end
 if flyAttachment then flyAttachment:Destroy() end
 if flyHum and flyHum.Parent then flyHum.AutoRotate=oldRotate end
 flyRoot,flyHum,flyAttachment,flyVelocity,flyOrientation=nil,nil,nil,nil,nil
end
local function setFlight(enabled)
 clearFlight()
 state.fly=enabled
 refreshControls()
end
resetFlight=setFlight
UIS.InputBegan:Connect(function(input,processed)
 if not processed and not panel.Visible and input.KeyCode==Enum.KeyCode.T then setFlight(not state.fly) end
end)
me.CharacterRemoving:Connect(function() setFlight(false) end)
RunService.Heartbeat:Connect(function()
 if not state.fly then return end
 local c=me.Character
 local root=c and c:FindFirstChild('HumanoidRootPart')
 local hum=c and c:FindFirstChildOfClass('Humanoid')
 local cam=workspace.CurrentCamera
 if not root or not hum or hum.Health<=0 or not cam then setFlight(false);return end
 if flyRoot~=root then
  clearFlight()
  flyRoot,flyHum=root,hum
  oldRotate=hum.AutoRotate
  hum.AutoRotate=false
  flyAttachment=Instance.new('Attachment',root)
  flyVelocity=Instance.new('LinearVelocity')
  flyVelocity.Attachment0=flyAttachment
  flyVelocity.RelativeTo=Enum.ActuatorRelativeTo.World
  flyVelocity.MaxForce=math.huge
  flyVelocity.VectorVelocity=Vector3.zero
  flyVelocity.Parent=root
  flyOrientation=Instance.new('AlignOrientation')
  flyOrientation.Mode=Enum.OrientationAlignmentMode.OneAttachment
  flyOrientation.Attachment0=flyAttachment
  flyOrientation.MaxTorque=math.huge
  flyOrientation.Responsiveness=25
  flyOrientation.Parent=root
 end
 local direction=Vector3.zero
 if not UIS:GetFocusedTextBox() and not panel.Visible then
  local function down(k) return UIS:IsKeyDown(k) end
  if down(Enum.KeyCode.W) then direction+=cam.CFrame.LookVector end
  if down(Enum.KeyCode.S) then direction-=cam.CFrame.LookVector end
  if down(Enum.KeyCode.D) then direction+=cam.CFrame.RightVector end
  if down(Enum.KeyCode.A) then direction-=cam.CFrame.RightVector end
  if down(Enum.KeyCode.Space) then direction+=Vector3.yAxis end
  if down(Enum.KeyCode.LeftControl) then direction-=Vector3.yAxis end
 end
 local speed=UIS:IsKeyDown(Enum.KeyCode.LeftShift) and state.flyBoost or state.flySpeed
 flyVelocity.VectorVelocity=direction.Magnitude>0 and direction.Unit*speed or Vector3.zero
 local look=cam.CFrame.LookVector
 local flat=Vector3.new(look.X,0,look.Z)
 if flat.Magnitude>.001 then flyOrientation.CFrame=CFrame.lookAt(Vector3.zero,flat) end
end)

-- Local collision toggle for development/testing.
local savedCollisions={}
local function setNoclip(enabled)
 state.noclip=enabled
 refreshControls()
 if not enabled then
  for part,original in pairs(savedCollisions) do
   if part.Parent then part.CanCollide=original end
  end
  table.clear(savedCollisions)
 end
end
resetNoclip=setNoclip
UIS.InputBegan:Connect(function(input,processed)
 if not processed and not panel.Visible and input.KeyCode==Enum.KeyCode.N then setNoclip(not state.noclip) end
end)
me.CharacterRemoving:Connect(function() setNoclip(false) end)
RunService.PreSimulation:Connect(function()
 if not state.noclip then return end
 local c=me.Character
 local hum=c and c:FindFirstChildOfClass('Humanoid')
 if not hum or hum.Health<=0 then setNoclip(false);return end
 for _,part in ipairs(c:GetDescendants()) do
  if part:IsA('BasePart') then
   if savedCollisions[part]==nil then savedCollisions[part]=part.CanCollide end
   part.CanCollide=false
  end
 end
end)

-- Extra overlays and local movement/camera settings.
local Lighting=game:GetService('Lighting')
local originalLighting={Brightness=Lighting.Brightness,ClockTime=Lighting.ClockTime,
 Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,
 FogEnd=Lighting.FogEnd}
local stats=Instance.new('TextLabel',gui)
stats.Size=UDim2.fromOffset(400,42)
stats.Position=UDim2.new(0.5,-200,0,8)
stats.BackgroundColor3=Color3.fromRGB(18,22,34)
stats.BackgroundTransparency=.25
stats.TextColor3=Color3.new(1,1,1)
stats.TextSize=14
stats.Visible=true
stats.ZIndex=60
stats.Font=Enum.Font.GothamBold
Instance.new('UICorner',stats).CornerRadius=UDim.new(0,9)
local previousHumanoid=nil
local originalWalk,originalJump
local measuredFPS=0
local smoothFrameTime=nil
RunService.RenderStepped:Connect(function(dt)
 if dt>0 then
  -- Updates every rendered frame; smoothing limits visual jitter without a half-second delay.
  smoothFrameTime=smoothFrameTime and (smoothFrameTime*0.75+dt*0.25) or dt
  measuredFPS=math.floor(1/smoothFrameTime+0.5)
 end
 stats.Visible=state.fps or state.coordinates
 if stats.Visible then
  local bits={}
  if state.fps then table.insert(bits,'FPS: '..measuredFPS) end
  if state.coordinates then
   local c=me.Character
   local root=c and c:FindFirstChild('HumanoidRootPart')
   if root then
    local p=root.Position
    table.insert(bits,string.format('XYZ: %.1f, %.1f, %.1f',p.X,p.Y,p.Z))
   end
  end
  stats.Text=table.concat(bits,'  |  ')
 end
 local cam=workspace.CurrentCamera
 if cam and state.shoulderCamera then cam.FieldOfView=state.cameraFov end
 local c=me.Character
 local hum=c and c:FindFirstChildOfClass('Humanoid')
 if hum then
  if hum~=previousHumanoid then
   previousHumanoid=hum
   originalWalk=hum.WalkSpeed
   originalJump=hum.JumpPower
  end
  if state.speedX1000 or state.autoSprint then
   local desiredSpeed=state.speedX1000 and SPEED or state.walkSpeed
   if hum.WalkSpeed~=desiredSpeed then hum.WalkSpeed=desiredSpeed end
  end
  if state.jumpX100 then
   hum.UseJumpPower=true
   local desiredJump=JUMP
   if hum.JumpPower~=desiredJump then hum.JumpPower=desiredJump end
  end
 end
 if state.fullbright then
  Lighting.Brightness=3
  Lighting.ClockTime=12
  Lighting.Ambient=Color3.new(1,1,1)
  Lighting.OutdoorAmbient=Color3.new(1,1,1)
 else
  Lighting.Brightness=originalLighting.Brightness
  Lighting.ClockTime=originalLighting.ClockTime
  Lighting.Ambient=originalLighting.Ambient
  Lighting.OutdoorAmbient=originalLighting.OutdoorAmbient
 end
 Lighting.FogEnd=state.noFog and 1000000 or originalLighting.FogEnd
end)

-- Shooter extras: client-side HUD/feedback only; do not change server damage.
local extraLayer=Instance.new('Frame',gui)
extraLayer.Name='ShooterExtras'
extraLayer.Size=UDim2.fromScale(1,1)
extraLayer.BackgroundTransparency=1
extraLayer.ZIndex=5
local function extraText(width,height,position,size)
 local t=Instance.new('TextLabel',extraLayer)
 t.Size=UDim2.fromOffset(width,height)
 t.Position=position
 t.BackgroundColor3=Color3.fromRGB(16,20,30)
 t.BackgroundTransparency=.3
 t.TextColor3=Color3.fromRGB(235,245,255)
 t.Font=Enum.Font.GothamBold
 t.TextSize=size or 13
 t.Visible=false
 return t
end
local infoLabel=extraText(350,86,UDim2.new(0.5,-175,1,-104),13)
local warnLabel=extraText(300,38,UDim2.new(0.5,-150,0.2,0),20)
warnLabel.TextColor3=Color3.fromRGB(255,90,90)
warnLabel.BackgroundTransparency=.6
local toolLabel=extraText(230,27,UDim2.new(1,-240,1,-40),12)
local hitLabel=extraText(65,65,UDim2.new(.5,-32,.5,-32),32)
hitLabel.BackgroundTransparency=1
hitLabel.Text='×'
local aimMark=extraText(90,24,UDim2.new(.5,-45,.5,60),12)
aimMark.Text='LOCKED'
aimMark.TextColor3=Color3.fromRGB(255,100,100)
local scopeLines={}
for i=1,4 do
 local f=Instance.new('Frame',extraLayer)
 f.BackgroundColor3=Color3.fromRGB(190,220,245)
 f.BackgroundTransparency=.4
 f.BorderSizePixel=0
 scopeLines[i]=f
end
local dot=Instance.new('Frame',extraLayer)
dot.Size=UDim2.fromOffset(4,4)
dot.AnchorPoint=Vector2.new(.5,.5)
dot.BackgroundColor3=Color3.fromRGB(80,255,160)
Instance.new('UICorner',dot).CornerRadius=UDim.new(1,0)
local flash=Instance.new('Frame',extraLayer)
flash.Size=UDim2.fromScale(1,1)
flash.BackgroundColor3=Color3.fromRGB(235,30,30)
flash.BorderSizePixel=0
flash.BackgroundTransparency=1
flash.ZIndex=0
local clickTime=-100
local lastHit=-100
local damageTime=-100
local healthPrev=nil
local healthObject=nil
local sound=Instance.new('Sound',gui)
sound.SoundId='rbxasset://sounds/impact_water.mp3'
sound.Volume=.25
local function centerRay(distance)
 local cam=workspace.CurrentCamera
 if not cam then return nil end
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={me.Character}
 params.IgnoreWater=true
 return workspace:Raycast(cam.CFrame.Position,cam.CFrame.LookVector*(distance or 600),params)
end
UIS.InputBegan:Connect(function(input,processed)
 if processed or input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
 clickTime=os.clock()
 local result=centerRay(600)
 if result and result.Instance then
  local model=result.Instance:FindFirstAncestorOfClass('Model')
  local hum=model and model:FindFirstChildOfClass('Humanoid')
  if hum and hum.Health>0 and model~=me.Character then
   lastHit=os.clock()
   if state.hitSound then pcall(function() sound:Play() end) end
  end
 end
end)
local shoulderPrevious=nil
RunService.RenderStepped:Connect(function()
 local cam=workspace.CurrentCamera
 if not cam then return end
 local now=os.clock()
 local view=cam.ViewportSize
 local x,y=view.X/2,view.Y/2
 -- Default crosshair remains the existing two frame segments.
 local movement=me.Character and me.Character:FindFirstChild('HumanoidRootPart')
 local velocity=movement and movement.AssemblyLinearVelocity.Magnitude or 0
 local spread=state.dynamicCrosshair and math.min(12,velocity*.16) or 0
 local pulse=state.shotPulse and math.max(0,1-(now-clickTime)*5)*10 or 0
 local gap=state.crosshairGap+spread+pulse
 local size=state.crosshairSize
 local color=state.crosshairRainbow and Color3.fromHSV((now*.4)%1,1,1) or Color3.fromRGB(80,255,160)
 crossH.Visible=state.crosshair
 crossV.Visible=state.crosshair
 crossH.Size=UDim2.fromOffset(size,2)
 crossV.Size=UDim2.fromOffset(2,size)
 crossH.Position=UDim2.fromOffset(x-size/2,y+gap)
 crossV.Position=UDim2.fromOffset(x+gap,y-size/2)
 crossH.BackgroundColor3=color
 crossV.BackgroundColor3=color
 dot.Visible=state.centerDot
 dot.Position=UDim2.fromOffset(x,y)
 dot.BackgroundColor3=color
 for i,f in ipairs(scopeLines) do
  f.Visible=state.sniperLines
  if i<=2 then
   f.Size=UDim2.fromOffset(1,math.max(10,view.Y*.12))
   f.Position=UDim2.fromOffset(x,i==1 and y-110 or y+60)
  else
   f.Size=UDim2.fromOffset(math.max(10,view.X*.08),1)
   f.Position=UDim2.fromOffset(i==3 and x-145 or x+65,y)
  end
 end
 hitLabel.Visible=state.hitmarker and now-lastHit<.2
 aimMark.Visible=state.aimIndicator and (state.aim or state.hardAim) and targetLabel.Visible
 local char=me.Character
 local hum=char and char:FindFirstChildOfClass('Humanoid')
 if hum~=healthObject then healthPrev=hum and hum.Health;healthObject=hum end
 if hum then
  if healthPrev and hum.Health<healthPrev then damageTime=now end
  healthPrev=hum.Health
 end
 warnLabel.Visible=state.lowHealth and hum~=nil and hum.Health>0 and hum.Health/hum.MaxHealth<=.3
 if warnLabel.Visible then warnLabel.Text='LOW HEALTH  '..math.ceil(hum.Health)..' HP' end
 flash.BackgroundTransparency=state.damageFlash and (1-math.max(0,1-(now-damageTime)*2)*.25) or 1
 local fields={}
 if state.enemyCounter or state.nearestEnemy then
  local count,nearest=0,math.huge
  for _,p in ipairs(Players:GetPlayers()) do
   if enemy(p) and p.Character then
    local e=p.Character:FindFirstChild('HumanoidRootPart')
    local h=p.Character:FindFirstChildOfClass('Humanoid')
    if e and h and h.Health>0 then
     count+=1
     if movement then nearest=math.min(nearest,(e.Position-movement.Position).Magnitude) end
    end
   end
  end
  if state.enemyCounter then table.insert(fields,'ENEMIES: '..count) end
  if state.nearestEnemy then table.insert(fields,'NEAREST: '..(nearest<math.huge and math.floor(nearest)..' studs' or '--')) end
 end
 if state.speedometer then table.insert(fields,'SPEED: '..math.floor(velocity)..' studs/s') end
 if state.altitude and movement then table.insert(fields,'ALT: '..math.floor(movement.Position.Y)) end
 if state.compass then
  local v=cam.CFrame.LookVector
  local az=(math.deg(math.atan2(v.X,-v.Z))+360)%360
  table.insert(fields,'BEARING: '..math.floor(az)..'°')
 end
 infoLabel.Visible=#fields>0
 infoLabel.Text=table.concat(fields,'  |  ')
 local equipped=char and char:FindFirstChildOfClass('Tool')
 toolLabel.Visible=state.weaponLabel and equipped~=nil
 if toolLabel.Visible then toolLabel.Text='TOOL: '..equipped.Name end
 if hum then
  if shoulderPrevious==nil then shoulderPrevious=hum.CameraOffset end
  hum.CameraOffset=state.shoulderCamera and Vector3.new(2,1,0) or shoulderPrevious
 end
 if state.autoSprint and hum and hum.Health>0 and hum.MoveDirection.Magnitude>.05 and not state.fly then
  hum.WalkSpeed=state.speedX1000 and SPEED or math.max(state.walkSpeed,28)
 end
end)
-- ONE TAP: one-click camera snap towards a visible target. Client-side only.
-- Does not fire a weapon or change server-authoritative health/damage.
local lastOneTap=0
UIS.InputBegan:Connect(function(input,processed)
 if processed or panel.Visible or not (state.oneTap or state.wallbang) then return end
 if input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
 local now=os.clock()
 if now-lastOneTap<0.12 then return end
 local cam=workspace.CurrentCamera
 if not cam then return end
 local center=cam.ViewportSize/2
 local bestPart=nil
 local bestModel=nil
 local bestScore=state.fov
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={me.Character}
 params.IgnoreWater=true
 for subject,_ in pairs(records) do
  local isNPC=subject:IsA('Model')
  if isNPC or enemy(subject) then
   local model=isNPC and subject or subject.Character
   local hum=model and model:FindFirstChildOfClass('Humanoid')
   local root=model and (model:FindFirstChild('HumanoidRootPart') or model:FindFirstChild('Head'))
   local head=model and model:FindFirstChild('Head')
   if hum and hum.Health>0 and root and head and (root.Position-cam.CFrame.Position).Magnitude<=state.maxDistance then
    local point,visible=cam:WorldToViewportPoint(head.Position)
    local score=(Vector2.new(point.X,point.Y)-center).Magnitude
    if visible and point.Z>0 and score<bestScore then
     local delta=head.Position-cam.CFrame.Position
     local sight=workspace:Raycast(cam.CFrame.Position,delta,params)
     if state.wallbang or not sight or sight.Instance:IsDescendantOf(model) then
      bestPart=head
      bestModel=model
      bestScore=score
     end
    end
   end
  end
 end
 if bestPart then
  lastOneTap=now
  cam.CFrame=CFrame.lookAt(cam.CFrame.Position,bestPart.Position)
  -- Server-controlled damage is available only when the game's developer
  -- installs ArenaWallbangServer.lua and explicitly authorizes the player.
  if state.wallbang and bestModel then
   local remote=game:GetService('ReplicatedStorage'):FindFirstChild('ArenaWallbangShot')
   if remote and remote:IsA('RemoteEvent') then remote:FireServer(bestModel) end
  end
 end
end)
-- MEGA HIT: optional client-side physical impulse on a movable BasePart.
-- This does not alter server-authoritative damage or knockback.
local megaHitCooldown=0
UIS.InputBegan:Connect(function(input,processed)
 if processed or not state.megaHit or input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
 if os.clock()-megaHitCooldown<0.35 then return end
 local character=me.Character
 local root=character and character:FindFirstChild('HumanoidRootPart')
 local cam=workspace.CurrentCamera
 if not root or not cam then return end
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={character}
 params.IgnoreWater=true
 local result=workspace:Raycast(cam.CFrame.Position,cam.CFrame.LookVector*25,params)
 if not result then return end
 local hit=result.Instance
 if not hit:IsA('BasePart') or hit.Anchored then return end
 if (hit.Position-root.Position).Magnitude>30 then return end
 megaHitCooldown=os.clock()
 local direction=cam.CFrame.LookVector+Vector3.new(0,0.3,0)
 pcall(function() hit:ApplyImpulse(direction.Unit*1000000) end)
end)

-- Bottom-right client log viewer (recent user actions + LogService messages).
local logService=game:GetService('LogService')
local logBox=Instance.new('Frame')
logBox.Name='ArenaLiveLogs'
logBox.AnchorPoint=Vector2.new(1,1)
logBox.Position=UDim2.new(1,-12,1,-12)
logBox.Size=UDim2.fromOffset(370,188)
logBox.BackgroundColor3=Color3.fromRGB(9,18,36)
logBox.BackgroundTransparency=.10
logBox.BorderSizePixel=0
logBox.ZIndex=35
logBox.Parent=gui
Instance.new('UICorner',logBox).CornerRadius=UDim.new(0,9)
local outline=Instance.new('UIStroke',logBox)
outline.Color=Color3.fromRGB(51,135,236)
outline.Transparency=.3
local logTitle=Instance.new('TextLabel')
logTitle.Parent=logBox
logTitle.Size=UDim2.new(1,-14,0,25)
logTitle.Position=UDim2.fromOffset(7,3)
logTitle.BackgroundTransparency=1
logTitle.Text='LIVE LOGS  |  L hide/show'
logTitle.TextColor3=Color3.fromRGB(234,243,255)
logTitle.Font=Enum.Font.GothamBold
logTitle.TextSize=12
logTitle.TextXAlignment=Enum.TextXAlignment.Left
logTitle.ZIndex=36
local logScroll=Instance.new('ScrollingFrame')
logScroll.Parent=logBox
logScroll.Position=UDim2.fromOffset(8,30)
logScroll.Size=UDim2.new(1,-16,1,-38)
logScroll.BackgroundTransparency=1
logScroll.BorderSizePixel=0
logScroll.ScrollBarThickness=3
logScroll.ScrollBarImageColor3=Color3.fromRGB(80,160,255)
logScroll.ZIndex=36
local logText=Instance.new('TextLabel')
logText.Parent=logScroll
logText.BackgroundTransparency=1
logText.Size=UDim2.new(1,-7,0,150)
logText.Font=Enum.Font.Code
logText.TextColor3=Color3.fromRGB(204,227,252)
logText.TextSize=11
logText.TextXAlignment=Enum.TextXAlignment.Left
logText.TextYAlignment=Enum.TextYAlignment.Top
logText.TextWrapped=true
logText.Text=''
logText.ZIndex=37
local logLines={}
addArenaLog=function(message)
 local clean=tostring(message):gsub('[\r\n]+',' ')
 if #clean>160 then clean=clean:sub(1,157)..'...' end
 local timestamp=os.date('%H:%M:%S')
 table.insert(logLines,'['..timestamp..'] '..clean)
 while #logLines>65 do table.remove(logLines,1) end
 logText.Text=table.concat(logLines,'\n')
 local height=math.max(150,#logLines*27)
 logText.Size=UDim2.new(1,-7,0,height)
 logScroll.CanvasSize=UDim2.fromOffset(0,height)
 logScroll.CanvasPosition=Vector2.new(0,math.max(0,height-logScroll.AbsoluteWindowSize.Y))
end
logService.MessageOut:Connect(function(message,kind)
 local prefix=(kind==Enum.MessageType.MessageError and 'ERROR')
  or (kind==Enum.MessageType.MessageWarning and 'WARN') or 'OUTPUT'
 addArenaLog(prefix..': '..message)
end)
RunService.RenderStepped:Connect(function()
 logBox.Visible=state.logViewer and not menuOpen
end)
addArenaLog('PORTALS HUD v3: PlayerGui loaded; RightShift menu; B mouse')

-- ANTI-KATANA: a local knockback limiter against nearby katana-wielding characters.
-- It does NOT prevent server-authoritative damage or guarantee protection.
local lastKatanaWarning=0
local katanaNames={'katana','катана'}
local function nearbyKatana(root)
 for _,player in ipairs(Players:GetPlayers()) do
  if player~=me and enemy(player) then
   local ch=player.Character
   local otherRoot=ch and ch:FindFirstChild('HumanoidRootPart')
   if otherRoot and (otherRoot.Position-root.Position).Magnitude<20 then
    for _,item in ipairs(ch:GetChildren()) do
     if item:IsA('Tool') then
      local toolName=item.Name:lower()
      for _,name in ipairs(katanaNames) do
       if toolName:find(name,1,true) then return true end
      end
     end
    end
   end
  end
 end
 return false
end
RunService.Heartbeat:Connect(function()
 if not state.antiKatana or state.fly then return end
 local ch=me.Character
 local root=ch and ch:FindFirstChild('HumanoidRootPart')
 local hum=ch and ch:FindFirstChildOfClass('Humanoid')
 if not root or not hum or hum.Health<=0 or not nearbyKatana(root) then return end
 local velocity=root.AssemblyLinearVelocity
 local flat=Vector3.new(velocity.X,0,velocity.Z)
 if flat.Magnitude>80 then
  local reduced=flat.Unit*math.min(flat.Magnitude,35)
  root.AssemblyLinearVelocity=Vector3.new(reduced.X,math.clamp(velocity.Y,-35,55),reduced.Z)
  if os.clock()-lastKatanaWarning>1.5 then
   lastKatanaWarning=os.clock()
   addArenaLog('ANTI-KATANA: local knockback reduced')
  end
 end
end)

-- WALLBANG hotkey; does not alter weapon/server health by itself.
UIS.InputBegan:Connect(function(input,processed)
 if processed or panel.Visible then return end
 if input.KeyCode==Enum.KeyCode.P then
  state.wallbang=not state.wallbang
  refreshControls()
 end
end)



-- PORTALS profile notes: the game's built-in portals are not replaced.
-- This file does not modify the game's weapon damage, hit validation, or server state.
-- Some overlays depend on standard Roblox character rigs and may not work on custom avatars.
task.defer(function()
 if type(addArenaLog)=='function' then
  addArenaLog('PORTALS PROFILE: RMB hold locks player or NPC; K unused; native bindings retained')
 end
end)


-- PORTALS experimental movement fallback.
-- Some experiences use a custom controller that ignores Humanoid.WalkSpeed/JumpPower.
-- This fallback applies local assembly velocity; authoritative server motion may override it.
local movementJumpRequested = false
local movementJumpLast = 0
UIS.JumpRequest:Connect(function()
 if state.jumpX100 and not panel.Visible and not state.fly then
  movementJumpRequested = true
 end
end)
RunService.Heartbeat:Connect(function()
 if state.fly or panel.Visible then return end
 local char = me.Character
 local hum = char and char:FindFirstChildOfClass('Humanoid')
 local root = char and char:FindFirstChild('HumanoidRootPart')
 if not hum or not root or hum.Health <= 0 then return end
 local vel = root.AssemblyLinearVelocity
 if state.speedX1000 and hum.MoveDirection.Magnitude > 0.01 then
  local desired = hum.MoveDirection.Unit * SPEED
  root.AssemblyLinearVelocity = Vector3.new(desired.X, vel.Y, desired.Z)
  vel = root.AssemblyLinearVelocity
 end
 if movementJumpRequested then
  movementJumpRequested = false
  local now = os.clock()
  if now-movementJumpLast > .3 and state.jumpX100 then
   movementJumpLast = now
   root.AssemblyLinearVelocity = Vector3.new(vel.X, JUMP, vel.Z)
  end
 end
end)


-- 61: Experimental client-side infinite ammunition.
-- Only affects replicated local Tool counters/attributes. PORTALS can keep
-- ammunition in private weapon controllers or server-side, in which case
-- this feature cannot override its authoritative ammunition.
local ammoNames = {
 ammo=true, ammunition=true, bullets=true, currentammo=true,
 clip=true, mag=true, magazine=true, reserveammo=true,
 storedammo=true, totalammo=true
}
local function isAmmoName(name)
 local normal = string.lower(name):gsub('[^%a]','')
 return ammoNames[normal] == true
end
local function replenishTool(tool)
 if not tool or not tool:IsA('Tool') then return false end
 local changed=false
 for _,inst in ipairs(tool:GetDescendants()) do
  if (inst:IsA('IntValue') or inst:IsA('NumberValue')) and isAmmoName(inst.Name) then
   if inst.Value < 9999 then inst.Value=9999; changed=true end
  end
 end
 for name,value in pairs(tool:GetAttributes()) do
  if isAmmoName(name) and type(value)=='number' and value < 9999 then
   tool:SetAttribute(name,9999)
   changed=true
  end
 end
 return changed
end
local ammoLastLog=0
local ammoLastChange=0
RunService.Heartbeat:Connect(function()
 if not state.infiniteAmmo then return end
 local char=me.Character
 if not char then return end
 local tool=char:FindFirstChildOfClass('Tool')
 if tool and replenishTool(tool) then
  ammoLastChange=os.clock()
  if ammoLastChange-ammoLastLog>5 then
   ammoLastLog=ammoLastChange
   addArenaLog('INFINITE AMMO: local ammo values updated ('..tool.Name..')')
  end
 end
end)
UIS.InputBegan:Connect(function(input,processed)
 if processed or panel.Visible then return end
 if input.KeyCode==Enum.KeyCode.I then
  state.infiniteAmmo=not state.infiniteAmmo
  refreshControls()
  addArenaLog('INFINITE AMMO: '..(state.infiniteAmmo and 'ON' or 'OFF')..' (client counters only)')
 end
end)


-- 67: HEAD-ONLY MACRO PEEK (M).
-- Local short peek (1.5 studs), one attempt to fire at a visible Head,
-- restore original facing and move back. The game's server controls damage.
-- Will not target a torso/root when Head is absent.
local macroPeekBusy=false
local macroPeekStep=1.5
local macroPeekDuration=.14
local macroPeekStatus=Instance.new('TextLabel',gui)
macroPeekStatus.Name='MacroPeekStatus'
macroPeekStatus.Size=UDim2.fromOffset(310,32)
macroPeekStatus.Position=UDim2.new(.5,-155,1,-95)
macroPeekStatus.BackgroundColor3=Color3.fromRGB(10,32,68)
macroPeekStatus.BackgroundTransparency=.18
macroPeekStatus.TextColor3=Color3.fromRGB(240,248,255)
macroPeekStatus.Font=Enum.Font.GothamBold
macroPeekStatus.TextSize=14
macroPeekStatus.Visible=false
macroPeekStatus.ZIndex=45
Instance.new('UICorner',macroPeekStatus).CornerRadius=UDim.new(0,8)
local function findVisibleHeadForPeek(cam, character)
 local center=cam.ViewportSize/2
 local bestPart, bestScore=nil, tonumber(state.fov) or 180
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={character}
 params.IgnoreWater=true
 for subject in pairs(records) do
  local npc=subject:IsA('Model')
  if npc or enemy(subject) then
   local model=npc and subject or subject.Character
   if model and model~=character then
    local hum=model:FindFirstChildOfClass('Humanoid')
    local head=model:FindFirstChild('Head')
    if hum and hum.Health>0 and head and head:IsA('BasePart') then
     local v,visible=cam:WorldToViewportPoint(head.Position)
     local score=(Vector2.new(v.X,v.Y)-center).Magnitude
     if visible and v.Z>0 and score<bestScore and (head.Position-cam.CFrame.Position).Magnitude<=state.maxDistance then
      local ray=head.Position-cam.CFrame.Position
      local hit=workspace:Raycast(cam.CFrame.Position,ray,params)
      if not hit or hit.Instance:IsDescendantOf(model) then
       bestPart=head
       bestScore=score
      end
     end
    end
   end
  end
 end
 return bestPart
end
local function startMacroPeek()
 if macroPeekBusy or not state.macroPeek or panel.Visible or state.freecam or state.fly then return end
 local char=me.Character
 local root=char and char:FindFirstChild('HumanoidRootPart')
 local hum=char and char:FindFirstChildOfClass('Humanoid')
 local cam=workspace.CurrentCamera
 if not char or not root or not hum or hum.Health<=0 or not cam then return end
 macroPeekBusy=true
 task.spawn(function()
  local originalRoot=root.CFrame
  local originalCamera=cam.CFrame
  local oldAim=state.aim
  local oldAutoRotate=hum.AutoRotate
  state.aim=false
  hum.AutoRotate=false
  local function shouldStop()
   return panel.Visible or state.freecam or not root.Parent or not hum.Parent or hum.Health<=0
  end
  local function moveTo(goal,seconds)
   local start=root.CFrame
   local begin=os.clock()
   repeat
    if shouldStop() then return false end
    local alpha=math.clamp((os.clock()-begin)/seconds,0,1)
    root.CFrame=start:Lerp(goal,alpha)
    RunService.Heartbeat:Wait()
   until os.clock()-begin>=seconds
   if not shouldStop() then root.CFrame=goal end
   return true
  end
  local ok,err=pcall(function()
   local forward=originalRoot.LookVector
   local rayParams=RaycastParams.new()
   rayParams.FilterType=Enum.RaycastFilterType.Exclude
   rayParams.FilterDescendantsInstances={char}
   local obstacle=workspace:Raycast(root.Position,forward*(macroPeekStep+0.6),rayParams)
   if obstacle and obstacle.Distance < macroPeekStep+0.3 then
    macroPeekStatus.Text='PEEK: WALL IN FRONT'
    macroPeekStatus.Visible=true
    addArenaLog('MACRO PEEK: blocked forward')
    return
   end
   macroPeekStatus.Text='PEEK: FORWARD'
   macroPeekStatus.Visible=true
   if not moveTo(originalRoot + forward*macroPeekStep,macroPeekDuration) then return end
   task.wait(.04)
   if shouldStop() then return end
   local head=findVisibleHeadForPeek(cam,char)
   if head and head.Parent then
    macroPeekStatus.Text='PEEK: HEAD LOCK'
    cam.CFrame=CFrame.lookAt(cam.CFrame.Position,head.Position)
    -- Activate only the equipped tool via the normal Roblox tool API.
    -- Cannot guarantee a hit, server damage, or one-shot elimination.
    local tool=char:FindFirstChildOfClass('Tool')
    if tool then
     pcall(function() tool:Activate() end)
     addArenaLog('MACRO PEEK: fired at HEAD ('..head.Parent.Name..')')
    else
     addArenaLog('MACRO PEEK: no equipped Tool; head aimed only')
    end
   else
    macroPeekStatus.Text='PEEK: NO VISIBLE HEAD'
    addArenaLog('MACRO PEEK: no unobstructed head in FOV')
   end
   task.wait(.11)
  end)
  -- Restore position and facing even when a target was not acquired.
  macroPeekStatus.Text='PEEK: RETURN'
  if root.Parent and hum.Health>0 then
   pcall(function() moveTo(originalRoot,macroPeekDuration) end)
   root.CFrame=originalRoot
  end
  if cam.Parent then cam.CFrame=originalCamera end
  if hum.Parent then hum.AutoRotate=oldAutoRotate end
  state.aim=oldAim
  if not ok then addArenaLog('MACRO PEEK ERROR: '..tostring(err)) end
  task.wait(.15)
  macroPeekStatus.Visible=false
  macroPeekBusy=false
 end)
end
UIS.InputBegan:Connect(function(input,processed)
 if processed or UIS:GetFocusedTextBox() then return end
 if input.KeyCode==Enum.KeyCode.M and not UIS:IsKeyDown(Enum.KeyCode.LeftAlt) and not UIS:IsKeyDown(Enum.KeyCode.RightAlt) then startMacroPeek() end
end)

-- (68) CLIENT-ONLY SCOUT DRONES
-- These are local visual representations. They cannot scout unexplored streamed areas,
-- reveal server-hidden entities or affect other players in PORTALS/RIVALS.
local scoutFolder=Instance.new('Folder')
scoutFolder.Name='LocalScoutDrones'
scoutFolder.Parent=workspace
local scoutDrones={}
local scoutAssignments={} -- up to six target models, two drones per target
local spottedMarkers={}
local scoutClock=0
local scanClock=0
local scoutStatus=Instance.new('TextLabel')
scoutStatus.Name='ScoutStatus'
scoutStatus.AnchorPoint=Vector2.new(0.5,0)
scoutStatus.Position=UDim2.new(.5,0,0,8)
scoutStatus.Size=UDim2.fromOffset(320,27)
scoutStatus.BackgroundColor3=Color3.fromRGB(8,23,39)
scoutStatus.BackgroundTransparency=.2
scoutStatus.TextColor3=Color3.fromRGB(125,222,255)
scoutStatus.Font=Enum.Font.GothamBold
scoutStatus.TextSize=13
scoutStatus.ZIndex=25
scoutStatus.Visible=false
scoutStatus.Parent=gui
Instance.new('UICorner',scoutStatus).CornerRadius=UDim.new(0,7)
local function buildScout(index)
 local part=Instance.new('Part')
 part.Name='Scout_'..index
 part.Shape=Enum.PartType.Ball
 part.Size=Vector3.new(1.1,1.1,1.1)
 part.Material=Enum.Material.Neon
 part.Color=Color3.fromRGB(40,170,255)
 part.Transparency=.15
 part.Anchored=true
 part.CanCollide=false
 part.CanTouch=false
 part.CanQuery=false
 part.Parent=scoutFolder
 local light=Instance.new('PointLight')
 light.Color=part.Color
 light.Brightness=.6
 light.Range=7
 light.Parent=part
 local billboard=Instance.new('BillboardGui')
 billboard.Size=UDim2.fromOffset(80,23)
 billboard.StudsOffsetWorldSpace=Vector3.new(0,1.35,0)
 billboard.AlwaysOnTop=true
 billboard.Parent=part
 local tag=Instance.new('TextLabel')
 tag.Size=UDim2.fromScale(1,1)
 tag.BackgroundTransparency=1
 tag.TextColor3=Color3.fromRGB(205,242,255)
 tag.TextStrokeTransparency=.5
 tag.Font=Enum.Font.GothamBold
 tag.TextSize=11
 tag.Text=('SCOUT %02d'):format(index)
 tag.Parent=billboard
 return part
end
local function clearScoutMarkers()
 for model,marker in pairs(spottedMarkers) do
  if marker then marker:Destroy() end
  spottedMarkers[model]=nil
 end
end
local function switchScouts(enabled)
 if enabled and #scoutDrones==0 then
  for i=1,12 do scoutDrones[i]=buildScout(i) end
 elseif not enabled and #scoutDrones>0 then
  for _,part in ipairs(scoutDrones) do part:Destroy() end
  table.clear(scoutDrones)
  clearScoutMarkers()
 end
 scoutStatus.Visible=enabled
 if enabled then addArenaLog('12 SCOUTS: local patrol enabled')
 else addArenaLog('12 SCOUTS: stopped') end
end
local lastScoutEnabled=false
RunService.Heartbeat:Connect(function(dt)
 local enabled=state.scoutDrones
 if enabled~=lastScoutEnabled then
  lastScoutEnabled=enabled
  switchScouts(enabled)
 end
 if not enabled then return end
 local char=me.Character
 local root=char and char:FindFirstChild('HumanoidRootPart')
 if not root then scoutStatus.Text='SCOUTS: waiting for character';return end
 scoutClock+=math.min(dt,.1)
 -- Allocate two scouts to each of at most six locally known enemies/NPCs.
 local candidates={}
 for candidate,_ in pairs(records) do
  local npc=candidate:IsA('Model')
  if npc or (candidate:IsA('Player') and enemy(candidate)) then
   local model=npc and candidate or candidate.Character
   local hum=model and model:FindFirstChildOfClass('Humanoid')
   local head=model and model:FindFirstChild('Head')
   if hum and hum.Health>0 and head and head:IsA('BasePart') then
    table.insert(candidates,{model=model,head=head,distance=(head.Position-root.Position).Magnitude})
   end
  end
 end
 table.sort(candidates,function(a,b) return a.distance<b.distance end)
 -- Preserve slot assignments while their targets remain available.
 local available={}
 for _,entry in ipairs(candidates) do available[entry.model]=entry end
 local used={}
 for slot=1,6 do
  local target=scoutAssignments[slot]
  if not (target and available[target]) then scoutAssignments[slot]=nil
  else used[target]=true end
 end
 for slot=1,6 do
  if not scoutAssignments[slot] then
   for _,entry in ipairs(candidates) do
    if not used[entry.model] then scoutAssignments[slot]=entry.model;used[entry.model]=true;break end
   end
  end
 end
 for slot=1,6 do
  local model=scoutAssignments[slot]
  local head=model and model:FindFirstChild('Head')
  local targetRoot=model and model:FindFirstChild('HumanoidRootPart')
  local center=(targetRoot or head)
  for wing=1,2 do
   local index=(slot-1)*2+wing
   local part=scoutDrones[index]
   if part then
    part.Transparency=center and .15 or 1
    if center then
     local angle=scoutClock*(wing==1 and .95 or -.85)+(wing-1)*math.pi+slot
     local radius=9+wing*2
     part.Position=center.Position+Vector3.new(math.cos(angle)*radius,5+wing*1.5,math.sin(angle)*radius)
    else
     part.Position=root.Position+Vector3.new(0,-1000-index,0)
    end
   end
  end
 end
 scanClock+=dt
 if scanClock<.30 then return end
 scanClock=0
 local found={}
 local total=0
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={char,scoutFolder}
 for candidate,_ in pairs(records) do
  local npc=candidate:IsA('Model')
  if npc or enemy(candidate) then
   local model=npc and candidate or candidate.Character
   local hum=model and model:FindFirstChildOfClass('Humanoid')
   local point=model and (model:FindFirstChild('Head') or model:FindFirstChild('HumanoidRootPart'))
   if hum and hum.Health>0 and point and point:IsA('BasePart') then
    for _,drone in ipairs(scoutDrones) do
     local offset=point.Position-drone.Position
     if offset.Magnitude<=135 then
      local hit=workspace:Raycast(drone.Position,offset,params)
      if not hit or hit.Instance:IsDescendantOf(model) then
       found[model]=point
       break
      end
     end
    end
   end
  end
 end
 for model,point in pairs(found) do
  total+=1
  if not spottedMarkers[model] then
   local marker=Instance.new('BillboardGui')
   marker.Name='ScoutDetected'
   marker.Size=UDim2.fromOffset(150,28)
   marker.StudsOffsetWorldSpace=Vector3.new(0,3.3,0)
   marker.AlwaysOnTop=true
   local text=Instance.new('TextLabel')
   text.BackgroundColor3=Color3.fromRGB(85,17,22)
   text.BackgroundTransparency=.2
   text.Size=UDim2.fromScale(1,1)
   text.Text='SCOUT: '..model.Name
   text.TextColor3=Color3.new(1,1,1)
   text.TextScaled=true
   text.Font=Enum.Font.GothamBold
   text.Parent=marker
   Instance.new('UICorner',text).CornerRadius=UDim.new(0,5)
   marker.Parent=gui
   spottedMarkers[model]=marker
  end
  spottedMarkers[model].Adornee=point
 end
 for model,marker in pairs(spottedMarkers) do
  if not found[model] then
   marker:Destroy()
   spottedMarkers[model]=nil
  end
 end
 scoutStatus.Text=('SCOUT PAIRS  |  TARGETS: %d/6  |  UNITS: 12'):format(math.min(total,6))
end)
UIS.InputBegan:Connect(function(input,processed)
 if processed or panel.Visible or UIS:GetFocusedTextBox() then return end
 if input.KeyCode==Enum.KeyCode.F7 then
  state.scoutDrones=not state.scoutDrones
  refreshControls()
 end
end)


-- (69) SCOUT CAMERA CONTROL: Alt+M opens 12 camera selectors.
-- One camera view at a time: Roblox cannot show 12 live world camera feeds
-- without independently duplicating the rendered scene into ViewportFrames.
local scoutCamGui=Instance.new('Frame')
scoutCamGui.Name='ScoutCameraSelector'
scoutCamGui.AnchorPoint=Vector2.new(.5,.5)
scoutCamGui.Position=UDim2.fromScale(.5,.5)
scoutCamGui.Size=UDim2.new(.78,0,.67,0)
scoutCamGui.BackgroundColor3=Color3.fromRGB(10,19,40)
scoutCamGui.BackgroundTransparency=.04
scoutCamGui.Visible=false
scoutCamGui.ZIndex=110
scoutCamGui.Parent=gui
Instance.new('UICorner',scoutCamGui).CornerRadius=UDim.new(0,14)
local camTitle=Instance.new('TextLabel')
camTitle.Size=UDim2.new(1,-24,0,55)
camTitle.Position=UDim2.fromOffset(12,8)
camTitle.BackgroundTransparency=1
camTitle.Text='TARGET CAMERAS  /  6 PAIRS  /  ALT+M'
camTitle.Font=Enum.Font.GothamBold
camTitle.TextColor3=Color3.fromRGB(220,242,255)
camTitle.TextSize=19
camTitle.ZIndex=111
camTitle.Parent=scoutCamGui
local camHelp=Instance.new('TextLabel')
camHelp.Size=UDim2.new(1,-24,0,27)
camHelp.Position=UDim2.fromOffset(12,59)
camHelp.BackgroundTransparency=1
camHelp.Text='ONE CAMERA PER TARGET  |  TWO SCOUTS PER TARGET  |  ALT+K: PEEK'
camHelp.Font=Enum.Font.Gotham
camHelp.TextColor3=Color3.fromRGB(175,201,230)
camHelp.TextSize=12
camHelp.ZIndex=111
camHelp.Parent=scoutCamGui
local camGrid=Instance.new('Frame')
camGrid.Position=UDim2.fromOffset(16,95)
camGrid.Size=UDim2.new(1,-32,1,-154)
camGrid.BackgroundTransparency=1
camGrid.ZIndex=111
camGrid.Parent=scoutCamGui
local camGridLayout=Instance.new('UIGridLayout')
camGridLayout.CellSize=UDim2.new(.31,-4,.40,-3)
camGridLayout.CellPadding=UDim2.new(.02,0,.025,0)
camGridLayout.SortOrder=Enum.SortOrder.LayoutOrder
camGridLayout.Parent=camGrid
local camSelected=nil -- target slot 1..6
local camSavedType,camSavedSubject,camSavedCFrame
local camMouseSaved=nil
local function stopScoutCamera()
 if not camSelected then return end
 camSelected=nil
 local cam=workspace.CurrentCamera
 if cam then
  cam.CameraType=camSavedType or Enum.CameraType.Custom
  if camSavedSubject and camSavedSubject.Parent then cam.CameraSubject=camSavedSubject end
  if camSavedCFrame and cam.CameraType==Enum.CameraType.Scriptable then cam.CFrame=camSavedCFrame end
 end
 addArenaLog('SCOUT CAMERA: returned to player')
end
local camButtons={}
for i=1,6 do
 local b=Instance.new('TextButton')
 b.Name='DroneCamera_'..i
 b.LayoutOrder=i
 b.BackgroundColor3=Color3.fromRGB(24,70,119)
 b.TextColor3=Color3.fromRGB(255,255,255)
 b.Font=Enum.Font.GothamBold
 b.TextSize=16
 b.Text=('TARGET %02d'):format(i)
 b.ZIndex=112
 b.Parent=camGrid
 Instance.new('UICorner',b).CornerRadius=UDim.new(0,9)
 camButtons[i]=b
 b.MouseButton1Click:Connect(function()
  if not state.scoutDrones then
   state.scoutDrones=true
   refreshControls()
  end
  if state.freecam then setFreecam(false);refreshControls() end
  local cam=workspace.CurrentCamera
  if cam then
   if not camSelected then
    camSavedType=cam.CameraType
    camSavedSubject=cam.CameraSubject
    camSavedCFrame=cam.CFrame
   end
   if not scoutAssignments[i] then addArenaLog('CAMERA: no target in slot '..i);return end
   camSelected=i
   cam.CameraType=Enum.CameraType.Scriptable
   camTitle.Text=('TARGET CAM %02d  /  ALT+K TO PEEK'):format(i)
   scoutCamGui.Visible=false
   addArenaLog(('SCOUT CAMERA %02d: watching'):format(i))
  end
 end)
end
local camBack=Instance.new('TextButton')
camBack.Size=UDim2.fromOffset(210,38)
camBack.AnchorPoint=Vector2.new(.5,1)
camBack.Position=UDim2.new(.5,0,1,-10)
camBack.BackgroundColor3=Color3.fromRGB(151,37,63)
camBack.TextColor3=Color3.new(1,1,1)
camBack.TextSize=15
camBack.Font=Enum.Font.GothamBold
camBack.Text='BACK TO PLAYER'
camBack.ZIndex=112
camBack.Parent=scoutCamGui
Instance.new('UICorner',camBack).CornerRadius=UDim.new(0,9)
camBack.MouseButton1Click:Connect(function()
 stopScoutCamera()
 scoutCamGui.Visible=false
 camTitle.Text='TARGET CAMERAS  /  6 PAIRS  /  ALT+M'
 UIS.MouseBehavior=Enum.MouseBehavior.Default
 UIS.MouseIconEnabled=true
end)
local camStatus=Instance.new('TextLabel')
camStatus.Size=UDim2.fromOffset(400,30)
camStatus.AnchorPoint=Vector2.new(.5,0)
camStatus.Position=UDim2.new(.5,0,0,42)
camStatus.BackgroundColor3=Color3.fromRGB(9,27,45)
camStatus.BackgroundTransparency=.1
camStatus.Font=Enum.Font.GothamBold
camStatus.TextColor3=Color3.fromRGB(150,235,255)
camStatus.TextSize=14
camStatus.ZIndex=25
camStatus.Visible=false
camStatus.Parent=gui
Instance.new('UICorner',camStatus).CornerRadius=UDim.new(0,7)
RunService:BindToRenderStep('Portals_ScoutCamera',Enum.RenderPriority.Camera.Value+50,function()
 if not camSelected then camStatus.Visible=false;return end
 if not state.scoutDrones or not scoutDrones[(camSelected-1)*2+1] or not scoutDrones[(camSelected-1)*2+1].Parent or not scoutAssignments[camSelected] then
  stopScoutCamera();camStatus.Visible=false;return
 end
 local cam=workspace.CurrentCamera
 if not cam then return end
 local part=scoutDrones[(camSelected-1)*2+1]
 local target=scoutAssignments[camSelected]
 local head=target and target:FindFirstChild('Head')
 local lookAt=head and head.Position or part.Position+Vector3.new(0,0,-50)
 -- Scout view points toward the player's position, not through walls by x-ray.
 cam.CameraType=Enum.CameraType.Scriptable
 cam.CFrame=CFrame.lookAt(part.Position,lookAt)
 cam.Focus=CFrame.new(lookAt)
 camStatus.Visible=not scoutCamGui.Visible
 camStatus.Text=('TARGET %02d: %s  |  ALT+K: TELEPORT + HEAD AIM'):format(camSelected,target and target.Name or 'NONE')
end)
UIS.InputBegan:Connect(function(input,processed)
 if input.KeyCode~=Enum.KeyCode.M then return end
 if not (UIS:IsKeyDown(Enum.KeyCode.LeftAlt) or UIS:IsKeyDown(Enum.KeyCode.RightAlt)) then return end
 if UIS:GetFocusedTextBox() then return end
 scoutCamGui.Visible=not scoutCamGui.Visible
 if scoutCamGui.Visible then
  camTitle.Text='TARGET CAMERAS  /  6 PAIRS  /  ALT+M'
  UIS.MouseBehavior=Enum.MouseBehavior.Default
  UIS.MouseIconEnabled=true
 else
  UIS.MouseBehavior=camSelected and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
  UIS.MouseIconEnabled=not camSelected
 end
 addArenaLog('SCOUT CAMERA MENU: '..(scoutCamGui.Visible and 'OPEN' or 'CLOSED'))
end)

-- (70) ALT+K: teleport toward the selected scout camera's target, aim only at head,
-- and activate currently equipped Tool once. No server-side kill guarantee.
local scoutStrikeBusy=false
local function scoutHeadStrike()
 if scoutStrikeBusy or panel.Visible or scoutCamGui.Visible or not state.scoutDrones then return end
 if not camSelected then addArenaLog('ALT+K: select a target camera using ALT+M first');return end
 local target=scoutAssignments[camSelected]
 local head=target and target:FindFirstChild('Head')
 local targetHum=target and target:FindFirstChildOfClass('Humanoid')
 local part=scoutDrones[(camSelected-1)*2+1]
 local character=me.Character
 local root=character and character:FindFirstChild('HumanoidRootPart')
 local hum=character and character:FindFirstChildOfClass('Humanoid')
 local cam=workspace.CurrentCamera
 if not (head and head:IsA('BasePart') and targetHum and targetHum.Health>0 and part and root and hum and hum.Health>0 and cam) then
  addArenaLog('ALT+K: camera or target unavailable');return
 end
 scoutStrikeBusy=true
 task.spawn(function()
  local ok,err=pcall(function()
   if state.freecam then setFreecam(false);refreshControls() end
   -- Avoid embedding our character in a wall or another player.
   local desired=part.Position
   local params=RaycastParams.new()
   params.FilterType=Enum.RaycastFilterType.Exclude
   params.FilterDescendantsInstances={character,scoutFolder,target}
   local cast=workspace:Raycast(desired+Vector3.new(0,3,0),Vector3.new(0,-7,0),params)
   if cast then desired=Vector3.new(desired.X,math.max(desired.Y,cast.Position.Y+3.5),desired.Z) end
   local previous=camSelected
   stopScoutCamera()
   root.CFrame=CFrame.lookAt(desired,Vector3.new(head.Position.X,desired.Y,head.Position.Z))
   cam.CameraType=Enum.CameraType.Scriptable
   cam.CFrame=CFrame.lookAt(desired+Vector3.new(0,1.8,0),head.Position)
   cam.Focus=CFrame.new(head.Position)
   task.wait(.08)
   if head.Parent and targetHum.Health>0 then
    cam.CFrame=CFrame.lookAt(cam.CFrame.Position,head.Position)
    local tool=character:FindFirstChildOfClass('Tool')
    if tool then tool:Activate(); addArenaLog('ALT+K: head aim + tool activation: '..target.Name)
    else addArenaLog('ALT+K: head aim only; no equipped Tool') end
   end
   task.wait(.12)
   cam.CameraType=Enum.CameraType.Custom
   cam.CameraSubject=hum
   addArenaLog(('ALT+K: left camera %s; switched back to player view'):format(tostring(previous)))
  end)
  if not ok then addArenaLog('ALT+K ERROR: '..tostring(err));pcall(function()cam.CameraType=Enum.CameraType.Custom;cam.CameraSubject=hum end) end
  scoutStrikeBusy=false
 end)
end
UIS.InputBegan:Connect(function(input,processed)
 if processed or UIS:GetFocusedTextBox() then return end
 if input.KeyCode==Enum.KeyCode.K and (UIS:IsKeyDown(Enum.KeyCode.LeftAlt) or UIS:IsKeyDown(Enum.KeyCode.RightAlt)) then
  scoutHeadStrike()
 end
end)
-- Update each selector to show the currently tracked target.
RunService.Heartbeat:Connect(function()
 if not scoutCamGui.Visible then return end
 for slot,b in ipairs(camButtons) do
  local target=scoutAssignments[slot]
  b.Text=target and (('CAM %02d  |  %s'):format(slot,target.Name)) or (('CAM %02d  |  EMPTY'):format(slot))
  b.BackgroundColor3=target and Color3.fromRGB(24,70,119) or Color3.fromRGB(48,53,67)
 end
end)


-- ===== OPTIONAL MM2 PROFILE =====
-- MM2 role is inferred only from visible/replicated information.
-- Unknown players are not labeled as innocent.
local mm2RootFolder=Instance.new('Folder')
mm2RootFolder.Name='MM2_ClientRoleHighlights'
mm2RootFolder.Parent=gui
local mm2Highlights={}
local mm2Colors={Murderer=Color3.fromRGB(255,65,75),Sheriff=Color3.fromRGB(60,165,255),Innocent=Color3.fromRGB(100,255,135)}
local function mm2Role(p)
 if p==me then return nil end
 local c=p.Character
 local function normalized(v)
  if typeof(v)~='string' then return nil end
  v=v:lower()
  if v=='murderer' or v=='murder' then return 'Murderer' end
  if v=='sheriff' then return 'Sheriff' end
  if v=='innocent' then return 'Innocent' end
  return nil
 end
 -- Read only explicitly replicated roles and inventory evidence.
 for _,obj in ipairs({p,c}) do
  if obj then
   for _,key in ipairs({'Role','CurrentRole','MM2Role'}) do
    local role=normalized(obj:GetAttribute(key))
    if role then return role end
    local value=obj:FindFirstChild(key)
    if value and value:IsA('StringValue') then
     role=normalized(value.Value)
     if role then return role end
    end
   end
  end
 end
 for _,parent in ipairs({c,p:FindFirstChildOfClass('Backpack')}) do
  if parent then
   for _,item in ipairs(parent:GetChildren()) do
    if item:IsA('Tool') then
     local name=item.Name:lower()
     if name=='knife' or name=='murdererknife' then return 'Murderer' end
     if name=='gun' or name=='revolver' or name=='sheriffgun' then return 'Sheriff' end
    end
   end
  end
 end
 return nil
end
local function mm2Refresh()
 for _,p in ipairs(Players:GetPlayers()) do
  if p~=me then
   local role=state.mm2Mode and state.mm2RoleESP and mm2Role(p) or nil
   local c=p.Character
   local h=mm2Highlights[p]
   if role and c then
    if not h then
     h=Instance.new('Highlight')
     h.Name='MM2Role_'..p.Name
     h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
     h.FillTransparency=.64
     h.OutlineTransparency=0
     h.Parent=mm2RootFolder
     mm2Highlights[p]=h
    end
    h.Adornee=c
    h.FillColor=mm2Colors[role]
    h.OutlineColor=mm2Colors[role]
    h.Enabled=true
   elseif h then
    h.Enabled=false
   end
  end
 end
end
Players.PlayerRemoving:Connect(function(p)
 local h=mm2Highlights[p]
 if h then h:Destroy();mm2Highlights[p]=nil end
end)
task.spawn(function()
 while gui.Parent do
  pcall(mm2Refresh)
  task.wait(.35)
 end
end)
-- Air jump is a repeated local jump impulse, available only in MM2 mode.
UIS.JumpRequest:Connect(function()
 if not state.mm2Mode or not state.mm2AirJump or panel.Visible or state.freecam then return end
 local c=me.Character
 local root=c and c:FindFirstChild('HumanoidRootPart')
 local hum=c and c:FindFirstChildOfClass('Humanoid')
 if not (root and hum and hum.Health>0) then return end
 if hum.FloorMaterial==Enum.Material.Air then
  local v=root.AssemblyLinearVelocity
  root.AssemblyLinearVelocity=Vector3.new(v.X,math.max(v.Y,58),v.Z)
 end
end)
-- Look for a dropped gun in the *loaded client workspace* (not in player inventories).
-- Local CFrame travel may be rolled back by the game server.
local mm2GunBusy=false
local function mm2FindGun()
 if not state.mm2Mode or mm2GunBusy then return end
 local c=me.Character
 local root=c and c:FindFirstChild('HumanoidRootPart')
 local hum=c and c:FindFirstChildOfClass('Humanoid')
 if not root or not hum or hum.Health<=0 then return end
 local best,bestDist=nil,math.huge
 for _,item in ipairs(workspace:GetDescendants()) do
  if item.Name:lower()=='gun drop' or item.Name:lower()=='gundrop' or item.Name:lower()=='droppedgun' then
   local part=item:IsA('BasePart') and item or (item:IsA('Model') and item:FindFirstChildWhichIsA('BasePart',true))
   if part then
    local distance=(root.Position-part.Position).Magnitude
    if distance<bestDist then best,bestDist=part,distance end
   end
  end
 end
 if not best then addArenaLog('MM2: no visible dropped gun found');return end
 mm2GunBusy=true
 local original=root.CFrame
 task.spawn(function()
  local ok,err=pcall(function()
   root.CFrame=CFrame.new(best.Position+Vector3.new(0,3,0))
   task.wait(.25)
   if root.Parent and hum.Health>0 then root.CFrame=original end
  end)
  if not ok then addArenaLog('MM2 GUN ERROR: '..tostring(err))
  else addArenaLog('MM2: attempted gun pickup and return (server may reject)') end
  mm2GunBusy=false
 end)
end
mm2GunButton.Activated:Connect(mm2FindGun)
UIS.InputBegan:Connect(function(input,processed)
 if processed or UIS:GetFocusedTextBox() or panel.Visible then return end
 if input.KeyCode==Enum.KeyCode.F9 then
  state.mm2Mode=not state.mm2Mode
  if state.mm2Mode then
   state.noclip=true
   if resetNoclip then resetNoclip(true) end
  else
   if resetNoclip then resetNoclip(false) end
  end
  addArenaLog('MM2 MODE: '..(state.mm2Mode and 'ON' or 'OFF'))
  refreshControls()
 elseif input.KeyCode==Enum.KeyCode.Y then mm2FindGun() end
end)
-- Double-click: identify selected player locally, no force on remote player.
local lastMM2ClickTime,lastMM2Target=0,nil
UIS.InputBegan:Connect(function(input,processed)
 if processed or not state.mm2Mode or panel.Visible or input.UserInputType~=Enum.UserInputType.MouseButton1 then return end
 local mouse=me:GetMouse()
 local part=mouse.Target
 local model=part and part:FindFirstAncestorOfClass('Model')
 local p=model and Players:GetPlayerFromCharacter(model)
 if not p or p==me then return end
 local now=os.clock()
 if lastMM2Target==p and now-lastMM2ClickTime<.35 then
  addArenaLog('MM2: double-click '..p.Name..'; remote fling not available client-side')
  lastMM2Target=nil
 else
  lastMM2Target=p
  lastMM2ClickTime=now
 end
end)


-- ===== 75 KILLAURA: GENERIC ROBLOX MELEE TOOL SUPPORT =====
-- Local client behaviour only. Calls Tool:Activate() on the equipped melee Tool.
-- A game's server decides whether hits are legitimate and whether damage applies.
-- Does not call unknown RemoteEvents or modify other players' health.
local auraElapsed = 0
local auraLastTargetName = nil

local function auraValidTarget(model, myRoot)
 if not model or model == me.Character or not model:IsA('Model') then return nil end
 local hum = model:FindFirstChildOfClass('Humanoid')
 local root = model:FindFirstChild('HumanoidRootPart') or model:FindFirstChild('UpperTorso') or model:FindFirstChild('Torso')
 if not hum or not root or hum.Health <= 0 then return nil end
 local player = Players:GetPlayerFromCharacter(model)
 if player then
  if player == me then return nil end
  if state.team and me.Team and player.Team and me.Team == player.Team then return nil end
 end
 local distance = (root.Position - myRoot.Position).Magnitude
 if distance > state.killAuraRange then return nil end
 return {model=model,root=root,humanoid=hum,distance=distance}
end

local auraParams = OverlapParams.new()
auraParams.FilterType = Enum.RaycastFilterType.Exclude
RunService.Heartbeat:Connect(function(dt)
 if not state.killAura or panel.Visible or state.freecam then
  auraElapsed = 0
  auraLastTargetName = nil
  return
 end
 auraElapsed += dt
 local period = 1 / math.max(1, state.killAuraAPS)
 if auraElapsed < period then return end
 auraElapsed = auraElapsed % period
 local character = me.Character
 local myRoot = character and character:FindFirstChild('HumanoidRootPart')
 local myHumanoid = character and character:FindFirstChildOfClass('Humanoid')
 local tool = character and character:FindFirstChildOfClass('Tool')
 if not myRoot or not myHumanoid or myHumanoid.Health <= 0 or not tool or not tool.Enabled then return end
 -- Search nearby replicated parts; this supports both Players and NPC humanoids.
 auraParams.FilterDescendantsInstances = {character}
 local success, nearby = pcall(function()
  return workspace:GetPartBoundsInRadius(myRoot.Position, state.killAuraRange, auraParams)
 end)
 if not success then return end
 local seen, best = {}, nil
 for _,part in ipairs(nearby) do
  local model = part:FindFirstAncestorOfClass('Model')
  while model and not model:FindFirstChildOfClass('Humanoid') do
   model = model.Parent and model.Parent:FindFirstAncestorOfClass('Model')
  end
  if model and not seen[model] then
   seen[model] = true
   local candidate = auraValidTarget(model, myRoot)
   if candidate and (not best or candidate.distance < best.distance) then best=candidate end
  end
 end
 if not best then auraLastTargetName=nil; return end
 if auraLastTargetName ~= best.model.Name then
  auraLastTargetName = best.model.Name
  addArenaLog('KILLAURA target: '..best.model.Name)
 end
 pcall(function() tool:Activate() end)
end)
UIS.InputBegan:Connect(function(input, processed)
 if processed or UIS:GetFocusedTextBox() or panel.Visible then return end
 if input.KeyCode == Enum.KeyCode.F10 then
  state.killAura = not state.killAura
  auraElapsed = 0
  auraLastTargetName = nil
  refreshControls()
  addArenaLog('KILLAURA: '..(state.killAura and 'ON' or 'OFF'))
 end
end)


-- ===== 76-79: SURVIVE DEEP IN THE WOODS (client profile) =====
-- Nothing here changes the server's roles, resources, Amber, or combat.
-- The game's private role attributes and resource names are not documented.
-- Therefore identify only explicit replicated metadata and recognizable object names.
local FOREST_PLACE_ID = 139020444733179
local forestUI = Instance.new('Frame')
forestUI.Name = 'ForestSurvivalInfo'
forestUI.Parent = gui
forestUI.AnchorPoint = Vector2.new(1, 0)
forestUI.Position = UDim2.new(1,-12,0,175)
forestUI.Size = UDim2.fromOffset(250,105)
forestUI.BackgroundColor3 = Color3.fromRGB(9,24,32)
forestUI.BackgroundTransparency = 0.12
forestUI.ZIndex = 12
Instance.new('UICorner',forestUI).CornerRadius = UDim.new(0,10)
local forestText = Instance.new('TextLabel')
forestText.Parent = forestUI
forestText.Size = UDim2.new(1,-16,1,-12)
forestText.Position = UDim2.fromOffset(8,6)
forestText.BackgroundTransparency = 1
forestText.TextXAlignment = Enum.TextXAlignment.Left
forestText.TextYAlignment = Enum.TextYAlignment.Top
forestText.Font = Enum.Font.Code
forestText.TextColor3 = Color3.fromRGB(220,245,255)
forestText.TextSize = 14
forestText.TextWrapped = true
forestText.ZIndex = 13
forestUI.Visible = false
local priorForest = workspace:FindFirstChild('ForestXenoLocalHighlights')
if priorForest then priorForest:Destroy() end
local forestFolder = Instance.new('Folder')
forestFolder.Name = 'ForestXenoLocalHighlights'
forestFolder.Parent = workspace
local forestHighlights = {}
local forestResourceHighlights = {}
local lastForestState = false
local forestResourceNames = {'log','wood','lumber','workbench','campfire','axe'}
local function forestRole(p)
 local c = p.Character
 -- Never claim the role unless the game replicates it explicitly.
 for _, source in ipairs({p,c}) do
  if source then
   for _, key in ipairs({'Role','CurrentRole','ClassRole','TeamRole'}) do
    local value=source:GetAttribute(key)
    if value ~= nil then
     local s=string.lower(tostring(value))
     if s=='beast' or s=='monster' then return 'BEAST' end
     if s=='farmer' or s=='survivor' then return 'FARMER' end
    end
   end
  end
 end
 if p.Team then
  local t=string.lower(p.Team.Name)
  if t=='beast' or t=='monster' then return 'BEAST' end
  if t=='farmer' or t=='survivors' then return 'FARMER' end
 end
 return nil
end
local function forestClear(map)
 for obj,highlight in pairs(map) do
  if highlight then highlight:Destroy() end
  map[obj] = nil
 end
end
local forestElapsed=0
RunService.Heartbeat:Connect(function(dt)
 forestElapsed = forestElapsed + dt
 if forestElapsed < 0.7 then return end
 forestElapsed=0
 forestUI.Visible = state.forestMode and not menuOpen
 if not state.forestMode then
  if lastForestState then
   forestClear(forestHighlights)
   forestClear(forestResourceHighlights)
  end
  lastForestState=false
  return
 end
 lastForestState=true
 local myChar = me.Character
 local myRoot = myChar and myChar:FindFirstChild('HumanoidRootPart')
 local beastCount,farmerCount,unknownCount=0,0,0
 local validPlayers={}
 for _,p in ipairs(Players:GetPlayers()) do
  if p ~= me then
   local model = p.Character
   local hum = model and model:FindFirstChildOfClass('Humanoid')
   local role=forestRole(p)
   if hum and hum.Health>0 then
    if role=='BEAST' then beastCount=beastCount+1
    elseif role=='FARMER' then farmerCount=farmerCount+1
    else unknownCount=unknownCount+1 end
    if role and state.forestRoleESP then
     validPlayers[model]=true
     if not forestHighlights[model] then
      local h=Instance.new('Highlight')
      h.Name='ForestRoleLocal'
      h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
      h.FillTransparency=0.7
      h.Parent=forestFolder
      forestHighlights[model]=h
     end
     local h=forestHighlights[model]
     h.Adornee=model
     h.FillColor=role=='BEAST' and Color3.fromRGB(255,65,65) or Color3.fromRGB(65,165,255)
     h.OutlineColor=h.FillColor
    end
   end
  end
 end
 for m,h in pairs(forestHighlights) do
  if not validPlayers[m] then h:Destroy();forestHighlights[m]=nil end
 end
 local nearestName,nearestDistance=nil,math.huge
 local resourceSeen={}
 if state.forestResources and myRoot then
  local params=OverlapParams.new()
  params.FilterType=Enum.RaycastFilterType.Exclude
  params.FilterDescendantsInstances={myChar}
  local ok,parts=pcall(function()
   return workspace:GetPartBoundsInRadius(myRoot.Position,state.forestRange,params)
  end)
  if ok then
   local count=0
   for _,part in ipairs(parts) do
    if count>=500 then break end
    count=count+1
    local name=string.lower(part.Name)
    local matched=false
    for _,word in ipairs(forestResourceNames) do
     if name==word or name:find(word,1,true) then matched=true; break end
    end
    if matched and not part:IsDescendantOf(myChar) then
     local model=part:FindFirstAncestorOfClass('Model')
     local target=(model and not model:FindFirstChildOfClass('Humanoid')) and model or part
     if not resourceSeen[target] then
      resourceSeen[target]=true
      local distance=(part.Position-myRoot.Position).Magnitude
      if distance<nearestDistance then
       nearestDistance=distance;nearestName=part.Name
      end
      if not forestResourceHighlights[target] and (function()
       local n=0;for _ in pairs(forestResourceHighlights) do n=n+1 end;return n<20
      end)() then
       local h=Instance.new('Highlight')
       h.Name='ForestResourceLocal'
       h.FillColor=Color3.fromRGB(255,210,80)
       h.OutlineColor=Color3.fromRGB(255,235,140)
       h.FillTransparency=0.83
       h.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
       h.Adornee=target
       h.Parent=forestFolder
       forestResourceHighlights[target]=h
      end
     end
    end
   end
  end
 end
 for obj,h in pairs(forestResourceHighlights) do
  if not resourceSeen[obj] or not state.forestResources then
   h:Destroy();forestResourceHighlights[obj]=nil
  end
 end
 local resourceLine=nearestName and ('Nearest: '..nearestName..' ('..math.floor(nearestDistance)..' studs)') or 'Nearest: no matching objects'
 forestText.Text='FOREST / F5 toggle\nBeast: '..beastCount..' | Farmer: '..farmerCount..'\nUnknown: '..unknownCount..'\n'..resourceLine
end)
UIS.InputBegan:Connect(function(input,processed)
 if processed or UIS:GetFocusedTextBox() or menuOpen then return end
 if input.KeyCode==Enum.KeyCode.F5 then
  state.forestMode=not state.forestMode
  refreshControls()
  addArenaLog('FOREST MODE: '..(state.forestMode and 'ON' or 'OFF'))
 end
end)
-- The forest profile is enabled automatically only inside its confirmed Roblox place.
if game.PlaceId == FOREST_PLACE_ID then
 state.forestMode=true
 refreshControls()
 addArenaLog('FOREST: profile enabled for Survive Deep in the Woods')
end
