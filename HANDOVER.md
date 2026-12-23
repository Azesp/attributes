# Handover
Read [governance milestones](https://github.com/Azesp/azesp-governance/blob/main/MILESTONES.md), verify repository state and applicable acceptance gates before selecting work.

## Package checks

Run `bash tests/check.sh /path/to/dotnet-sdk-10.0.405-linux-x64.tar.gz` on Linux. Confirm identical package hashes, exact public surface and local consumer success. Obtain fresh independent review on the final head and verify main before recording acceptance.

## Solution rollout (#3)
Codex interactive, owner-directed via Azesp/azesp-governance#184 and #90 comment 7666668245. Build the metadata assembly and run assertions from both solutions. Preserve reproducible packing, local package consumption and rejected attribute usage. Verify exact-head CI, both formats and configuration parity before independent acceptance. IDE verification remains pending. No publication or production pin change.

## Independent review follow-up (SOL-03)

Inventory every C#, F# and VB project below the solution root, including generated source trees. Only .git, bin and obj directories are ignored. A nested project missing from both files must fail validation. Symlinks are unsupported.

Public same-repository PRs and main pushes only. Fork, unavailable head, private source, incomplete tree, submodule and mismatched archive inputs fail closed. The contents-read token is used only to request the immutable Git tree. The job checks each public archive file against its Git blob ID before running repository code. No privileged target event or fallback to a different revision. The isolated SDK still uses empty or local package sources and retains the independent fixtures.

## SOL-05/06/07 review corrections

Codex interactive, issue #3. Reject unsupported SLNX attributes, nested projects, folder nesting and configuration overrides. Retain explicit Debug and Release Any CPU mappings in SLN and SDK defaults in SLNX. Validate tar inventory, Git object IDs, entry types and executable flags before executing any repository code. Reject unexpected or missing paths and compare the materialized tree. Canonical sources live in Azesp/azesp-governance under scripts/library-solutions. Run python3 scripts/check-solution-copies.py /path/to/sibling-checkouts from governance to detect drift.

## Quality continuation #5

Codex now owns Kiro’s existing kiro/12-quality-fixes branch. Preserve the signed-SDK offline package checks and the separate native xUnit v3 workflow. Verify both contract and coverage evidence. No public API or production dependency change. An empty assembly cannot supply executable coverage and needs governance disposition before acceptance.

## Reporting #5

Codex interactive. Solution omission check and shell syntax passed. Verify exact-head CI and downloads before acceptance. Independent review required. Do not adopt new reporting pins until reviewed upstream.
