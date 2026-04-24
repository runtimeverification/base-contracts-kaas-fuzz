# Running Foundry on KaaS (this fork)

## Repo / branch

- **GitHub:** `runtimeverification/base-contracts-kaas-fuzz`
- **Branch for fuzz harness:** `fuzz/target-a-kaas` (includes `test/multiproof/TargetAFuzz.t.sol`)

## `lib/` and `make deps`

Upstream **ignores `lib/`** (see `.gitignore`). You **must** run **`make deps`** before **`forge build` / `forge test`** (pinned `forge install` + manual clones). That can take several minutes and needs network.

The standard **KaaS compute Foundry workflow** (`kaas-cli run --mode container --test-mode forge`) does **not** run `make deps` for you today. Options:

1. **Vault / workflow customization:** add a step (or pre-hook) that runs `make deps` in the client checkout before `kaas-cli run ... forge`.
2. **Local parity (same as worker):** after `make deps`:
   ```bash
   kaas-cli run --mode container --test-mode forge \
     --extra-test-args "--match-contract TargetAFuzzTest"
   ```
3. **Heavier fuzz:** set `KAAS_FOUNDRY_PROFILE=ciheavy` (or export `FOUNDRY_PROFILE=ciheavy` before `kaas-cli`) when your runner forwards it.

## Typical KaaS / compute JSON fields

Map into your vault’s GitHub + KaaS variable blocks (names match `kaas-compute-template` Foundry workflow where applicable):

| Variable | Example value |
|----------|----------------|
| `GITHUB_ORG` | `runtimeverification` |
| `GITHUB_REPO` | `base-contracts-kaas-fuzz` |
| `GITHUB_BRANCH` | `fuzz/target-a-kaas` |
| `KAAS_EXTRA_TEST_ARGS` | `--match-contract TargetAFuzzTest` |
| `KAAS_FOUNDRY_PROFILE` | `default` or `ciheavy` |

**Important:** ensure the job runs **`make deps`** once per clean checkout (or caches `lib/` between runs).

## Reference

- Foundry + `kaas-cli`: `project-kaas/gitbook-kaas/guides/kaas-cli_forge_test.md`
- Workspace notes: `project-bounties/base-azul/docs/kaas-github-vault.md`
