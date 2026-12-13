#!/bin/bash
#
# Every boot entry that loads the live system must pin copytoram=n. The
# archiso hook defaults to copytoram=auto, which copies the airootfs to RAM and
# unmounts the boot medium whenever the image is under 4 GiB and the machine
# has RAM to spare. The root image is deliberately kept outside the airootfs
# and streamed from that medium, so it disappears with the mount. The QEMU
# tests boot the ISO as an optical disc, the one case the auto rule excludes.
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
cd "$ROOT"

files=(
  configs/syslinux/archiso_sys-linux.cfg
  configs/syslinux/archiso_pxe-linux.cfg
  configs/grub/grub.cfg
  configs/grub/loopback.cfg
)
entries=$(grep -hE '^[[:space:]]*(APPEND|linux)[[:space:]].*archisobasedir=' "${files[@]}")

count=$(printf '%s\n' "$entries" | wc -l)
[[ $count -ge 9 ]] || { echo "expected at least 9 boot entries, found $count"; exit 1; }

fail=0
while IFS= read -r line; do
  if ! grep -qE '(^|[[:space:]])copytoram=n([[:space:]]|$)' <<<"$line"; then
    echo "boot entry without copytoram=n: $line"
    fail=1
  fi
done <<<"$entries"

((fail == 0)) && echo "ok: $count boot entries pin copytoram=n"
exit "$fail"
