# Makefile guide

This repository uses the `Makefile` as a small command-line interface for the documentation build and validation workflow. It keeps the common commands, paths, and container settings in one place so contributors can build the OpenShift documentation consistently without memorizing the underlying Docker or validation commands.

## Quick start

From the repository root, run:

```sh
make help
```

The default workflow is:

```sh
make validate   # Check the main DITA map and referenced content
make build      # Build the main map as HTML5
make preview    # Build and serve the generated HTML locally
```

The default preview URL is <http://localhost:8000>.

## Available targets

### `make help`

Prints the most commonly used targets and variable overrides. This is useful when you are new to the repository or need a reminder of the available build options.

### `make build`

Builds the selected DITA map as HTML5 using the pinned DITA-OT Docker image defined in `DITA_IMAGE`.

The build runs through `docker compose`, mounts the repository at `/workspace` in the container, and writes generated files to `build/html5` by default. The generated `build/` directory is ignored by Git.

```sh
make build
```

Build a different DITA map:

```sh
make build DITA_MAP=src/5/5-0/networking/ocp-5-0-networking.ditamap
```

Use a different output directory:

```sh
make build BUILD_DIR=/tmp/openshift-aem-build
```

### `make preview`

Builds the selected map and then starts Python's simple HTTP server against the generated HTML5 output. The server stays attached to the terminal until you press `Ctrl-C`.

```sh
make preview
```

Choose another port when the default port is already in use:

```sh
make preview PORT=8080
```

After editing DITA files, stop the server, run `make preview` again, and refresh the browser to rebuild and serve the latest content.

### `make validate`

Runs the external DITA validation tool against the main navigation map and its referenced content. By default, the validator is expected at:

```text
../dita-validation-tools/bin/dita-validate
```

Run the default validation:

```sh
make validate
```

Use a different validation-tools checkout:

```sh
make validate DITA_TOOLS=/path/to/dita-validation-tools
```

Validate a different map:

```sh
make validate DITA_MAP=src/5/5-0/networking/ocp-5-0-networking.ditamap
```

### `make apply-validation-fixes`

Applies every patch in `validation-fixes/` to the working tree. The target is idempotent: patches that are already applied are reported and skipped.

```sh
make apply-validation-fixes
```

Use this when a validation or build workflow needs the repository-local compatibility fixes. Review the working-tree diff before committing; applying a fix changes files under source control.

### `make unapply-validation-fixes`

Reverses the patches in `validation-fixes/` in reverse order. Patches that are already unapplied are skipped.

```sh
make unapply-validation-fixes
```

This is useful for returning the working tree to its unpatched state after a local validation run.

### `make validate-networking`

Temporarily applies all patches in `validation-fixes/`, validates the networking map within the networking scope, and automatically removes the patches when the command exits. Cleanup also runs if the validation command is interrupted.

```sh
make validate-networking
```

The target validates:

```text
src/5/5-0/networking/ocp-5-0-networking.ditamap
```

against:

```text
src/5/5-0/networking
```

Because the target applies and removes patches automatically, it is the preferred command for validating networking content when those build fixes are required.

## Configurable variables

The Makefile supports command-line variable overrides. The defaults are:

| Variable | Default | Purpose |
| --- | --- | --- |
| `DOCKER` | `/usr/local/bin/docker` | Docker executable used to run Compose commands. |
| `DITA_IMAGE` | `ghcr.io/dita-ot/dita-ot:4.4.1` | Pinned DITA-OT image used by the HTML5 build. |
| `DITA_TOOLS` | `../dita-validation-tools` | Checkout containing `bin/dita-validate`. |
| `PROJECT_ROOT` | Current repository directory | Root passed to the validator. |
| `CONTENT_ROOT` | `src` | Content directory passed to the validator. |
| `DITA_MAP` | `src/5/5-0/ocp-5-0-navigation.ditamap` | Map used by `build` and `validate`. |
| `NETWORKING_MAP` | `src/5/5-0/networking/ocp-5-0-networking.ditamap` | Map used by `validate-networking`. |
| `BUILD_DIR` | `build` | Root directory for generated output. |
| `PREVIEW_DIR` | `build/html5` | Directory served by `preview`. |
| `PORT` | `8000` | Local HTTP port used by `preview`. |

For example, the following builds a custom map with a custom Docker executable and output directory:

```sh
make build \
  DOCKER=docker \
  DITA_MAP=src/5/5-0/ocp-5-0-navigation.ditamap \
  BUILD_DIR=/tmp/aem-html
```

When overriding `BUILD_DIR` for `preview`, override `PREVIEW_DIR` as well if the generated HTML is not under the default `build/html5` path:

```sh
make preview BUILD_DIR=/tmp/aem-build PREVIEW_DIR=/tmp/aem-build/html5
```

## Common usage cases

### Preview documentation changes

```sh
make preview
```

Use this for normal authoring work when you want to inspect the rendered HTML locally.

### Run a quick content check before committing

```sh
make validate
```

Use this to catch invalid references, map problems, and other content issues in the main documentation tree.

### Build a specific section or map

```sh
make build DITA_MAP=src/5/5-0/networking/ocp-5-0-networking.ditamap
```

Use this when iterating on a particular DITA map rather than rebuilding the default navigation map.

### Validate networking changes with compatibility patches

```sh
make validate-networking
```

Use this instead of manually applying patches. The target handles patch ordering and cleanup for you.

### Inspect or troubleshoot the patch state

```sh
make apply-validation-fixes
# inspect or test the patched working tree
make unapply-validation-fixes
```

Use the explicit patch targets when you need to inspect the patched files or debug a build outside the automated networking validation target.

## Prerequisites

- Docker with Docker Compose support.
- Python 3 for the local preview server.
- A checkout of `dita-validation-tools` at `../dita-validation-tools`, or an explicit `DITA_TOOLS` override when running validation targets.
- Network access the first time the configured DITA-OT image is needed so Docker can pull it.

## Notes

- `make build` and `make preview` use Docker so contributors share the same DITA-OT version.
- Generated files under `build/` are local build artifacts and are ignored by Git.
- `apply-validation-fixes` and `unapply-validation-fixes` modify the working tree. Check `git diff` and `git status` if you are unsure which state the patches are in.
- The Makefile discovers patch files automatically from `validation-fixes/*.patch`, so adding a new patch there includes it in the apply, unapply, and networking-validation workflows.
