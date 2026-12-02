# FutureToneGRUB

> A fan-made GRUB2 boot menu and "NOW LOADING" splash for Linux, inspired by
> *Hatsune Miku: Project DIVA Future Tone*. Made for Parrot OS at 1920x1080.

## Overview

I built FutureToneGRUB purely out of love for the game (*por amor al arte*).
I couldn't find a good Project DIVA GRUB theme anywhere, so I made one and I'm
sharing it to give something back to the Linux customization and Vocaloid
communities. It is non-commercial, it works with GRUB2 on Parrot OS and other
Debian-based distros, and it is part of my software-engineering portfolio.

## Features

- **Song-select style boot menu** (`theme.txt` + `diva-grub-bars.png`): modeled
  after the Future Tone song-select screen. The staggered bars and icons are part
  of the background, and GRUB's four boot entries line up on top of them with a
  pink highlight on the selected one.
- **"NOW LOADING" splash** (`loading-screen.png`): shown when you press Enter on
  a boot entry, with GRUB's "Loading Linux..." lines printed on top.
- **Helper dialogue box** ("Did you know you can always press **C** to access the
  terminal or **E** to access your EFI settings!") and a keyboard legend
  (**↑↓ Select / ⏎ Boot**), built into the menu artwork.
- Automatic boot countdown, UEFI and dual-boot friendly.

## Screenshots / Previews

| Boot menu | Loading screen |
|---|---|
| ![Boot menu](previews/menu-bars.png) | ![Loading screen](previews/loading-preview.png) |

## Files

| File | Used for |
|------|----------|
| `theme.txt` | The theme definition (positions, colors, fonts) |
| `diva-grub-bars.png` | Menu background (five empty bars, GRUB draws the text) |
| `divasel_*.png` | Selection outline around the highlighted entry |
| `loading-screen.png` | NOW LOADING screen (set through `GRUB_BACKGROUND`) |
| `terminal_box_*.png` | Box behind the "Loading Linux..." text |
| `RenogareRegular20.pf2` | Font (see installation step 4) |

The large artwork files (`diva-grub-bars.png`, `loading-screen.png`) are made
from third-party artwork (see [Credits & Legal Disclaimer](#credits--legal-disclaimer)),
so **check whether they are included in this repository** before you install.
If they are missing, add your own 1920x1080 PNGs with the same names.

Tips for your own images: leave the menu bars empty (GRUB draws the text), and
keep the bottom-left corner of the loading screen dark and plain, because GRUB
prints its "Loading Linux..." lines there.

## Installation (Parrot OS / Debian-based)

Tested on Parrot OS with GRUB 2 on UEFI, dual-booting Windows, 1920x1080 screen.

1. **Get the project**

   ```bash
   git clone https://github.com/Orwyui/Hatsune-Miku-Future-Tone-GRUB-THEME.git
   cd Hatsune-Miku-Future-Tone-GRUB-THEME
   ```

2. **Add the artwork** (see above) into this folder if it isn't already there.

3. **Copy the theme into GRUB's theme folder**

   ```bash
   sudo mkdir -p /boot/grub/themes/FutureToneGRUB
   sudo cp -r ./* /boot/grub/themes/FutureToneGRUB/
   ```

4. **Add the font.** The theme uses `RenogareRegular20.pf2`, which is not part of
   this repository. Copy it from the 1080p folder of
   [CelesteGRUB](https://github.com/suilven641/CelesteGRUB) into
   `/boot/grub/themes/FutureToneGRUB/`.

5. **Back up and edit your GRUB settings**

   ```bash
   sudo cp /etc/default/grub /etc/default/grub.bak
   sudo nano /etc/default/grub
   ```

   Set these lines (change existing ones instead of adding duplicates):

   ```bash
   GRUB_THEME="/boot/grub/themes/FutureToneGRUB/theme.txt"
   GRUB_BACKGROUND="/boot/grub/themes/FutureToneGRUB/loading-screen.png"
   GRUB_GFXMODE=1920x1080
   ```

   Save with `Ctrl+O`, `Enter`, then exit with `Ctrl+X`.

6. **Apply and reboot**

   ```bash
   sudo update-grub
   reboot
   ```

   `update-grub` should print `Found theme: /boot/grub/themes/FutureToneGRUB/theme.txt`.

## Customization tips

- **Why two settings?** `desktop-image` inside `theme.txt` draws the menu.
  `GRUB_BACKGROUND` is the picture behind GRUB's text screen, which is what you
  see right after pressing Enter.
- **Line the entries up with your own bars:** edit the `boot_menu` block in
  `theme.txt`: `top` (first entry), `item_height` + `item_spacing` (distance from
  bar to bar), `left` and `width` (text and outline position). `height` must be
  at least 4 x (`item_height` + `item_spacing`) or the list will scroll.
- **Colors:** `item_color` and `selected_item_color` set the text colors.
- **Entries cut off?** Long names such as "Windows Boot Manager (on /dev/...)" are
  clipped to the menu width. Use a smaller font or a wider menu.
- **Undo everything:** restore `/etc/default/grub.bak` and run `sudo update-grub`.

## Credits & Legal Disclaimer

**This is an unofficial, non-commercial fan project. It is not affiliated with,
endorsed by, or sponsored by SEGA, Crypton Future Media, or Sony Interactive
Entertainment.** It is shared for free, for personal use.

### License

My original `theme.txt` and custom layout edits (the selection and terminal-box
images) are released under the [MIT License](LICENSE). **Third-party artwork and
trademarks are excluded from the MIT License** and remain the property of their
owners. Characters licensed by Crypton are for **non-commercial use only**, so do
not sell this theme or include it in anything commercial.

### Attributions

Characters, used under Crypton's non-commercial fan-work terms (Piapro Character
License / [CC BY-NC 3.0](https://creativecommons.org/licenses/by-nc/3.0/)):

- Hatsune Miku, ©️ Crypton Future Media, Inc. 2007

[www.piapro.net](https://www.piapro.net) · [Crypton's license terms](https://piapro.net/intl/en_for_creators.html)

*Please note:* Crypton's CC BY-NC license covers the **original illustrations** of
the characters. It does not cover other artwork, 3DCG or game material.

Game material:

- *Hatsune Miku: Project DIVA Future Tone* ©️ SEGA. All rights reserved.
  Menu and loading-screen artwork in this project is inspired by the game's UI.

Trademarks:

- The PlayStation button symbols (Triangle, Circle, Cross, Square) and "PlayStation"
  are trademarks or registered trademarks of Sony Interactive Entertainment Inc.
  The shapes in the artwork are a stylistic homage only.

Thanks:

- [CelesteGRUB](https://github.com/suilven641/CelesteGRUB) by suilven641 (GPL-3.0)
  was the starting point for this project and is the source of the font file the
  theme uses. No CelesteGRUB files are included in this repository.
- Artwork text is set in Poppins (SIL Open Font License).

### Takedown requests

If you are a rights holder and want something changed or removed, please open an
issue and I'll respond promptly.

---

Made with love for the Linux and Vocaloid communities. If it helped you, a star on the
repo makes my day. ♪

— [Orwyui](https://github.com/Orwyui)
