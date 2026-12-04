<!-- markdownlint-disable -->
<div align="center">
  <img src="./data/icons/hicolor/scalable/apps/tech.digiroad.ImageFlow.svg" alt="Icon" width="128" height="128"/>
</div>
<h1 align="center">ImageFlow</h1>
<p align="center">Application for converting video files to high‑quality animated images.</p>
<p align="center">
  <img src="data/screenshots/dark.png" alt="ImageFlow"/>
</p>
<!-- markdownlint-enable -->


## Description

This application converts videos into animated **GIF**, **WebP**, and **AVIF** images using the **FFmpeg** library. You can configure key parameters, including output size, frame rate, filters (such as interpolation and dithering), palette-generation method, and maximum number of colors.


### Features

- All conversion parameters can be configured.
- Time range selection option.
- Preview of the result.
- Support for many formats.
- Intuitive and user-friendly interface.


### ToDo

- [x] Initial release.
- [x] WebP encoding options.
- [x] Time range selection.
- [x] AVIF support.
- [ ] WebP and AVIF preview.


## Installation

The built packages are available on the [releases](https://github.com/GS90/ImageFlow/releases) page.

### AppImage

The AppImage is a lightweight build based on your system's GTK4 and
`libadwaita` (>= 1.7) libraries, running on the system `python3-gi`
runtime.

**FFmpeg is required** — the conversion is done by the `ffmpeg` and
`ffprobe` tools, so without them the application will not work.

**GStreamer plugins are required** — video preview is done by GStreamer,
so without it the preview will not work.

```bash
sudo apt install ffmpeg gstreamer1.0-plugins-bad gstreamer1.0-libav
```

On systems without a full GNOME desktop, you may need to install the
GObject introspection packages manually — for example, on Ubuntu/Debian:

```bash
sudo apt install gir1.2-gtk-4.0 gir1.2-adw-1
```

On GNOME-based systems these packages are usually preinstalled.

### Flatpak

The latest official release can be downloaded from Flathub.

<a href='https://flathub.org/apps/details/tech.digiroad.ImageFlow'><img width='240' alt='Download on Flathub' src='https://flathub.org/api/badge?svg&locale=en'/></a>


### GNOME Builder

GNOME Builder offers the easiest method to build and test ImageFlow. Clone the repository and press the «Run Project» button to compile.


### Build from source

```
git clone https://github.com/GS90/ImageFlow
cd ImageFlow

meson setup build
ninja -C build install
```

By default, meson should install ImageFlow to `/usr/local`.


## License

ImageFlow is a [free software](https://www.gnu.org/philosophy/free-sw.html) and will always be free. It is released under the terms of the [GNU General Public License](./COPYING).


## Copyright

2026, [Golodnikov Sergey](https://github.com/GS90)
