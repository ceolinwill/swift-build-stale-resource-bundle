# Swift Build leaves a new resource out of the test bundle

Add a resource to a package that is already built, then build again. Swift Build copies the file into `Pkg_Lib.bundle`, but can skip copying that bundle into `LibTests.xctest`. `Bundle.module` then doesn't find the file in tests. The next build fixes it.

It depends on timing. With one job it happens every time.

## Reproduction

```
./reproduce.sh
```

Each round starts from an up-to-date build, adds one resource and builds once.

```
added-1.json: Pkg_Lib.bundle present, LibTests.xctest/.../Pkg_Lib.bundle missing
added-2.json: Pkg_Lib.bundle present, LibTests.xctest/.../Pkg_Lib.bundle missing
added-3.json: Pkg_Lib.bundle present, LibTests.xctest/.../Pkg_Lib.bundle missing
added-4.json: Pkg_Lib.bundle present, LibTests.xctest/.../Pkg_Lib.bundle missing
added-5.json: Pkg_Lib.bundle present, LibTests.xctest/.../Pkg_Lib.bundle missing
5 of 5 builds left the test bundle stale (jobs: 1)
```

The arguments are the number of jobs and rounds: `./reproduce.sh 3 20`.

## Expected

Both bundles have the new file after one build.

## Actual

Only `Pkg_Lib.bundle` has it.

The task that copies the bundle has two inputs that matter: the bundle as a directory tree, and the target's `-entry` gate. Only the gate waits for the new file. llbuild scans the directory tree first, and that scan only waits for the bundle's `MkDir`. If it finishes before the new file is copied, the tree looks unchanged and the task is skipped.

The build has to be up to date first. After a build that signed the bundle, the new signature files still count as a change, so the next build copies the bundle anyway.

## Environment

- Swift 6.4.4 (swiftlang-6.4.4.3.6), Xcode 27.3 (27C47)
- Also swift-DEVELOPMENT-SNAPSHOT-2026-12-11-a, and `main` of SwiftPM (9c10fab) and Swift Build (cf88f0e) on December 22
- macOS 27.2, arm64

## Issue

https://github.com/swiftlang/swift-build/issues/2119
