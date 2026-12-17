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
