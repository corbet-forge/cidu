# cidu

<!-- ccid:security:begin (rendered by ccid render; do not edit by hand) -->
**Security and dependencies:** watched by Renovate (with OSV vulnerability alerts); an update is merged only when its tests pass. See the [security policy](SECURITY.md).
<!-- ccid:security:end -->

The users letter of the forge family `cid`: people, teams and access on the forges.

The packages of this letter are crates of one Cargo workspace.

| Package | Kind | What |
|---|---|---|
| `cfrgu` | library | Access mirroring of cfrg: the role map and grants, the identity map, the paced apply executor and the membership of copies. Moved here from the cfrg repository with its history. |

`cfrgu` takes the forge contract `cfrgf` from the [cidf](https://git.corbet.ch/corbet-forge/cidf) repository and the shared
primitives `cfrgl` from the [cidl](https://git.corbet.ch/corbet-forge/cidl) repository, each by git from its main.

CI is declared once, in `.ci/ccid.toml`: formatting, Clippy with warnings denied and the tests of the workspace
(`cargo test --workspace`; no network, no credentials).

The libraries are released on the forge only (a tag, a record and the package file on the forge release); consumers take them as git dependencies by revision.
