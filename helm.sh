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
#  nothing in between to catch a mistake. Raise NDP_EP_HELM_VERSION when a
#  release is ready to be installed from; the releases are at
#  https://github.com/sci-ndp/ndp-ep-helm/releases (tags ndp-ep-helm-<version>)
#
#  The same version picks the chart that script installs (passed on as
#  NDP_EP_CHART_VERSION), so the script and the chart always come from the
#  same release.
#
#  Another release can be installed without changing this file:
#    NDP_EP_HELM_VERSION=0.2.0 bash helm.sh ...
#  --------------------------------------------------------------------------
set -euo pipefail

NDP_EP_HELM_VERSION="${NDP_EP_HELM_VERSION:-0.2.1}"
INSTALLER="https://raw.githubusercontent.com/sci-ndp/ndp-ep-helm/ndp-ep-helm-${NDP_EP_HELM_VERSION}/helm.sh"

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
