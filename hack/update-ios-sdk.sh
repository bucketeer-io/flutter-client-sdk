#!/usr/bin/env bash
# Updates the iOS SDK used by both CocoaPods (vendored XCFramework) and Swift Package Manager (Package.swift).
set -euo pipefail

VERSION="${1:?usage: $0 <ios-sdk-version, e.g. 2.4.0>}"
VERSION="${VERSION#v}"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FRAMEWORKS_DIR="${ROOT}/ios/Frameworks"
PACKAGE_SWIFT="${ROOT}/ios/bucketeer_flutter_client_sdk/Package.swift"
URL="https://github.com/bucketeer-io/ios-client-sdk/releases/download/v${VERSION}/Bucketeer.xcframework.zip"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "Downloading ${URL}"
curl --fail --location --silent --show-error --output "${TMP_DIR}/Bucketeer.xcframework.zip" "${URL}"
unzip -q "${TMP_DIR}/Bucketeer.xcframework.zip" -d "${TMP_DIR}"

if [ ! -f "${TMP_DIR}/Bucketeer.xcframework/Info.plist" ]; then
  echo "Bucketeer.xcframework not found in the release asset" >&2
  exit 1
fi

rm -rf "${FRAMEWORKS_DIR}/Bucketeer.xcframework"
mkdir -p "${FRAMEWORKS_DIR}"
mv "${TMP_DIR}/Bucketeer.xcframework" "${FRAMEWORKS_DIR}/"

sed -i.bak -E "s#(ios-client-sdk\.git\", exact: \")[^\"]+#\1${VERSION}#" "${PACKAGE_SWIFT}"
rm -f "${PACKAGE_SWIFT}.bak"

if ! grep -q "exact: \"${VERSION}\"" "${PACKAGE_SWIFT}"; then
  echo "Failed to update the ios-client-sdk version in ${PACKAGE_SWIFT}" >&2
  exit 1
fi

echo "Updated the iOS SDK to ${VERSION}"
