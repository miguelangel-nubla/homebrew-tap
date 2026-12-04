#!/bin/sh
# Makes a formula of a version. A formula of the release's archives, as ipv6ddns's from 0.32.0,
# has four URLs, each with its checksum, read from the release's checksums.txt. Any other builds
# from source: its source is the one of the tag given, and its checksum that source's.
#
#	./update.sh ipv6ddns v1.2.3
#
# The update workflow does it, for the latest release of each project.
set -eu
cd "$(dirname "$0")"
name=$1 tag=$2
formula=Formula/$name.rb

if grep -q '/releases/download/' "$formula"; then
version=${tag#v}
base="https://github.com/miguelangel-nubla/$name/releases/download/$tag"

sums=$(curl -fsSL "$base/checksums.txt")
tmp=$(mktemp)
cp "$formula" "$tmp"
sed -i.bak -E "s|^  version \".*\"\$|  version \"$version\"|" "$tmp"
for archive in Darwin_arm64 Darwin_x86_64 Linux_arm64 Linux_x86_64; do
	file=${name}_$archive.tar.gz
	sha=$(printf '%s\n' "$sums" | awk -v f="$file" '$2 == f {print $1}')
	[ -n "$sha" ] || {
		echo "update: $tag has no $file in its checksums.txt" >&2
		rm -f "$tmp" "$tmp.bak"
		exit 1
	}
	# The URL of the archive, and the checksum on the line after it.
	awk -v f="$file" -v url="$base/$file" -v sha="$sha" '
		index($0, "/" f "\"") { sub(/url ".*"/, "url \"" url "\""); print; next_sha = 1; next }
		next_sha && /sha256 "/ { sub(/sha256 ".*"/, "sha256 \"" sha "\""); next_sha = 0 }
		{ print }
	' "$tmp" >"$tmp.new"
	mv "$tmp.new" "$tmp"
done
cat "$tmp" >"$formula"
rm -f "$tmp" "$tmp.bak"
echo "update: $formula is of $tag"
exit 0
fi


url="https://github.com/miguelangel-nubla/$name/archive/refs/tags/$tag.tar.gz"
sha=$(curl -fsSL "$url" | shasum -a 256 | cut -d' ' -f1)

# Each of the two lines, once: a formula that has them otherwise is not changed in part.
[ "$(grep -c '^  url "' "$formula")" = 1 ] && [ "$(grep -c '^  sha256 "' "$formula")" = 1 ] || {
	echo "update: $formula has not one url and one sha256" >&2
	exit 1
}
tmp=$(mktemp)
sed -E "s|^  url \".*\"\$|  url \"$url\"|; s|^  sha256 \".*\"\$|  sha256 \"$sha\"|" "$formula" >"$tmp"
cat "$tmp" >"$formula"
rm -f "$tmp"
echo "update: $formula is of $tag, $sha"
