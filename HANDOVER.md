# Handover
Read [governance milestones](https://github.com/Azesp/azesp-governance/blob/main/MILESTONES.md), verify repository state and applicable acceptance gates before selecting work.

## Package checks

Run `bash tests/check.sh /path/to/dotnet-sdk-10.0.405-linux-x64.tar.gz` on Linux. Confirm identical package hashes, exact public surface and local consumer success. Obtain fresh independent review on the final head and verify main before recording acceptance.

## Solution rollout (#3)
Codex interactive, owner-directed via Azesp/azesp-governance#184 and #90 comment 7666668245. Build the metadata assembly and run assertions from both solutions. Preserve reproducible packing, local package consumption and rejected attribute usage. Verify exact-head CI, both formats and configuration parity before independent acceptance. IDE verification remains pending. No publication or production pin change.
