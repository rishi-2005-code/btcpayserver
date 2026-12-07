#!/bin/bash

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/BTCPayServer/bin/Release/publish/" || exit 1
exec dotnet "BTCPayServer.dll" "$@"
