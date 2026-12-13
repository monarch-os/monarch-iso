#!/bin/bash
# QEMU's optical drive skips archiso's automatic RAM copy on USB.
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
cd "$ROOT"

files=(
  configs/syslinux/archiso_sys-linux.cfg
  configs/syslinux/archiso_pxe-linux.cfg
  configs/grub/grub.cfg
  configs/grub/loopback.cfg
)
for file in "${files[@]}"; do
  count=0
  while read -r command args; do
    [[ $command == APPEND || ( $command == linux && $args == *vmlinuz* ) ]] || continue
    if [[ $args == *archiso_http_srv=* || " $args " != *" copytoram=n "* || $args == *copytoram=*copytoram=* ]]; then
      echo "Unsupported live boot entry in $file: $args" >&2
      exit 1
    fi
    ((count += 1))
  done <"$file"
  ((count >= 2)) || { echo "Missing live entries in $file" >&2; exit 1; }
done
echo "ok: all live boot entries keep the root image mounted"
