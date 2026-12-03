#!/bin/sh
# Copy the files to the host and run apply.sh there.
tar -C /files -cf - . | nsenter -t 1 -m -u -n -i -- sh -c '
  d=$(mktemp -d) && tar -xf - -C "$d" && DRY_RUN="$1" bash "$d/apply.sh"
  rc=$?; rm -rf "$d"; exit $rc' sh "${DRY_RUN:-1}"
