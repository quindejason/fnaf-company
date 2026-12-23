# Kessler follow-up | ChatGPT (Codex), 22 Dec 2026

Exact before/after replacements in ReplicatedStorage.CompanyIntro.Client against ServerStorage.Backup_u220_Kessler_ChatGPT. See systems/company_intro/ROLLOUT.md. No uploaded assets.

```json
[
  [
    "\t{ 5.2, { 0, \"Old Freddy's gets knocked down Friday.\" } },\n\t{ 7.7, { 0, \"Strip the place. \" }, { 0.95, \"Every. \" }, { 1.45, \"Last. \" }, { 1.95, \"Scrap.\" } },",
    "\t{ 5.2, { 0, \"Strip Freddy's. Every last scrap.\" } },"
  ],
  [
    "J[j] = base * lowerPhone(j, rot, jt)",
    "local pose = lowerPhone(j, rot, jt)\n\t\t\tif j == \"LowerL\" then\n\t\t\t\tlocal atEar = 1 - smooth(math.clamp((jt-3.25)/0.6,0,1)) + smooth(math.clamp((jt-11.35)/0.7,0,1))\n\t\t\t\tpose = base.Rotation:Inverse() * J.Torso.Rotation * CFrame.Angles(0,0,-0.793*atEar) * J.Torso.Rotation:Inverse() * base.Rotation * pose\n\t\t\tend\n\t\t\tJ[j] = base * pose"
  ],
  [
    "\t\tonce(\"lean\", 8.2, function() sound(122991961380915, 0.35, 0.8) end)\n",
    ""
  ],
  [
    "t += math.min(dt, 0.1)",
    "-- Cut the second briefing angle. Keep prop cues on the authored clock.\n\t\tt += math.min(dt, 0.1) * (if t < 5.2 or (t >= 13.6 and t < 17.3) or t >= 19.2 and t < 21.8 then 1.16 else 1)\n\t\tif t >= 7.7 and t < 10.6 then t += 2.9 end"
  ],
  [
    "task.wait(1.7)",
    "task.wait(1.35)"
  ]
]
```
