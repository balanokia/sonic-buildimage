# VRRP Integration Report (LTS v2)

## Scope

- Repository: `sonic-buildimage`
- Branch: `vrrp_pr1446_pr18617_pr20383_single-commit-LTS_v2`
- Date: 2026-07-03
- Objective: fix VRRP configuration programming failure in FRR path and capture RCA.

## Runtime Error Observed

- In `bgp` container (`frrcfgd`):
  - `AttributeError: 'list' object has no attribute 'split'`
- Call path points to:
  - `frrcfgd.py` -> `vrrp_handler`
  - iteration over `data['vip'].split(',')`

## Root Cause

- `vrrp_handler` and `vrrp6_handler` assumed `vip` always arrived as a comma-separated string.
- In this integration stream, `vip` can arrive as a list (for example from `vip@` style list encoding).
- Calling `.split(',')` on a list raises `AttributeError`, aborting handler execution and blocking VRRP commands from being sent to FRR `vrrpd`.

## Fix Applied

- File updated:
  - `src/sonic-frr-mgmt-framework/frrcfgd/frrcfgd.py`
- In both `vrrp_handler` and `vrrp6_handler`:
  - added list-safe normalization:
    - `as_list = lambda v: v if isinstance(v, list) else str(v).split(',')`
  - replaced direct `data[param].split(',')` usage with `as_list(data[param])`.

## RCA: Why issue did not occur in `patches_v3_nokia_master`

- Reference path:
  - `/home/brajarat/repo/cursor/vrrp/18jun2026_pr1446_sonic-buildimage-patches/patches_v3_nokia_master`
- That patch stream explicitly includes:
  - `0011-sonic-frr-mgmt-framework-vrrp-vip-list-fix.patch`
- Patch `0011` already applies the exact list-safe behavior in both handlers, so list-form VIP payloads are handled correctly there.
- Therefore, the crash is specific to integrations where patch `0011` (or equivalent code) was missing.

## Validation

- Python syntax check passed:
  - `python3 -m py_compile src/sonic-frr-mgmt-framework/frrcfgd/frrcfgd.py`
- Diff inspection confirms only intended VRRP VIP parsing updates and documentation/report additions.

## Files Updated

- `src/sonic-frr-mgmt-framework/frrcfgd/frrcfgd.py`
- `README.md`
- `REVIEW_REPORT_vrrp_pr1446_pr18617_pr20383_single_commit_LTS_v2.md`
