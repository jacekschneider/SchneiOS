# AGENTS.md — SchneiOS

SchneiOS is a Yocto/OpenEmbedded distribution. This repository owns the Docker
build environment, `build/conf/` and dependency pins. The project-owned
[meta-schneios](https://github.com/jacekschneider/meta-schneios) submodule at
`layers/meta-schneios/` owns the distro, machines, images and board support.

## Making changes

- Keep solutions minimal and readable by eliminating unnecessary lines of code.
- Always license SchneiOS recipes under MITNC 1.1 and preserve third-party software licenses.
- Work on a task branch or isolated worktree. Check status in the parent and
  affected submodules first. Preserve local edits and follow child repository
  instructions. For general maintenance, check existing issues and PRs, establish
  a build baseline and prioritize regressions, security and compatible updates.
- Put project-specific recipes, `.bbappend` files, patches and configuration in
  `meta-schneios`. Start with `conf/machine/` for board settings and
  `recipes-core/images/` for image targets. Keep the README, platform status and
  existing SchneiOS branding consistent with verified behavior.
- Preserve recursive Git submodules, `.gitmodules`, repository boundaries and
  mode `160000` gitlinks. Changes to submodule membership, paths or URLs require
  explicit owner approval. Verify URLs before running
  `git submodule update --init --recursive` in a clean or isolated checkout.
- Check the Yocto series and layer compatibility before updating a pin. Commit
  child changes first and verify each revision is reachable from its authorized
  remote before proposing its parent gitlink. Check `git diff --submodule=log`.
  Retain the previous known-good pin if the candidate build failure is unresolved.

## Building and checking changes

- Run **all** OE initialization, BitBake commands, builds and build tests as
  `schneios-creator` inside the image built from this repository's `Dockerfile`.
  Use the authorized Docker interface. If unavailable, report the build as
  **BLOCKED** with its cause and continue work that needs no build. Never use
  a host build, privileged container or Docker socket mount as a workaround.
- Verify `/project` contains the pinned checkout and the active build directory
  resolves `${TOPDIR}/../layers` to its layers. Preserve tracked `build/conf/`.
  Isolate machine outputs, reuse `/downloads` and `/sstate`, and size parallelism
  to available CPU, RAM and disk.
- Use `DISTRO = "schneios"`. Build the affected machine for board-specific
  changes and attempt both machines for integration updates.

  | Platform | `MACHINE` | Configuration |
  | --- | --- | --- |
  | Raspberry Pi 4 | `rpi4-schneios` | Check Pi-specific image and boot settings. |
  | Zynq-7010-1C | `zynq-generic-schneios` | Preserve `fsbl-fw`, `XILINX_WITH_ESW = "generic"` and the `xilinx` license flag. |

- Keep Zynq-specific settings scoped to Zynq. Confirm the selected image recipe
  and boot dependencies in the checkout. Inside Docker, check active layers with
  `bitbake-layers show-layers`, parse with `bitbake -p`, then build the full image
  and required firmware. Recheck final pins from a clean checkout when possible.
- Trace failures to the first failing task's `log.do_*`. Rerun the affected task
  and full image after fixing the cause. Preserve QA, tests, security settings
  and license checks. Flashing hardware or writing boot media requires explicit
  authorization.

## Submitting changes

- Make one commit per logical change in the repository that owns it. Check
  `git log --oneline -- <path>` for local conventions. Explain why the change is
  needed and how it was checked. Exclude caches, build outputs and credentials.
- For each attempted build, report machine, target, revisions, Docker image ID,
  commands, exit status, material warnings and artifacts with available checksums.
  Identify skipped checks and blockers. Keep private logs and secrets out of reports.
- Prepare local commits or patches. Push branches and open PRs only with explicit
  authorization. For linked PRs, identify the child change and merge order.
  The code owner performs review, final validation, acceptance and merge.
