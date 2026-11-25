#!/usr/bin/env bash
#
# Fetch the commercial artifacts used by the app-advisor-intro lab from the
# Spring Enterprise repository:
#
#   application-advisor-cli-linux-<version>.tar
#       The Application Advisor CLI.
#   tanzu-spring-maven-plugin-<version>.tar
#       A Maven repository (com/vmware/tanzu/spring/...) with the Tanzu Spring
#       Maven plugin and its commercial modules. The lab uses it to run
#       Application Advisor from the Maven build.
#
# Lab sessions have no internet access and no Spring Enterprise credentials, so
# both files are provided to them:
#   - deployed workshop: from the Google Cloud Storage bucket the lab-services
#     Deployment downloads them from, see
#     resources/apply/spring-enterprise-guides-app-advisor-intro.yaml. The
#     upload commands are printed at the end of this script.
#   - local run: from the root of this repository, where this script writes
#     them and run-lab-locally.sh picks them up.
#
# Prerequisites:
#   - Maven 3.6.3+ (`mvn` on the PATH, or MVN=/path/to/mvn)
#   - Access to the Spring Enterprise repository configured in
#     ~/.m2/settings.xml (or MAVEN_SETTINGS=/path/to/settings.xml), see
#     https://techdocs.broadcom.com/us/en/truesource-software/platform/truesource-spring-enterprise/commercial/tse/guide-artifact-repository-developers.html
#
# Usage:
#   ./fetch-app-advisor-artifacts.sh
#   ADVISOR_VERSION=1.7.2 PLUGIN_VERSION=1.0.0 ./fetch-app-advisor-artifacts.sh
#
set -euo pipefail

# Keep in sync with the versions used in the workshop content and in
# resources/apply/spring-enterprise-guides-app-advisor-intro.yaml.
ADVISOR_VERSION="${ADVISOR_VERSION:-1.7.2}"
PLUGIN_VERSION="${PLUGIN_VERSION:-1.0.0}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="${OUTPUT_DIR:-$ROOT_DIR}"
BUCKET="gs://academy-artifacts/spring/binaries"

GROUP_ID="com.vmware.tanzu.spring"
GROUP_PATH="com/vmware/tanzu/spring"
CLI_ARTIFACT="application-advisor-cli-linux"
PLUGIN_ARTIFACT="tanzu-spring-maven-plugin"
CLI_TAR="$CLI_ARTIFACT-$ADVISOR_VERSION.tar"
PLUGIN_TAR="$PLUGIN_ARTIFACT-$PLUGIN_VERSION.tar"

MVN="${MVN:-mvn}"
if ! command -v "$MVN" >/dev/null 2>&1; then
  # No Maven installed: use the most recent one downloaded by a Maven wrapper.
  MVN="$(ls -t "$HOME"/.m2/wrapper/dists/apache-maven-*/*/apache-maven-*/bin/mvn 2>/dev/null | head -n 1 || true)"
fi
if [ -z "$MVN" ] || ! command -v "$MVN" >/dev/null 2>&1; then
  echo "Error: Maven not found. Install it or set MVN=/path/to/mvn." >&2
  exit 1
fi

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT
REPO="$WORK_DIR/repository"

# Resolve into an empty local repository, so that it afterwards contains
# exactly what was downloaded.
resolve() {
  ( cd "$WORK_DIR" && "$MVN" -B -q ${MAVEN_SETTINGS:+-s "$MAVEN_SETTINGS"} \
      -Dmaven.repo.local="$REPO" \
      org.apache.maven.plugins:maven-dependency-plugin:3.6.1:get "$@" )
}

echo "==> Maven:  $MVN"
echo "==> Output: $OUTPUT_DIR"

echo "==> Fetching $GROUP_ID:$PLUGIN_ARTIFACT:$PLUGIN_VERSION"
resolve -Dartifact="$GROUP_ID:$PLUGIN_ARTIFACT:$PLUGIN_VERSION"
if [ ! -f "$REPO/$GROUP_PATH/$PLUGIN_ARTIFACT/$PLUGIN_VERSION/$PLUGIN_ARTIFACT-$PLUGIN_VERSION.jar" ]; then
  echo "Error: $PLUGIN_ARTIFACT-$PLUGIN_VERSION.jar was not downloaded." >&2
  exit 1
fi
# Maven records the repository an artifact was downloaded from and only reuses
# it for builds that have a repository with the same id. A lab session only
# knows the Maven Central mirror, so drop that bookkeeping: the artifacts then
# count as locally installed.
find "$REPO/com/vmware/tanzu" -type f \
  \( -name '_remote.repositories' -o -name '*.lastUpdated' \
     -o -name 'maven-metadata-*' -o -name 'resolver-status.properties' \) -delete
# Only the commercial artifacts are bundled. Everything else the plugin depends
# on is available from Maven Central, which sessions reach through a mirror.
COPYFILE_DISABLE=1 tar -cf "$OUTPUT_DIR/$PLUGIN_TAR" -C "$REPO" com/vmware/tanzu

echo "==> Fetching $GROUP_ID:$CLI_ARTIFACT:$ADVISOR_VERSION"
resolve -Dartifact="$GROUP_ID:$CLI_ARTIFACT:$ADVISOR_VERSION:tar" -Dtransitive=false
cp "$REPO/$GROUP_PATH/$CLI_ARTIFACT/$ADVISOR_VERSION/$CLI_TAR" "$OUTPUT_DIR/$CLI_TAR"

echo
echo "==> Created:"
( cd "$OUTPUT_DIR" && ls -lh "$CLI_TAR" "$PLUGIN_TAR" )
echo
echo "==> Upload both files for the deployed workshop (requires write access to the bucket):"
echo "    gcloud storage cp \"$OUTPUT_DIR/$CLI_TAR\" \"$BUCKET/$CLI_ARTIFACT/$CLI_TAR\""
echo "    gcloud storage cp \"$OUTPUT_DIR/$PLUGIN_TAR\" \"$BUCKET/$PLUGIN_ARTIFACT/$PLUGIN_TAR\""
