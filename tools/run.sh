#!/usr/bin/env bash
# Reuse the repository's Docker image and open its non-root Yocto shell.
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: tools/run.sh [--sudo] [--rebuild] [-- COMMAND [ARG...]]

Open an interactive shell at /work/build using schneios-creator:local.
Build the image when missing or when its inputs change. Use --rebuild to
invoke Docker's builder explicitly (its layer cache still applies).
Use --sudo when Docker requires administrator access.
Run from any directory; no BitBake build is started automatically.

The source checkout is mounted read-only. Docker volumes schneios-work,
schneios-downloads and schneios-sstate retain build data between sessions.
The Dockerfile refreshes /work/build/conf from the project build configuration
on startup. The currently configured machine is used.
Submodules are not checked on startup. Initialize them from a host terminal
before running BitBake; the container sees updates through its bind mounts.
EOF
}

docker_cmd=(docker)
rebuild=false
while (( $# )); do
    case "$1" in
        --sudo) docker_cmd=(sudo docker); shift ;;
        --rebuild) rebuild=true; shift ;;
        -h|--help) usage; exit 0 ;;
        --) shift; break ;;
        *) usage >&2; exit 2 ;;
    esac
done

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
command -v docker >/dev/null || { echo 'Docker is not installed.' >&2; exit 1; }
if ! "${docker_cmd[@]}" info >/dev/null; then
    echo 'Docker is unavailable. Check the daemon and permissions, or use --sudo.' >&2
    exit 1
fi

# Only these files are baked into the image. Source and gitlink changes are
# visible through bind mounts and do not require rebuilding the toolchain host.
image_tag=schneios-creator:local
input_hash=$(cd "$repo_dir" && sha256sum Dockerfile .dockerignore | sha256sum)
input_hash=${input_hash%% *}
image_hash=$("${docker_cmd[@]}" image inspect --format \
    '{{ index .Config.Labels "org.schneios.build-inputs" }}' "$image_tag" 2>/dev/null) || image_hash=''
if [[ "$rebuild" == true || "$image_hash" != "$input_hash" ]]; then
    "${docker_cmd[@]}" build --tag "$image_tag" \
        --label "org.schneios.build-inputs=$input_hash" \
        --file "$repo_dir/Dockerfile" "$repo_dir"
fi

# Keep the Dockerfile entrypoint and user. Initialize OE directly in the
# container command and stay in /work/build. Sibling mounts preserve the
# metadata's relative paths to layers and embedded boot artifacts.
terminal_args=(-i)
if [[ -t 0 && -t 1 ]]; then
    terminal_args+=(-t)
fi
if (( $# == 0 )); then
    set -- bash
fi
exec "${docker_cmd[@]}" run --rm "${terminal_args[@]}" \
    --workdir /work \
    --mount "type=bind,src=$repo_dir,dst=/project,readonly" \
    --mount "type=bind,src=$repo_dir/layers,dst=/work/layers,readonly" \
    --mount "type=bind,src=$repo_dir/embeddedsw,dst=/work/embeddedsw,readonly" \
    --mount type=volume,src=schneios-work,dst=/work \
    --mount type=volume,src=schneios-downloads,dst=/downloads \
    --mount type=volume,src=schneios-sstate,dst=/sstate \
    --env BUILD_DIR=/work/build \
    --env DL_DIR=/downloads \
    --env SSTATE_DIR=/sstate \
    --env 'BB_ENV_PASSTHROUGH_ADDITIONS=DL_DIR SSTATE_DIR' \
    "$image_tag" bash -c '
        source "$OE_CORE/oe-init-build-env" "$BUILD_DIR"
        # Exclude the empty import path added by OE to avoid loading build-dir caches.
        export PYTHONPATH="${PYTHONPATH%:}"
        exec "$@"
    ' -- "$@"
