# Credits

Phantasy Star IV Plus is a mod by SteveMauCarater. The code was written by Claude, from Anthropic.

## The base of the mod

| What | Who | Terms | How it's used |
|---|---|---|---|
| [Phantasy Star IV: English Retranslation](https://github.com/ExcalZ/ps4-retranslation), v1.07 | Excalibur_Z, with Claude | MIT for the tools, text engines, documentation and the translated script ([copy](third-party/excalibur_z-LICENSE.txt)) | The mod is built on it. His English script and text engine are inside the `.bps`, with the character, technique and item names changed back to the 1995 ones |
| Phantasy Star IV disassembly and bug fixes ([mirror](https://github.com/squidfeatures/ps4disasm)) | lory90 (lory1990) | No formal license. Its disclaimer forbids commercial use | Base of the build. The fixes are inside the `.bps`. None of its source is in this repository |

The retranslation's readme ([template from his repository](third-party/excalibur_z-readme_template.txt)) says his patch may be freely redistributed as long as that readme goes with it and no fee is charged.

## Voices, fonts and ideas

| What | Who | How it's used |
|---|---|---|
| [VoxCPM2](https://huggingface.co/openbmb/VoxCPM2) (Apache-2.0) | OpenBMB | Generated the 110 battle cries from voice descriptions, with no recording of a real person as reference |
| Palatino Linotype Bold, Arial Bold, Impact and Perpetua Titling MT Bold | Linotype, Monotype | Letters of the battle menus and button icons, damage numbers and attack names, drawn as images. The font files aren't distributed |
| [PSIVRecomp](https://github.com/MotaviaWorks/PSIVRecomp) (GPL-3.0) | PsiLok / MotaviaWorks | Ideas and reference for widescreen, Strike Zoom, party cards, options and image effects. No code, art or sound |
| [Clair Obscur: Expedition 33](https://www.expedition33.com) | Sandfall Interactive | Inspiration for the style of the battle menus and damage numbers. The plates and buttons are drawn by code |

## Tools and documentation

- [Genesis Plus GX](https://github.com/ekeeke/Genesis-Plus-GX) by Charles MacDonald and Eke-Eke, and [Genesis Plus GX Wide](https://github.com/libretro/Genesis-Plus-GX-Wide) by heyjoeway and contributors, the base of the [Genesis Plus GX Steve](https://github.com/lordraphaelfox/genesis-plus-gx-steve) core.
- [Macro Assembler AS](http://john.ccac.rwth-aachen.de:8000/as/) by Alfred Arnold.
- [Flips](https://github.com/Sir-Walrus/Flips) by Alcaro, for the patch.
- The notes on the game inside the disassembly, by Nemesis, the Sonic Retro community, ValleyBell, FreshFeeling, Sixfortyfive, Zuccace, BGE and Flamewing.

Phantasy Star IV is copyright SEGA.
