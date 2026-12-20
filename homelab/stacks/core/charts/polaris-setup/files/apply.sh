#!/bin/sh
set -eu
pip install --quiet --disable-pip-version-check "apache-polaris==${CLI_VERSION}"
python3 -c 'import os, sys; sys.stdout.write(os.path.expandvars(open("/setup/setup.yaml").read()))' > /tmp/setup.yaml
if grep -v '^ *#' /tmp/setup.yaml | grep -n '\${'; then echo "unset variables in setup.yaml" >&2; exit 1; fi

polaris_cli() {
  polaris --base-url "$POLARIS_URL" --client-id "$ROOT_CLIENT_ID" --client-secret "$ROOT_CLIENT_SECRET" --realm "$POLARIS_REALM" "$@"
}
polaris_cli setup apply /tmp/setup.yaml
# Pin credentials to the values in polaris-principals (setup apply generates random ones).
polaris_cli principals reset spark --new-client-id "$SPARK_CLIENT_ID" --new-client-secret "$SPARK_CLIENT_SECRET" >/dev/null
polaris_cli principals reset reader --new-client-id "$READER_CLIENT_ID" --new-client-secret "$READER_CLIENT_SECRET" >/dev/null
polaris_cli principals reset dbt --new-client-id "$DBT_CLIENT_ID" --new-client-secret "$DBT_CLIENT_SECRET" >/dev/null
echo "principal credentials set"
