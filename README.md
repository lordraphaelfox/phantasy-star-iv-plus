# Phantasy Star IV Plus

**English** | [Português](README.pt-BR.md)

A mod for Phantasy Star IV: The End of the Millennium on the Mega Drive / Genesis. New battle menus, a camera that moves in on each attack, a 400-pixel picture, lights and weather, remastered music, battle cries, several save slots, and the game in English, Brazilian Portuguese or Spanish. Version 0.17.1 beta.

> [!IMPORTANT]
> **This mod only runs on the [Genesis Plus GX Steve](https://github.com/lordraphaelfox/genesis-plus-gx-steve) core in RetroArch, with CPU Speed at 500%.** On any other core it shows a warning screen. Since 0.16 it needs **v0.10 or newer** of that core, so update yours if you installed it before January 2027. [How to install](#how-to-install) takes you through it.

**[Download the mod (phantasy-star-iv-plus.bps)](../../raw/main/patches/phantasy-star-iv-plus.bps)**

Video: https://youtu.be/4h_qupE511w

![The party attacks and the camera moves in, in the 400-pixel picture](imagens/batalha.png)

![Rika casts Wat, with the name of the technique across the top](imagens/golpe.png)

![The battle menu: one button per command, with cost and description](imagens/menu-batalha.png)

![Piata in widescreen](imagens/cidade.png)

The file holds only the changes, about 1.5 MB. To play, you need your own Phantasy Star IV ROM.

- [What the mod changes](#what-the-mod-changes)
- [How to install](#how-to-install)
- [Controls](#controls)
- [Known limits](#known-limits)
- [About the source](#about-the-source)
- [Credits and license](#credits-and-license)

## What the mod changes

### Battle

- **New menus for six buttons.** Attack, Defend, Special (techniques and skills in one list), Combos, Items and Previous each have a button. The party menu repeats the last round, orders everyone to attack, runs macros or escapes.
- **Cards for the party**, with each face, HP and TP updating live, and the chosen action.
- **The list tells you what you're picking.** It has the cost, description, and whether the enemy is weak to it, resists it or is immune.
- **Combos on a list.** Only the ones you can do right now show up. One press gives the orders and the members act one after the other, so the combo comes out.
- **Strike Zoom and a moving camera.** It closes in on each attack and special, and looks over the shoulder of whoever shoots or casts at an enemy. Vehicle battles get the zoom too.
- **The game's blue boxes are gone from battle.** Damage lands as a big number next to whoever took it: white on an enemy, red on your party, green for healing, blue for TP.
- **Special attacks announce themselves.** The name of the technique, skill or combo opens in gold at the top of the screen, for enemies too.
- **Messages, experience and level-ups** come on a small card under the action, and the enemy you're aiming at has its name in the corner. With the MD3 controller setting, the original command menus stay.
- **Vehicle battles have their own console.** Each of the three vehicles gets a panel: one button per action on the right, and on the left a screen with the weapon, its range and power, and the game's messages. The screens move with the panel when the camera zooms.
- **Attackers go to their target and back**, with hit sparks and chips in the enemy's color.
- **Hold the defend button** to speed up the round.
- **If you lose**, you can try the same battle again or go back to your last save.
- **Five ways into a battle:** Shatter, Slashes, Whirlpool, Rush (the default) or the original.

### Field and menus

- **Start menu** with options, save, a journal that says where to go next and tracks the Hunters' Guild jobs, a map of what you've explored, party healing with techniques or with items, and the list of the 14 combos.
- **Special** takes the place of Technique and Skill in the field menu, with both in one place.
- **Items stack**, up to 20 of each, and the shop lets you buy several at once. In battle the item list shows only what can be used.
- **Equipment compared:** arrows show better or worse on the Equip screen, the shop shows the change in attack and defense for each character, and item, technique and skill lists have descriptions.
- **Diagonal walking**, and an optional double walking speed.

### Options

Six pages. Among the settings:

- English, Portuguese or Spanish. A screen with flags asks on the first boot.
- Controller: Xbox (default), MD3 (the original battle menus) or MD6.
- Experience and meseta at 1x, 2x or 4x. Random battles normal, half or none.
- Items that also restore TP (off by default), and TP that comes back as you walk (off, 1%, 2% or 5%, **1% by default**).
- Message speed, battle speed (both start at 1, the fastest) and button order, kept in each save.
- Strike Zoom, visual effects, colors, flashes, weather and light, living scenery, planet dive, vibration.
- Sound chip, battle cries and ambient sounds.
- A cheats page: HP always full, TP always full, enemies with 1 HP, endless meseta.

### Picture, light and effects

- **Widescreen**, 400 pixels on the map and in battle, with the sides of the title and the opening filled in.
- **A light for each place.** Fog, sand, snow and embers, glow from lamps, screens, lava and flames, darker caves, soft shadows.
- **The planet dive.** When you load a save, the view comes down from space to where you stopped.
- **Depth in the story panels**, a sea that shimmers on the world map, and dust under your feet.
- **Vivid colors** by default, with skin, faces and text left alone. Original colors are one option away.
- **Soft flashes** by default.

### Sound

- **Remastered music.** These are the same songs, replayed in high quality by the core. You can also pick the original chip or a clean version of it.
- **110 battle cries**, ten for each of the eleven characters, for attacks, techniques, getting hit and falling. They're wordless and made with AI.
- **Wind** behind the music in the open and in the snow.
- **Sound test** on the title screen.

### Saves

- Six slots plus an autosave that writes when you enter another area.
- You can save anywhere, dungeons included, and erase a slot.

### Translation and fixes

- The English script is **[Excalibur_Z's retranslation](https://github.com/ExcalZ/ps4-retranslation)**, made from the Japanese. It's built into this mod. I put the familiar names back (Chaz, Alys, Rune, Wren, Foi, Res).
- The Brazilian Portuguese and Spanish texts were written for this mod. The Spanish is neutral Latin American, with "ustedes".
- The bug fixes from lory90's disassembly are in, including **four balance changes** that Excalibur_Z's patch leaves out: Igglanova is immune to status effects like other bosses, the Psy-Robe protects against psychic attacks, Raja can't equip the Psycho Wand, and the Shadow Blade has a smaller stat penalty. The two enemies the game never used are back.

## How to install

### 1. Patch your ROM

| | |
|---|---|
| ROM you need | `Phantasy Star IV (USA)` (No-Intro), 3,145,728 bytes, CRC32 `FE236442` |
| Result | 6,881,280 bytes, CRC32 `04DE413C` |

Apply `phantasy-star-iv-plus.bps` to the original US ROM with [Flips](https://github.com/Sir-Walrus/Flips) or [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/). Don't apply it over another translation or hack. Name the result `Phantasy Star IV Plus.bin`.

### 2. Install the core

Get Genesis Plus GX Steve from [its page](https://github.com/lordraphaelfox/genesis-plus-gx-steve). There are files for Android (64 and 32-bit) and Windows (64-bit), plus a `.info` file.

- **Android:** in RetroArch, **Load Core > Install or Restore a Core**, and pick the `.so`.
- **Windows:** close RetroArch, put the `.dll` in the `cores` folder and the `.info` in the `info` folder.

### 3. Set it up

Open the game with Genesis Plus GX Steve and set **CPU Speed to 500%** in the core options.

The Xbox controller layout needs the remap file. Take both files from [retroarch](retroarch) and put them in RetroArch's config folder:

- `config/remaps/Genesis Plus GX Steve/Phantasy Star IV Plus.rmp`
- `config/Genesis Plus GX Steve/Phantasy Star IV Plus.opt` (my core options, CPU Speed included)

The file names have to match the ROM's name. If you'd rather not use the remap, set Controller to MD6 or MD3 in the game's options.

Vibration needs Controller set to Xbox. If your Android device buzzes instead of the pad, turn off device vibration in RetroArch's input settings.

## Controls

These are the battle buttons with the remap in place and Controller set to Xbox.

| Button | Does |
|---|---|
| X | Attack |
| Y | Special (techniques and skills) |
| A | Defend. Hold it to speed up the round |
| B | Previous |
| LB | Combos |
| RB | Items |
| LT | Party menu |
| RT | Repeat the last round |

On MD6: A attacks, B goes back, C defends, X is special, Y is combos, Z is items. The left stick works as the D-pad.

## Known limits

It's a beta.

- The backpack holds 40 different items, 20 of each.
- With a full backpack, swapping at a chest throws away the whole stack of the item you pick.
- With 40 different items, using one and swapping at the end of a battle can lose the new item.
- Unequipping something you already have 20 of loses that piece.
- A save made with a development build from before the item stacks keeps at most 20 of each.
- In MD3 mode, two characters can't use the same stack in the same round.
- Experience and meseta top out at 65,535 per battle.
- A new game writes over the autosave.
- "Try again" restarts the same battle. Against a party that can't win it, load your last save.
- I haven't tested loading a save made in the original game.
- In vehicle battles, the zoom cuts off the edge of the text on the left screen for a moment.
- At 100% CPU Speed battles slow down and some effects turn themselves off. Use 500%.
- On a slow device the core drops some effects to keep the speed.
- Netplay between two devices hasn't been tried, and vibration hasn't been checked on every controller.
- Savestates don't move between builds of the mod or between 64-bit and 32-bit cores. Normal saves do move between cores.

Found something broken? Open an [Issue](../../issues) with your device and what happened.

## About the source

[source/plus](source/plus) has the mod's own 68000 code and [source/tools](source/tools) the Python generators I wrote for it. The comments are in Portuguese. **They don't build on their own.** The game's disassembly, the hooks inside it, the retranslation's text engine, the translated script and every graphic taken from the game stay out of this repository, and some generators need them.

## Credits and license

Mod by SteveMauCarater, 2026, with code written by Claude, from Anthropic.

- **Excalibur_Z**, for the [Phantasy Star IV retranslation](https://github.com/ExcalZ/ps4-retranslation). His English script and text engine are under this mod, MIT licensed ([license](third-party/excalibur_z-LICENSE.txt), [his readme](third-party/excalibur_z-readme_template.txt)).
- **lory90**, for the disassembly and the bug fixes.

The battle cries are AI voices made with [VoxCPM2](https://huggingface.co/openbmb/VoxCPM2). The full list is in [CREDITS.md](CREDITS.md).

The mod's own code, text and images are under [CC BY-NC-SA 4.0](LICENSE). You can change and republish them with credit, as long as you don't sell them. The scripts in `source/tools` are [MIT](source/tools/LICENSE). Neither license covers other people's work or the game.

Phantasy Star IV is copyright SEGA. This is a free fan project with no connection to SEGA. There's no ROM here.
