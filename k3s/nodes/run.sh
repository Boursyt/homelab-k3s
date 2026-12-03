#!/bin/sh
# Every 5 minutes: copy the files to the host and run apply.sh there.
# Ready only after a successful run, so a failing rollout stops at the first node.
rm -f /tmp/ok
while :; do
  tar -C /files -chf - --exclude='..*' . | nsenter -t 1 -m -u -n -i -- sh -c '
    d=$(mktemp -d) && tar -xf - -C "$d" && DRY_RUN="$1" bash "$d/apply.sh"
    rc=$?; rm -rf "$d"; exit $rc' sh "${DRY_RUN:-1}" || exit 1
  # a node joined with the taint takes pods once its configuration is applied
  if [ "${DRY_RUN:-1}" = 0 ]; then
    nsenter -t 1 -m -u -n -i -- sh -c '
      k3s kubectl --kubeconfig /dev/null --server https://192.168.1.200:6443 \
        --certificate-authority /var/lib/rancher/k3s/agent/server-ca.crt --token "$(cat)" \
        taint node "$(hostname)" homelab/unconfigured- >/dev/null 2>&1' \
      < /var/run/secrets/kubernetes.io/serviceaccount/token || true
  fi
  touch /tmp/ok
  sleep 300
done
