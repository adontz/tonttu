#!/bin/bash

#!/bin/bash

clear

set -o errexit
set -o nounset
set -o pipefail

if [[ "${BASH_TRACE:-0}" == "1" ]]
then
    set -o xtrace
fi

cd "$(dirname "$0")"

umask 0022

if [[ ! -d .venv ]]
then
    python3 -m venv .venv
fi

"./.venv/bin/python" -m pip install --upgrade black Jinja2 pip pydantic
"./.venv/bin/python" ./render.py rb5009-chapiteau.json rb5009-chapiteau.j2 rb5009-chapiteau.rsc

ROUTER_IP="192.168.1.192"

SSH_OPTS=(
    -o StrictHostKeyChecking=no
    -o UserKnownHostsFile=/dev/null
    -o LogLevel=INFO
    -o ConnectTimeout=2
)

scp "${SSH_OPTS[@]}" "rb5009-chapiteau.rsc" "admin@${ROUTER_IP}:rb5009-chapiteau.rsc"

ssh "${SSH_OPTS[@]}" "admin@${ROUTER_IP}" "/system reset-configuration keep-users=yes no-defaults=yes run-after-reset=rb5009-chapiteau.rsc skip-backup=yes" || true

ping ${ROUTER_IP}
