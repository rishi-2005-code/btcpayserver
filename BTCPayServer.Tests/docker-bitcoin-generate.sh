#!/bin/bash

bitcoind_container_id="$(docker ps -q --filter label=com.docker.compose.project=btcpayservertests --filter label=com.docker.compose.service=bitcoind)" || exit $?
if [[ -z "$bitcoind_container_id" || "$bitcoind_container_id" == *$'\n'* ]]; then
    echo "Expected exactly one running BTCPay test bitcoind container." >&2
    exit 1
fi

address=$(docker exec "$bitcoind_container_id" bitcoin-cli -datadir="/data" getnewaddress) || exit $?
clean_address="${address//[$'\t\r\n']}"
if [[ -z "$clean_address" ]]; then
    echo "bitcoin-cli returned an empty mining address." >&2
    exit 1
fi
exec docker exec "$bitcoind_container_id" bitcoin-cli -datadir="/data" generatetoaddress "$@" "$clean_address"
