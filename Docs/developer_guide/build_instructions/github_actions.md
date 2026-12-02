# Building with GitHub Actions

Slicer is built on Linux, macOS and Windows, and for the web browser, by the
workflows of the [SlicerCI](https://github.com/Sunderlandkyl/SlicerCI)
repository, which holds the workflows, the actions and the scripts of Slicer's
continuous integration, and the `nightly` release they publish: the packages,
the build trees that extensions are built against, and the prerequisites.

- Every night, its `Build` workflow checks out the sources of Slicer, builds
  them on every platform and publishes the result.
- This repository keeps one workflow, `.github/workflows/build.yml`, which
  calls the same reusable workflow (`build-application.yml`) for the pull
  requests and the commits pushed. It builds, packages and tests on Linux, and
  publishes nothing. It reuses the prerequisites of the nightly; a pull request
  that changes an external project builds its own, for that run alone.
- Extensions and custom applications based on Slicer call the reusable
  workflows of that repository as well.

How the build is organized, how to build an extension or a custom application
with it, and how to reproduce it locally are described in
[its documentation](https://github.com/Sunderlandkyl/SlicerCI/blob/main/docs/github_actions.md).

The workflows rely on what the superbuild of Slicer provides: the
`Slicer-dependencies` target and `SlicerDependencies.txt`, described in the
[overview](overview.md#building-the-dependencies-separately).

## Relation to the older CI workflow

`.github/workflows/ci.yml` builds Slicer inside the `slicer/slicer-base`
Docker image, which ships a prebuilt superbuild. It only covers Linux, runs no
tests, and skips the build entirely whenever a file under `SuperBuild/` differs
from the `nightly-main` branch, because the image's prerequisites would then be
stale.

The `Build` workflow covers those cases. The two can be run side by side while
the new one settles; once it has, `ci.yml` and the `slicer-build` action it uses
can be removed.
