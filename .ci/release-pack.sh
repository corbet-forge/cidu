#!/usr/bin/env bash
# The package file of the cidu library, made by the release run (`cidr release build`; the tests ran on the commit):
#   a source archive of the crate's directory, named cfrgu-<version>-src.tar.gz, left in CIDR_RELEASE_DIR.
# `cargo package` refuses this crate (its git dependencies name no version), so the directory is archived as it stands.
# The version and the output directory come from the release run; promotion adds SHA256SUMS.
set -euo pipefail
: "${CIDR_RELEASE_DIR:?run by cidr release build}"
: "${CIDR_RELEASE_VERSION:?run by cidr release build}"
: "${CIDR_RELEASE_PROGRAM:?run by cidr release build}"
# The released programs, as directory:package (every package of the list must say the release's version).
# cidr hands one program per build (`CIDR_RELEASE_PROGRAM` is that program's name in .ci/release.toml); only it is built.
all_programs=(cfrgu:cfrgu)
programs=()
for program in "${all_programs[@]}"; do
  [ "${program%%:*}" = "$CIDR_RELEASE_PROGRAM" ] && programs+=("$program")
done
[ "${#programs[@]}" -eq 1 ] || { echo "CIDR_RELEASE_PROGRAM=$CIDR_RELEASE_PROGRAM names no released program" >&2; exit 1; }
root=$(git rev-parse --show-toplevel)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git -C "$root" archive HEAD | tar -x -C "$work"
export CARGO_TARGET_DIR="$work/target"
# No compiler wrapper of the job's environment may touch the release's bytes.
export RUSTC_WRAPPER='' RUSTC_WORKSPACE_WRAPPER='' CARGO_BUILD_RUSTC_WRAPPER='' CARGO_BUILD_RUSTC_WORKSPACE_WRAPPER=''
for program in "${programs[@]}"; do
  dir=${program%%:*}
  rest=${program#*:}
  crate_version=$(cd "$work" && cargo pkgid -p "$rest" | sed 's/.*#//')
  [ "$crate_version" = "$CIDR_RELEASE_VERSION" ] || { echo "$dir/Cargo.toml does not say version $CIDR_RELEASE_VERSION (says $crate_version)" >&2; exit 1; }
done
# The toolchain is part of what the checksum means: say which one made this file.
rustc -vV >&2
for program in "${programs[@]}"; do
  dir=${program%%:*}
  out="$CIDR_RELEASE_DIR/$dir-${CIDR_RELEASE_VERSION}-src.tar.gz"
  # A tree (HEAD:<dir>) carries no commit time, so git would stamp every entry with the time of the run; the commit's time makes the
  # archive the same bytes on every rebuild.
  git -C "$root" archive --format=tar.gz --mtime="@$(git -C "$root" log -1 --format=%ct HEAD)" --prefix="$dir-$CIDR_RELEASE_VERSION/" "HEAD:$dir" > "$out"
done
