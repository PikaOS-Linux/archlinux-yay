# Arch Linux with yay, for the containers pikman and Apx make with Distrobox.
FROM docker.io/library/archlinux:base-devel

# Arch's image leaves out manual pages and translations, which people expect to find.
RUN sed -i '/^NoExtract/d; /^NoProgressBar/d; s/^#\?ParallelDownloads.*/ParallelDownloads = 10/' /etc/pacman.conf

# Packages built from the AUR come without a second one for debugging.
RUN sed -i '/^OPTIONS=/s/ debug/ !debug/' /etc/makepkg.conf

# What Distrobox would otherwise install the first time the container starts (setup_pacman
# in its distrobox-init), minus the graphics drivers, which follow the computer.
RUN pacman -Syu --noconfirm --needed \
      bash-completion bc curl diffutils fish git gnupg inetutils iputils keyutils less lsof \
      man-db man-pages mlocate mtr ncurses nss-mdns openssh pigz pinentry procps-ng rsync \
      shadow tcpdump time traceroute tree tzdata unzip vte-common wget words xorg-xauth zip zsh

# makepkg refuses to run as root.
RUN useradd -m build \
 && su build -c 'git clone --depth 1 https://aur.archlinux.org/yay-bin.git /tmp/yay && cd /tmp/yay && makepkg --noconfirm' \
 && pacman -U --noconfirm /tmp/yay/yay-bin-[0-9]*.pkg.tar.* \
 && userdel -r build \
 && rm -rf /tmp/yay /var/cache/pacman/pkg/* \
 && yay --version

LABEL org.opencontainers.image.title="Arch Linux with yay" \
      org.opencontainers.image.source="https://github.com/PikaOS-Linux/archlinux-yay"
