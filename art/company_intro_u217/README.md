# Lobby intro, 22 Dec 2026 | ChatGPT (Codex)

Studio is authoritative. These edits describe the change from ServerStorage.Backup_u217_CompanyIntro_ChatGPT. Each entry pairs exact before and after text in order. Empty replacement means removal. No new assets. See systems/company_intro/ROLLOUT.md for preview and review notes.

## ReplicatedStorage.CompanyIntro.Client

```json
[
  [
    "grade, window visitor",
    "grade"
  ],
  [
    "END = 26.0",
    "END = 25.25"
  ],
  [
    "\t{ 0.3, { 0, \"...No. Just send the new one.\" } },",
    "\t{ 0.1, { 0, \"Wait. \" }, { 0.6, \"Who made it back?\" } },"
  ],
  [
    "You're the new one? ",
    "Nobody? "
  ],
  [
    "You're late.",
    "You're hired."
  ],
  [
    "Grab everything shiny.",
    "Strip the place."
  ],
  [
    "The taser's in case something goes wrong.",
    "Taser's for emergencies."
  ],
  [
    "...Actually, come back. ",
    "Wait. Come back. "
  ],
  [
    "5.4, 6.2, -12",
    "6.1, 5.24, -12"
  ],
  [
    "4.9, 6.35, -5.2",
    "4.9, 6.15, -4.25"
  ],
  [
    "104588137862268, 0.3",
    "104588137862268, 0.115"
  ],
  [
    "81404060588532, 0.12",
    "81404060588532, 0.065"
  ],
  [
    "local fx = Cinema.dress",
    "Cinema.dress"
  ],
  [
    "FAZBEAR ASSET RECOVERY",
    "NIGHT SHIFT"
  ],
  [
    "task.wait(0.35)\n\twhile os.clock() - coveredAt < 2.4",
    "task.wait(0.1)\n\twhile os.clock() - coveredAt < 1.45"
  ],
  [
    "\t-- the tease in the window: the van's headlight wakes on its own, and something behind it looks in",
    "\t-- Pay off the van line with one headlight click."
  ],
  [
    "\tlocal eyes = { glow(Vector3.new(4.52, 6.55, -11.84), 0.15, Color3.fromRGB(255, 250, 235)), glow(Vector3.new(5.18, 6.55, -11.84), 0.15, Color3.fromRGB(255, 250, 235)) }\n",
    ""
  ],
  [
    "\t\tlocal on = t >= 24.55 and (t >= 24.9 or math.noise(t * 19, 3.3) > -0.1)\n\t\tlamp.Transparency = if on then 0 else 1\n\t\tlampLight.Brightness = if on then 3 else 0\n\t\tonce(\"headlamp\", 24.55, function() sound(9116887564, 0.7, 1.8) end)\n\t\t-- it stands up behind the van, looks in, and is gone\n\t\tfx.visitor(t >= 24.95 and t < 25.62)\n\t\tlocal stare = t >= 25.08 and t < 25.62\n\t\tfor _, e in eyes do e.Transparency = if stare then 0 else 1 end\n\t\tonce(\"eyes\", 25.08, function() sound(9045489028, 0.7, 0.55) end)",
    "\t\tlocal on = t >= 24.48\n\t\tlamp.Transparency = if on then 0 else 1\n\t\tlampLight.Brightness = if on then 3 else 0\n\t\tonce(\"headlamp\", 24.48, function() sound(9116887564, 0.52, 1.8) end)"
  ]
]
```

## ReplicatedStorage.CompanyIntro.Cinema

```json
[
  [
    "\t-- something tall and dark behind the van. Built from the game's own Freddy, seen only for a moment.\n\tlocal parts: { BasePart } = {}\n\tlocal src = ReplicatedStorage:FindFirstChild(\"PrankFreddy\")\n\tif src and src:IsA(\"Model\") then\n\t\tlocal m = src:Clone()\n\t\tfor _, d in m:GetDescendants() do\n\t\t\tif d:IsA(\"LuaSourceContainer\") or d:IsA(\"Sound\") or d:IsA(\"SurfaceAppearance\") or d:IsA(\"Decal\") or d:IsA(\"Light\") or d:IsA(\"ParticleEmitter\") then\n\t\t\t\td:Destroy()\n\t\t\telseif d:IsA(\"BasePart\") then\n\t\t\t\tif d.Name == \"Head\" or d.Name == \"Jaw\" or d.Name == \"Torso\" or string.sub(d.Name, 1, 8) == \"UpperArm\" then\n\t\t\t\t\td.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false\n\t\t\t\t\td.Color, d.Material, d.Transparency = rgb(30, 22, 18), Enum.Material.SmoothPlastic, 0\n\t\t\t\t\tif d:IsA(\"MeshPart\") then d.TextureID = \"\" end\n\t\t\t\t\td.LocalTransparencyModifier = 1\n\t\t\t\t\ttable.insert(parts, d)\n\t\t\t\telse\n\t\t\t\t\td:Destroy()\n\t\t\t\tend\n\t\t\tend\n\t\tend\n\t\tm:ScaleTo(0.55)\n\t\tm:PivotTo(origin * CFrame.new(4.85, 6.45, -12.6) * CFrame.Angles(0, math.pi, 0))\n\t\tm.Name = \"Visitor\"\n\t\tm.Parent = stage\n\tend\n\tlocal edge = spot(stage, origin, Vector3.new(7.2, 8.2, -11.2), Vector3.new(4.85, 6.4, -12.6), rgb(150, 180, 255), 0, 7, 80, false)\n\tlocal shown = false\n\tfunction fx.visitor(on: boolean)\n\t\tif on == shown then return end\n\t\tshown = on\n\t\tfor _, p in parts do p.LocalTransparencyModifier = if on then 0 else 1 end\n\t\tedge.Brightness = if on then 2.2 else 0\n\tend\n\treturn fx",
    ""
  ],
  [
    "weather, the window visitor and",
    "weather and"
  ],
  [
    "origin: CFrame): any",
    "origin: CFrame)"
  ],
  [
    "\tlocal fx: any = {}",
    ""
  ],
  [
    "h / 38), 15, 22",
    "h / 32), 15, 25"
  ]
]
```
