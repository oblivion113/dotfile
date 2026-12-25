---
name: python-workflow
description: Triggers whenever Agents use Python — running scripts, creating or working in Python projects, managing environments and dependencies, choosing between uv, conda, and the system interpreter, or deciding whether to use the GPU.
---

# Python Workflow

`python3` in a new shell points to `~/.agents/venv/bin/python`, a shared uv-managed venv reserved for Agents' quick terminal scripts. Every real project gets its own environment in the project root.

## Prefer uv and keep environments off the system disk

The user prefers `uv` over Conda for managing virtual environments, though Conda remains the right choice for complex scientific computing stacks with heavy native dependencies.

Place virtual environments in the project directory alongside the source code rather than in Conda's default location. By default, Miniconda creates named environments under the user's home directory (`~/miniconda3/envs/` or `~/.conda/envs/`). On remote servers, the home directory usually sits on a small system disk, where heavy packages like PyTorch can quickly exhaust free space. When using Conda, install the environment into the project directory or a data volume with `--prefix` (such as `conda create --prefix ./.venv`) instead of the default home-directory `envs/` path.

## Install missing dependencies instead of building workarounds

When a dependency is missing, install it proactively if it is small and belongs in the project environment; for a large one, stop and explain what is needed, with the install command. Do not build low-level workarounds to avoid a normal dependency.

**Bad:**

```text
pytest is unavailable, so I am replacing it with a custom test runner...
Installing torch and torchvision globally...
```
