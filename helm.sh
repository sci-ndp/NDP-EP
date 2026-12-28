#!/usr/bin/env bash
# =============================================================================
#  NDP Endpoint installer for Kubernetes (Helm)
# =============================================================================
#  The installer lives in sci-ndp/ndp-ep-helm, beside the chart it installs.
#  This file only fetches it, so the URL the platform's create-endpoint page
#  points at keeps working. Every argument is passed through untouched.
#
#  --------------------------------------------------------------------------
#  Pinned to a chart release, not to a branch. Pointing at main would make
#  every push to ndp-ep-helm a deployment to every new installation, with
#  nothing in between to catch a mistake. The releases are at
#  https://github.com/sci-ndp/ndp-ep-helm/releases (tags ndp-ep-helm-<version>)
#
#  The script is fetched by the commit of that release, not by its tag: a tag
#  can be moved to other code after it was reviewed here, a commit cannot.
#
#  When a release is ready to be installed from, change PINNED_VERSION and
#  PINNED_COMMIT together. Changing only one runs the script of one release
#  with the chart of another. The commit of a release is given by:
#    git ls-remote https://github.com/sci-ndp/ndp-ep-helm \
#      refs/tags/ndp-ep-helm-<version>
#
#  The same version picks the chart that script installs (passed on as
#  NDP_EP_CHART_VERSION), so the script and the chart always come from the
#  same release.
#
#  Another release can be installed without changing this file. Its script is
#  fetched by tag, as only the pinned release has its commit recorded here:
#    NDP_EP_HELM_VERSION=0.2.0 bash helm.sh ...
#  --------------------------------------------------------------------------
set -euo pipefail

PINNED_VERSION="0.2.2"
PINNED_COMMIT="b25afc1f735dadcc49c03aec77127d1ca6a46ec0"

NDP_EP_HELM_VERSION="${NDP_EP_HELM_VERSION:-$PINNED_VERSION}"
if [[ "$NDP_EP_HELM_VERSION" == "$PINNED_VERSION" ]]; then
  ref="$PINNED_COMMIT"
else
  ref="ndp-ep-helm-${NDP_EP_HELM_VERSION}"
fi
INSTALLER="https://raw.githubusercontent.com/sci-ndp/ndp-ep-helm/${ref}/helm.sh"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# Downloaded to a file rather than piped straight into bash: with process
# substitution a failed download is an empty script, which bash runs happily
# and exits 0 from, and a broken connection could run half of one.
if ! curl -fsSL "$INSTALLER" -o "$work/helm.sh"; then
  echo "Could not download the NDP Endpoint installer for release ${NDP_EP_HELM_VERSION} from:" >&2
  echo "  $INSTALLER" >&2
  exit 1
fi

status=0
NDP_EP_CHART_VERSION="$NDP_EP_HELM_VERSION" bash "$work/helm.sh" "$@" || status=$?
exit "$status"
