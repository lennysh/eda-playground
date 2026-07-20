# OpenTrashmail → EDA → Support Assist

> Part of the [EDA Playground](../../../README.md). Rulebook activation vars: [`vars/opentrashmail_support_assist.example.yml`](vars/opentrashmail_support_assist.example.yml).

Customer-facing demo: an email hits [OpenTrashmail](https://github.com/HaschekSolutions/opentrashmail), which POSTs a JSON webhook to Event-Driven Ansible; rules launch existing **ansible-playground** Support Assist job templates.

| Demo | Trigger | Job template |
|------|---------|--------------|
| **1** Case create | To contains `support@` **or** subject starts with `CASE:` | `Demo \| Support Assist \| RH Case \| Create` |
| **2** AAP gather + case | To contains `aap-diag@` **or** subject starts with `COLLECT AAP` / `AAP DIAG` | `Demo \| Support Assist \| AAP API Gather \| Create Case` |
| **3** Case update | To contains `case-update@` **or** subject matches `UPDATE <8-digit id>` | `Demo \| Support Assist \| RH Case \| Update` |

Rulebook: [`opentrashmail_support_assist.yml`](opentrashmail_support_assist.yml)  
Example vars: [`vars/opentrashmail_support_assist.example.yml`](vars/opentrashmail_support_assist.example.yml)  
Playbooks/JTs: [ansible-playground `demo-support-assist`](https://github.com/lennysh/ansible-playground/tree/main/demo-support-assist)

## Flow

```mermaid
flowchart LR
  Email --> OpenTrashmail
  OpenTrashmail -->|"POST /endpoint"| Webhook["ansible.eda.webhook"]
  Webhook --> Match["match to / subject"]
  Match --> JT["run_job_template<br/>Support Assist demos"]
```

## Prerequisites

1. Support Assist job templates applied in AAP (`Playground | Apply CaC` in ansible-playground).
2. Offline token (+ AAP API credential for demo 2) on those JTs.
3. OpenTrashmail reachable for SMTP/API, with MX (or lab send via `swaks` to port 25).
4. EDA webhook URL **reachable from OpenTrashmail**. OpenTrashmail blocks webhooks to localhost/private IPs (SSRF protection) — use a public URL, tunnel (e.g. ngrok), or lab routing that OpenTrashmail allows.

## Configure OpenTrashmail webhook

Payload fields expected by the rulebook: `to`, `from`, `subject`, `body`.

```bash
# Global webhook (all addresses) — set WEBHOOK_URL in Docker/env, or:

curl -X POST "http://OPENTRASHMAIL/api/webhook/save/support@demo.example" \
  -d "enabled=true" \
  -d "webhook_url=https://EDA_HOST:5001/endpoint" \
  -d 'payload_template={"to":"{{to}}","from":"{{from}}","subject":"{{subject}}","body":"{{body}}"}' \
  -d "max_attempts=5"
```

Repeat for `aap-diag@demo.example` and `case-update@demo.example`, or point a single global `WEBHOOK_URL` at the same EDA endpoint and rely on rule conditions.

Optional HMAC: set `secret_key` on the OpenTrashmail webhook, uncomment `hmac_*` in the rulebook source, and set `webhook_hmac_secret` in vars.

## Activate the rulebook

**AAP EDA:** create a rulebook activation for this rulebook, pass extra vars from the example file. Set `aap_inventory` to the inventory’s **numeric ID** (not the name) — Controller’s launch API expects a pk. Ensure the activation’s AAP credential Host is `https://<gateway>/api/controller`.

**CLI (lab):**

```bash
cp extensions/eda/rulebooks/vars/opentrashmail_support_assist.example.yml /tmp/otm-vars.yml
# edit aap_organization, mailboxes, webhook_port

ansible-rulebook \
  --rulebook extensions/eda/rulebooks/opentrashmail_support_assist.yml \
  --vars /tmp/otm-vars.yml \
  -i inventory.yml \
  --verbose
```

`run_job_template` requires Controller credentials in the environment / EDA settings (not needed if you temporarily swap actions to `debug` while testing payload matching).

## Live demo script

1. Show EDA activation listening; show Support Assist JTs in Controller.
2. **Demo 1:** mail `support@demo.example` — subject `CASE: Jobs stuck in pending`, body with repro steps → RH Case Create job → new case on access.redhat.com.
3. **Demo 2:** mail `aap-diag@demo.example` — subject `COLLECT AAP: Controller API slow` → AAP API Gather Create Case → artifacts uploaded to new case.
4. **Demo 3:** mail `case-update@demo.example` — subject `UPDATE 01234567`, body `Customer confirmed fix; closing notes.` → RH Case Update adds the comment.

## Test without SMTP (curl)

Simulate OpenTrashmail’s POST:

```bash
# Demo 1
curl -sS -X POST "http://127.0.0.1:5001/endpoint" \
  -H 'Content-Type: application/json' \
  -d '{
    "to": "support@demo.example",
    "from": "ops@customer.example",
    "subject": "CASE: Jobs stuck in pending",
    "body": "Controller jobs remain pending for 15+ minutes."
  }'

# Demo 2
curl -sS -X POST "http://127.0.0.1:5001/endpoint" \
  -H 'Content-Type: application/json' \
  -d '{
    "to": "aap-diag@demo.example",
    "from": "ops@customer.example",
    "subject": "COLLECT AAP: API timeouts",
    "body": "Please collect controller diagnostics."
  }'

# Demo 3 — replace case id with a real 8-digit case number
curl -sS -X POST "http://127.0.0.1:5001/endpoint" \
  -H 'Content-Type: application/json' \
  -d '{
    "to": "case-update@demo.example",
    "from": "ops@customer.example",
    "subject": "UPDATE 01234567",
    "body": "Adding automated follow-up comment from EDA demo."
  }'
```

## Notes

- Rule order: update and AAP gather are evaluated before generic `support@` / `CASE:` create.
- Demo 3 takes `case_id` from `payload.case_id` if set, otherwise the **last token** of `subject` (e.g. `UPDATE 04497871` → `04497871`). ansible-rulebook actions do not support Ansible’s `regex_search` filter.
- Demo 2 needs the AAP API credential on the gather JT and a reachable AAP API.
- For dry runs, set the debug rule `enabled: true` and temporarily disable the `run_job_template` rules, or point org/JT names at a no-op template.
