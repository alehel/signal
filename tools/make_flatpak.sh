#!/bin/sh
# Wraps the Linux build (build/linux/signal) in a flatpak: build/linux/Signal.flatpak. Run it on Linux, from the
# root of the project. It only needs flatpak itself, also on a computer with another kind of processor. The first time,
# it downloads the runtime from Flathub, about 260 MB.
set -e
id=io.github.alehel.Signal
runtime=25.08
work=$(mktemp -d)
app=$work/app

flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install -y --noninteractive --no-related --arch=x86_64 flathub org.freedesktop.Platform//$runtime
flatpak build-init --arch=x86_64 "$app" $id org.freedesktop.Platform org.freedesktop.Platform $runtime
install -Dm755 build/linux/signal "$app/files/bin/signal"
install -Dm644 icon.svg "$app/files/share/icons/hicolor/scalable/apps/$id.svg"
mkdir -p "$app/files/share/applications"
cat > "$app/files/share/applications/$id.desktop" <<END
[Desktop Entry]
Type=Application
Name=Signal
Comment=A first-contact puzzle
Exec=signal
Icon=$id
Categories=Game;LogicGame;
END
# Only the screen, the sound and the graphics card: no network, and no files of yours.
flatpak build-finish "$app" --command=signal --share=ipc --socket=x11 --socket=wayland --socket=pulseaudio --device=dri
flatpak build-export --arch=x86_64 "$work/repo" "$app"
flatpak build-bundle --arch=x86_64 --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo "$work/repo" build/linux/Signal.flatpak $id
rm -r "$work"
