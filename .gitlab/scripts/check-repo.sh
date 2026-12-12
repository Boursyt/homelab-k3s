#!/bin/sh
# Offline consistency checks. A failure means a manifest would silently not be deployed
# or breaks a repo convention. Run by the `repo-checks` CI job, and by .helpers/preflight.sh.
set -u
fail=0
err() { echo "FAIL: $*"; fail=1; }

ROOTS="k3s private-hosting public-hosting"
# directories holding data files for generators or non-manifest YAML
SKIP='/(config|nodes|values|dashboards)/'

# 1. every YAML next to a kustomization.yaml must be listed in it (else it is never deployed)
for k in $(find $ROOTS -name kustomization.yaml | sort); do
  d=$(dirname "$k")
  for f in "$d"/*.yaml; do
    b=$(basename "$f")
    [ "$b" = kustomization.yaml ] && continue
    grep -qF "$b" "$k" || err "$f is not listed in $k, it would not be deployed"
  done
done

# 2. every file listed in a kustomization.yaml exists
for k in $(find $ROOTS -name kustomization.yaml | sort); do
  d=$(dirname "$k")
  awk '/^resources:/ { s = 1; next } /^[^ ]/ { s = 0 } s && /^  - / { sub(/^  - /, ""); print }' "$k" | grep -vE '^(https?:|\.\./)' | while read -r r; do
    [ -e "$d/$r" ] || echo "FAIL: $k lists $r which does not exist"
  done
done | tee /tmp/check-repo.$$ ; [ -s /tmp/check-repo.$$ ] && fail=1; rm -f /tmp/check-repo.$$

# 3. Flux Kustomizations: file name = metadata.name, path exists, dependsOn exist
names=$(for f in k3s/flux/*/kustomization-*.yaml; do sed -n 's/^  name: //p' "$f" | head -1; done)
for f in k3s/flux/*/kustomization-*.yaml; do
  name=$(sed -n 's/^  name: //p' "$f" | head -1)
  path=$(sed -n 's/^  path: *\(\.\/\)\{0,1\}//p' "$f")
  [ "$(basename "$f")" = "kustomization-$name.yaml" ] || err "$f: file name does not match metadata.name $name"
  [ -d "$path" ] || err "$f: path $path does not exist"
  for dep in $(awk '/^  dependsOn:/ { s = 1; next } /^  [a-zA-Z]/ { s = 0 } s && /name:/ { sub(/.*name: */, ""); sub(/[ }].*/, ""); print }' "$f"); do
    echo "$names" | grep -qx "$dep" || err "$f: dependsOn $dep is not a Flux Kustomization"
  done
done

# 4. every deployable directory has a Flux Kustomization (k3s/flux/ itself is bootstrapped separately)
paths=$(sed -n 's/^  path: *\(\.\/\)\{0,1\}//p' k3s/flux/*/kustomization-*.yaml)
for k in $(find $ROOTS -mindepth 2 -maxdepth 2 -name kustomization.yaml | sort); do
  d=$(dirname "$k")
  case "$d" in k3s/flux) continue ;; esac
  echo "$paths" | grep -qx "$d" || err "$d has a kustomization.yaml but no Flux Kustomization points at it"
done

# 5. one object per manifest, file named after its kind
for f in $(find $ROOTS -name '*.yaml' | grep -vE "$SKIP" | sort); do
  b=$(basename "$f")
  [ "$b" = kustomization.yaml ] && continue
  n=$(grep -c '^kind:' "$f")
  [ "$n" -eq 0 ] && continue
  [ "$n" -gt 1 ] && { err "$f has $n objects, keep one object per file"; continue; }
  kind=$(sed -n 's/^kind: *//p' "$f" | tr 'A-Z' 'a-z')
  case "$b" in
    "$kind".yaml|"$kind"-*.yaml|"$kind".sops.yaml) ;;
    *) case "$kind:$b" in
         persistentvolume:pv-*|persistentvolumeclaim:pvc-*|helmchart:helm-*) ;;
         poddisruptionbudget:pdb-*|customresourcedefinition:crd-*) ;;
         *) err "$f: file name should start with the kind ($kind-<name>.yaml)" ;;
       esac ;;
  esac
done

# 6. SOPS files are encrypted, nothing in clear text under data/stringData
for f in $(find $ROOTS off-cluster -name '*.sops.yaml' | sort); do
  grep -q '^sops:' "$f" || { err "$f has no sops metadata, it is not encrypted"; continue; }
  awk -v f="$f" '
    /^(data|stringData):/ { s = 1; next }
    /^[^ ]/ { s = 0 }
    s && /^  [A-Za-z0-9_.-]+:/ && $0 !~ /ENC\[/ && $0 !~ /: *(""|\x27\x27)? *$/ { print "FAIL: " f " has a clear-text value: " $1; bad = 1 }
    END { exit bad }' "$f" || fail=1
done

# 7. no floating image tag
if find $ROOTS off-cluster -name '*.yaml' ! -name '*.sops.yaml' -exec grep -HnE '(image:|^ *tag:) *"?[^ "#]*:latest"? *$|^ *tag: *"?latest"? *$' {} +; then
  err "floating :latest tag, pin a version"
fi

# 8. a README table must only list files that exist
for r in $(find $ROOTS off-cluster -name README.md | sort); do
  d=$(dirname "$r")
  sed -n 's/^| `\([^`]*\)` *|.*/\1/p' "$r" | while read -r name; do
    case "$name" in *" "*|*"*"*|*"<"*) continue ;; esac
    echo "$name" | grep -qE '(\.(ya?ml|json|sh|conf|toml|service|timer|env|py|html|css|j2)|/)$' || continue
    [ -e "$d/$name" ] || echo "FAIL: $r lists $name which does not exist"
  done
done | tee /tmp/check-repo.$$ ; [ -s /tmp/check-repo.$$ ] && fail=1; rm -f /tmp/check-repo.$$

[ "$fail" -eq 0 ] && echo "repo checks: OK"
exit "$fail"
