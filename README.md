# FutureToneGRUB

> A fan-made GRUB2 boot menu and "NOW LOADING" splash for Linux, inspired by
> *Hatsune Miku: Project DIVA Future Tone*. Made for Parrot OS at 1920x1080.

## Overview

I built FutureToneGRUB purely out of love for the game (*por amor al arte*).
I couldn't find a good Project DIVA GRUB theme anywhere, so I made one and I'm
sharing it to give something back to the Linux customization and Vocaloid
communities. It is non-commercial, it works with GRUB2 on Parrot OS and other
Debian-based distros, and it is part of my software-engineering portfolio.
The layout and artwork edits were made by hand in Clip Studio Paint.

## Features

- **Song-select style boot menu** (`theme.txt` + `diva-grub-bars.png`): a
  pre-styled menu modeled after the Future Tone song-select screen. The staggered
  bars and icons are part of the background, and GRUB's entries line up on top of
  them.
- **Two "NOW LOADING... Booting your system" screens** with Vocaloid
  silhouettes and PlayStation-style geometric motifs. You choose one:
  `loading-screen.png` (option 1) or `loading-screen-2.png` (option 2). They
  appear when you press Enter on a boot entry.
- **Helper dialogue box** ("Did you know you can always press **C** to access the
  terminal or **E** to access your EFI settings!") and a keyboard legend
  (**↑↓ Select / ⏎ Boot**), built into the menu artwork.
- Glowing selection outline, full-screen text-mode settings, UEFI and
  dual-boot friendly.

## Screenshots / Previews

### Boot menu

![Boot menu](previews/menu-bars.png)

The preview shows the background artwork. On your screen GRUB draws your boot
entries on top of the bars.

### "NOW LOADING" screen: pick the one you like

| Option 1 | Option 2 |
|---|---|
| ![Loading screen option 1](previews/loading-1.png) | ![Loading screen option 2](previews/loading-2.png) |

> **Note:** I know the black bars on the second loading screen aren't the
> prettiest. I'll fix them in a future update.

## Artwork files

The theme needs these images. They are made from artwork owned by third
parties (see [Credits & Legal Disclaimer](#credits--legal-disclaimer)), so
**check whether they are included in this repository** before you install.
If they are missing, add your own 1920x1080 PNGs with these names:

| File | Used for |
|------|----------|
| `diva-grub-bars.png` | Menu background for `theme.txt` (five empty bars) |
| `loading-screen.png` | NOW LOADING screen, option 1 |
| `loading-screen-2.png` | NOW LOADING screen, option 2 |

Tips for your own images: leave the menu bars empty (GRUB draws the text), and
keep the top-left corner of the loading screen dark and plain, because GRUB
prints its "Loading Linux..." lines there.

## Requirements

- GRUB 2 on a Debian-based distro (tested on Parrot OS, UEFI, dual boot).
- A **1920x1080** screen. All positions in `theme.txt` are fixed pixel values for
  that size, so on other resolutions the entries will not line up with the bars.
  A version for other resolutions may come later.

## Known issues (v1.0)

- The black bars on the second "NOW LOADING" screen need a redo. I'll fix them in
  a future update.
- Long entry names (for example "Windows Boot Manager (on /dev/...)") are clipped
  to the menu width.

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

4. **Font.** Nothing to do: `PoppinsRegular20.pf2` (license in `OFL.txt`) is
   already in this folder and gets copied in step 3.

5. **Back up and edit your GRUB settings**

   ```bash
   sudo cp /etc/default/grub /etc/default/grub.bak
   sudo nano /etc/default/grub
   ```

   Set these lines (change existing ones instead of adding duplicates):

   ```bash
   GRUB_THEME="/boot/grub/themes/FutureToneGRUB/theme.txt"
   GRUB_BACKGROUND="/boot/grub/themes/FutureToneGRUB/loading-screen.png"   # or loading-screen-2.png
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

- **Switch the loading screen:** point `GRUB_BACKGROUND` to `loading-screen.png`
  or `loading-screen-2.png`, then run `sudo update-grub`.
- **Why two settings?** `desktop-image` inside the theme file draws the menu.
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

> **Please note:** everything in this section about SEGA, Crypton Future Media
> (Piapro) and Sony Interactive Entertainment, including the character credits,
> copyright lines, trademark notices and this disclaimer, is off limits. It
> must stay exactly as written. If you fork, share or modify this theme, do not
> remove, shorten or reword it.

### License

My original `theme.txt` and custom layout edits (the selection images and the
`terminal_box` images) are released under the
[MIT License](LICENSE). **Third-party artwork and trademarks are excluded from the
MIT License** and remain the property of their owners. Characters licensed by
Crypton are for **non-commercial use only**, so do not sell this theme or include
it in anything commercial.

### Attributions

Characters, used under Crypton's non-commercial fan-work terms (Piapro Character
License / [CC BY-NC 3.0](https://creativecommons.org/licenses/by-nc/3.0/)):

This project contains adaptations of the characters below, licensed for
non-commercial use under [CC BY-NC 3.0](https://creativecommons.org/licenses/by-nc/3.0/).

- Hatsune Miku, © Crypton Future Media, Inc. 2007
- Kagamine Rin, © Crypton Future Media, Inc. 2007
- Kagamine Len, © Crypton Future Media, Inc. 2007
- Megurine Luka, © Crypton Future Media, Inc. 2009
- MEIKO, © Crypton Future Media, Inc. 2004
- KAITO, © Crypton Future Media, Inc. 2006

[www.piapro.net](https://www.piapro.net) · [Crypton's license terms](https://piapro.net/intl/en_for_creators.html)

*Please note:* Crypton's CC BY-NC license covers the **original illustrations** of
the characters. It does not cover other artwork, 3DCG or game material.

Game material:

- *Hatsune Miku: Project DIVA Future Tone* © SEGA. All rights reserved.
  Menu and loading-screen artwork in this project is inspired by the game's UI.

Trademarks:

- The PlayStation button symbols (Triangle, Circle, Cross, Square) and "PlayStation"
  are trademarks or registered trademarks of Sony Interactive Entertainment Inc.
  The shapes in the artwork are a stylistic homage only.

Thanks:

- Font: Poppins (SIL Open Font License), converted to GRUB's `.pf2` format.
  The copyright notice and license are in `OFL.txt`.
- Artwork text is also set in Poppins.

### Takedown requests

If you are a rights holder and want something changed or removed, please open an
issue and I'll respond promptly.

---

Made with love for the Linux and Vocaloid communities. If it helped you, a star on the
repo makes my day. ♪

— [Orwyui](https://github.com/Orwyui)
