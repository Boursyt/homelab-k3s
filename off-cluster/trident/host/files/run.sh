#!/bin/sh
# Every 5 minutes: copy the files to the host and run apply.sh there.
# The container stays up (doco-cd treats an exited one as a failed deployment).
while :; do
  tar -C /files -cf - . | nsenter -t 1 -m -u -n -i -- sh -c '
    d=$(mktemp -d) && tar -xf - -C "$d" && DRY_RUN="$1" bash "$d/apply.sh"
    rc=$?; rm -rf "$d"; exit $rc' sh "${DRY_RUN:-1}" || exit 1
  sleep 300
done
