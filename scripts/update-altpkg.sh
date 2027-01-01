#!/bin/sh
# Adds the newest releases of altpkg and altpkg-gui, and drops the testing version before
# them. Stable versions stay. Makes one commit for each package, but does not push.
# Works on any distribution. Needs gh, and GH_TOKEN if gh is not logged in.
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

fail() { echo "Error: $*" >&2; exit 1; }

for name in altpkg altpkg-gui; do
    dir=app-portage/$name
    # New releases are marked as pre-releases, so the "latest" one is an old one
    version=$(gh release list --repo "centi07/$name" --exclude-drafts --limit 30 --json tagName --jq '.[].tagName' |
        sed -n 's/^v\([0-9][0-9.]*\)$/\1/p' | sort -V | tail -n 1)
    [ -n "$version" ] || fail "No release of $name."
    old=$(find "$dir" -name '*.ebuild' | sed "s|.*/$name-\(.*\)\.ebuild|\1|" | sort -V | tail -n 1)
    [ -n "$old" ] || fail "No ebuild of $name."
    # Nothing to do, or the overlay is newer
    [ "$(printf '%s\n' "$old" "$version" | sort -V | tail -n 1)" != "$old" ] || continue

    file=$name-$version.tar.gz
    gh release download "v$version" --repo "centi07/$name" --pattern "$file" --pattern SHA256SUMS --dir "$work/$name"
    (cd "$work/$name" && grep "[ *]$file\$" SHA256SUMS | sha256sum --check --strict --quiet -)
    ebuild=$dir/$name-$version.ebuild
    cp "$dir/$name-$old.ebuild" "$ebuild"
    sed -i 's/^KEYWORDS=.*/KEYWORDS="~amd64 ~arm64"/' "$ebuild"

    if [ "$name" = altpkg-gui ]; then
        # The README says which altpkg it needs
        needed=$(tar -xOf "$work/$name/$file" "$name-$version/README.md" |
            sed -n 's|.*altpkg/releases) \([0-9][0-9.]*\) or newer.*|\1|p')
        [ -n "$needed" ] || fail "No version of altpkg in the README of $name."
        newest=$(find app-portage/altpkg -name '*.ebuild' | sed 's|.*/altpkg-\(.*\)\.ebuild|\1|' | sort -V | tail -n 1)
        [ "$(printf '%s\n' "$needed" "$newest" | sort -V | tail -n 1)" = "$newest" ] ||
            fail "$name $version needs altpkg $needed, which has no release."
        sed -i "s|>=app-portage/altpkg-[0-9.]*|>=app-portage/altpkg-$needed|" "$ebuild"
    fi

    message="app-portage/$name: add $version"
    if grep -q '^KEYWORDS="~' "$dir/$name-$old.ebuild"; then
        rm "$dir/$name-$old.ebuild"
        sed -i "/^DIST $name-$old\.tar\.gz /d" "$dir/Manifest"
        message="$message, drop $old"
    fi
    echo "DIST $file $(stat -c %s "$work/$name/$file")" \
        "BLAKE2B $(b2sum "$work/$name/$file" | cut -d' ' -f1)" \
        "SHA512 $(sha512sum "$work/$name/$file" | cut -d' ' -f1)" >> "$dir/Manifest"
    LC_ALL=C sort -o "$dir/Manifest" "$dir/Manifest"
    git add --all "$dir"
    git commit --quiet -m "$message"
    echo "$message"
done
