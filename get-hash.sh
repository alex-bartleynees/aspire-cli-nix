VERSION="13.3.5"
URL_VERSION="13.3.5-preview.1.26270.6"

declare -A sysmap=(
  ["linux-x64"]="x86_64-linux"
  ["linux-arm64"]="aarch64-linux"
  ["osx-x64"]="x86_64-darwin"
  ["osx-arm64"]="aarch64-darwin"
)

for rid in linux-x64 linux-arm64 osx-x64 osx-arm64; do
  base32=$(nix-prefetch-url --type sha256 \
    "https://ci.dot.net/public/aspire/${URL_VERSION}/aspire-cli-${rid}-${VERSION}.tar.gz" 2>/dev/null)
  sri=$(nix hash convert --hash-algo sha256 --to sri "$base32" 2>/dev/null)
  echo "\"${sysmap[$rid]}\" = \"${sri}\";"
done
