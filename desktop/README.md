# Desktop integration

- `herm-set-wallpaper` and `herm-set-wallpaper.desktop`: put the HERM wallpaper on
  every XFCE monitor and workspace of the session that is starting. It asks the
  session which outputs exist and writes every layout xfdesktop 4.16 to 4.20 uses,
  then logs what it did to `~/.cache/herm-wallpaper.log`.
- The XFCE defaults that ship with the image live in
  `core/live-build/config/includes.chroot/etc/skel/.config/xfce4/`.
