<p align="center">
  <img src="docs/images/thyverra-tech-stack.png" alt="Thyverra Roblox development project and technology stack">
</p>

# Thyverra

> A Roblox game project built with Roblox Studio, Luau, Rojo, Rokit, Git, GitHub, and WebStorm.

Thyverra is a Roblox game project developed using **Roblox Studio, Luau, Rojo, Rokit, Git, and GitHub**.

The project is organized as a source-controlled Roblox development environment, with the game's structure and code maintained in the filesystem and synchronized into Roblox Studio through Rojo.

---

## Table of Contents

- [Overview](#overview)
- [Development Stack](#development-stack)
- [Project Structure](#project-structure)
- [Architecture](#architecture)
- [Source Organization](#source-organization)
- [Rojo](#rojo)
- [Rokit](#rokit)
- [Development Environment](#development-environment)
- [Getting Started](#getting-started)
- [Development Workflow](#development-workflow)
- [Building the Project](#building-the-project)
- [Running Rojo](#running-rojo)
- [Roblox Studio](#roblox-studio)
- [Version Control](#version-control)
- [Assets](#assets)
- [Terrain](#terrain)
- [Lighting](#lighting)
- [Chat](#chat)
- [Data Architecture](#data-architecture)
- [World Generation](#world-generation)
- [Coding Conventions](#coding-conventions)
- [Repository Guidelines](#repository-guidelines)
- [Troubleshooting](#troubleshooting)
- [Project Status](#project-status)
- [License](#license)

---

## Overview

Thyverra is maintained as a **Rojo-managed Roblox project**.

Rather than treating the `.rbxlx` place file as the primary source of the project, the repository stores the project's source structure, Luau scripts, Roblox assets, and Rojo configuration.

This allows the project to be:

- Version controlled with Git
- Developed using a dedicated code editor
- Synchronized with Roblox Studio through Rojo
- Reproduced on another development machine
- Tracked through meaningful Git commits
- Collaborated on through GitHub

The repository is designed around the principle that the **filesystem project is the source of truth**, while Roblox Studio acts as the development and testing environment.

---

# Development Stack

| Technology | Purpose |
|---|---|
| **Roblox Studio** | Roblox development, testing, and scene editing |
| **Luau** | Programming language used by Roblox |
| **Rojo** | Synchronizes filesystem source files with Roblox Studio |
| **Rokit** | Toolchain and dependency manager for Roblox development |
| **Git** | Version control |
| **GitHub** | Remote repository and source hosting |
| **WebStorm** | Primary code editor / IDE |

### Current Tooling

- Rojo: `7.7.1`
- Rokit: Project-based tool management
- Git: Distributed version control
- GitHub: Remote repository

---

# Project Structure

The repository follows Roblox's service-oriented architecture.

```text
Thyverra/
│
├── .gitignore
├── README.md
├── default.project.json
├── rokit.toml
│
└── src/
    │
    ├── Lighting/
    │
    ├── MaterialService/
    │
    ├── ReplicatedFirst/
    │
    ├── ReplicatedStorage/
    │
    ├── ServerScriptService/
    │
    ├── ServerStorage/
    │
    ├── SoundService/
    │
    ├── StarterGui/
    │
    ├── StarterPack/
    │
    ├── StarterPlayer/
    │   ├── StarterCharacterScripts/
    │   └── StarterPlayerScripts/
    │
    ├── Teams/
    ├── TextChatService/
    │
    └── Workspace/