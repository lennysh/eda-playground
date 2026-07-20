# scripts/

Helpers for EDA playground demos.

| Script | Demo | Purpose |
|--------|------|---------|
| [`configure_opentrashmail_webhooks.sh`](configure_opentrashmail_webhooks.sh) | [OpenTrashmail Support Assist](../rulebooks/opentrashmail_support_assist.md) | Register per-address webhooks on OpenTrashmail pointing at an EDA webhook URL |
| [`ignore_test_stop_lxc.sh`](ignore_test_stop_lxc.sh) | [Proxmox](../rulebooks/proxmox_rulebook.md) | Aid intentional LXC stop tests |

## OpenTrashmail webhook setup

```bash
./configure_opentrashmail_webhooks.sh \
  --otm-url http://trashmail.example:8080 \
  --eda-url https://eda.example:5001/endpoint \
  --domain demo.example
```

Optional: `--secret 'hmac-secret'` and `--password` (OpenTrashmail site password header).
