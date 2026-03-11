## Repository Overview

This is a **Bazel-based polyglot monorepo** for autonomous driving systems at Pony AI. The codebase spans multiple programming languages (C++, Python, Go, Java) and uses **p8** (pony-repo) for version control across 9 git subrepositories:

- **common**: Shared utilities, frameworks, and interfaces
- **ai**: AI/ML models and training pipelines
- **esw**: Embedded software for various vendors
- **infrastructure**: Cloud services, simulation, deployment tools
- **map**: Mapping, localization, and geospatial services
- **os-environment**: System setup and environment configuration
- **perception**: Computer vision, sensor fusion, object detection
- **pnc**: Planning and control (planner, router, prediction, control)
- **sensors**: Sensor drivers, calibration, and data processing

## Build System

The monorepo uses **Bazel** with a custom wrapper called **make8** for remote builds.

```bash
# Build a target (runs on remote server, downloads result)
make8 build //sensors/path/to:target > make8_output.log 2>&1

# Build and test a single target
make8 build-and-test //sensors/path/to:test_target > make8_test_output.log 2>&1
```

Then you can use command like this to inspect the last x lines of the build output in order to only read helpful results:
```bash
tail -n 50 build_output.log
```


## Version Control (p8)

**Critical**: Always use `p8` commands instead of `git` when managing branches.
git command can be used for inspecting history or making local commits, but never for switching branches or pushing changes.

### Common p8 Workflows

```bash
# Start a new branch (don't prefix username - it's auto-added)
p8 start my_feature_branch

# Switch to an existing branch
p8 checkout my_feature_branch

# Stage and commit changes
p8 stage -A
p8 commit

# Create/update PR
p8 publish

# Sync with master
p8 sync --anchor ci-stable

# Delete branch after merge
p8 abandon branch_name
```

### Resolve Conflicts

If `p8 sync` command encounters conflicts:

1. Go to the conflicted repo: `cd .sub-repos/common`
2. Edit conflicted files
3. Stage resolved files: `git add <filename>`
4. Continue rebase: `git rebase --continue`
5. Repeat for other repos if needed

## Code Formatting and Linting

### C++ (cpplint + clang-format + clang-tidy)

```bash
# Auto-format all modified files
bazel run //:format

# Format specific diff
./common/scripts/clang_format_diff.sh

# Run cpplint manually (pre-publish runs this)
cpplint path/to/file.cc
```

## Things to Avoid
1. **Never use `git` to switch between branches - This will cause issues with p8's multi-repo management**.
3. **Don't modify p8 auto-generated PR footers** - CI depends on them