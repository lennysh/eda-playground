# Proxmox unexpected stop → remediate

Rulebook: [`proxmox_rulebook.yml`](proxmox_rulebook.yml)  
Source plugin: [`proxmox_monitor`](../plugins/event_source/proxmox_monitor.py)

Polls the Proxmox API. When a VM or LXC transitions from `running` to `stopped` unexpectedly, launches an AAP job template to start it again.

```text
proxmox_monitor (poll)
        ↓
  running → stopped (unexpected)
        ↓
run_job_template: Start Proxmox VM/LXC
```

## Activation vars

| Variable | Required | Description |
|----------|----------|-------------|
| `proxmox_host` | yes | Proxmox API host |
| `proxmox_node` | yes | Node name |
| `proxmox_user` | yes | e.g. `root@pam` |
| `proxmox_token_id` | yes | API token id |
| `proxmox_token_secret` | yes | API token secret |
| `proxmox_verify_ssl` | yes | `true` / `false` |

Poll interval is set in the rulebook (`delay: 30` seconds).

## Job template

The rulebook expects a Controller job template named **`Start Proxmox VM/LXC`** in organization **`DEMOLab`** (edit the rulebook if your org/JT names differ). Extra vars passed include `target_vmid`, `target_node`, `vm_name`, `instance_type` (`vm` or `lxc`), plus the Proxmox connection vars.

## Run locally

```bash
export ANSIBLE_LIBRARY="${PWD}/extensions/eda/plugins/event_source${ANSIBLE_LIBRARY:+:$ANSIBLE_LIBRARY}"

# vars file with proxmox_* keys, then:
ansible-rulebook \
  --rulebook extensions/eda/rulebooks/proxmox_rulebook.yml \
  --vars /path/to/proxmox-vars.yml \
  -i localhost, \
  --verbose
```

`run_job_template` needs Controller credentials configured for ansible-rulebook / the EDA activation.

## Testing notes

Intentional UI stops may still look like transitions depending on timing; use lab VMs and the helper under [`../scripts/ignore_test_stop_lxc.sh`](../scripts/ignore_test_stop_lxc.sh) when exercising ignore/test paths.
