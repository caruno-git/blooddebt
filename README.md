# Blood Debt Suite — by carunodev

ESP + role detection + legit aim for the Roblox game **Blood Debt**.

## Loader

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/caruno-git/blooddebt/main/BloodDebt.lua"))()
```

## Features

- Player ESP (highlight + nameplate on the rig, or 2D screen boxes) — resolution independent, same look from 480p to 4K
- Role detection: Killer / Vigilante resolved from the drawn weapon (78 / 27 mapped guns from ShopData)
- TeamWar / Shooter: reads the `Team` character attribute (Attackers / Defenders / Detective), role ESP auto-disables there
- Dropped weapon ESP with camera / viewmodel filtering
- Legit aim: FOV circle, smoothing, wall check, sticky target, humanize jitter, crosshair Y offset
- Manual weapon overrides saved to file

## Warning

Using this violates the Roblox Terms of Use and can get the account banned. Use at your own risk.
