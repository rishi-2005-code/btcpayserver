# Webhook consumer test matrix

Use a local regtest store and a disposable consumer database. Verify webhook authentication using the upstream documentation for the installed version before business processing.

| Input | Expected consumer result |
| --- | --- |
| Valid event first delivery | One durable state transition |
| Identical event replay | No duplicate fulfillment |
| Invalid authentication | No state change |
| Event arrives out of order | Reconcile using authoritative invoice status |
| Consumer fails before durable write | Retry without losing the event |
| Consumer fails after durable write | Replay does not repeat side effects |

Record test event IDs, invoice IDs and outcomes without secrets or private wallet material. These are integration acceptance criteria, not reported test results.
