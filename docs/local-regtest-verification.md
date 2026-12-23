# Local payment regression checklist

Use only an isolated Bitcoin regtest deployment, never a production store or real funds. Follow the upstream deployment instructions for the checked-out version.

1. Create a new test store and wallet; verify the network is regtest before generating an invoice.
2. Generate a fresh invoice and record its ID, requested amount, expiry and configured confirmation policy.
3. Pay from a separate regtest wallet. Observe invoice state before and after mining the required confirmations.
4. Repeat with an expired invoice, an underpayment and two partial payments. Compare states with the configured store policy rather than assuming universal transitions.
5. Replay a captured test webhook in a local consumer. Deduplicate by event identifier and verify authentication before processing; never paste signing secrets into logs.
6. Record version, network, expected and observed state, and any errors. Destroy the test wallet and store after the run.

This is a manual verification protocol, not evidence that the scenarios have passed.
