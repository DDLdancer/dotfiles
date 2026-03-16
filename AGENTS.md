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

# Building and Testing

## Build System

The monorepo uses **Bazel** with a custom wrapper called **make8** for remote builds.

```bash
# Build a target (runs on remote server, downloads result)
# Usually takes 5-10 mins.
# IMPORTANT: Set the tool timeout to 60 minutes (3600000ms) and redirect output to a file.
# Do NOT use nohup/background processes — run it directly with a long timeout so the
# execution stays in a single managed context.
make8 build //sensors/path/to:target > output.log 2>&1

# Build and test a single target
# Usually takes 5-10 mins.
make8 build-and-test //sensors/path/to:test_target > output.log 2>&1
```

## Testing with full simulation

```bash
# Run a test suite that includes simulation (runs remotely, downloads results)
# Usually takes 30-60 mins.
# IMPORTANT: Set the tool timeout to 60 minutes (3600000ms) and redirect output to a file.
# Do NOT use nohup/background processes — run it directly with a long timeout so the
# execution stays in a single managed context.
common/tools/latency_analysis/tools/remote_latency.sh > output.log 2>&1
```

Then you can use command like this to inspect the last x lines of the build output in order to only read helpful results:
Saving the output to a file rather than using tail directly allows you to review more of the logs if needed.
```bash
tail -n 50 output.log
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

# Role-Based Memory System

This project uses a persistent memory system to maintain context across sessions.

## Session Start Protocol
At the START of every conversation, you MUST:
1. Load the `role-memory` skill
2. Follow the skill's role selection and memory loading workflow
3. Do NOT proceed with any user task until memory is loaded

## Memory Update Protocol
When the user says "更新记忆", "update memory", "save memory", "保存记忆":
1. Load the `role-memory` skill (if not already loaded)
2. Follow the skill's memory update workflow

When you complete a significant milestone during the session, proactively ask the user if they want to update memory.