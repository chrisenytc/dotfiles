# dotfiles

A production-grade, battle-tested automated development environment setup. This repository contains my personal configurations, themes, and a robust installation engine to bootstrap a complete developer workspace.

## 📂 Codebase Overview

- **`setup.sh`**: The core automation engine. It handles directory scaffolding, symlinking, shell configuration, and tool installation (Homebrew, Node.js, Rust, etc.).
- **`templates/`**: Source configuration files for `git`, `npm`, and `zsh`. These are symlinked to your home directory.
- **`fonts/`**: Includes 0xProto Nerd Fonts for a rich terminal experience.
- **`wallpapers/`**: Default aesthetic assets for the workspace.

## 🚀 Getting Started

### 1. Clone the repository

First, clone this repository to your local machine. It is recommended to keep it in a stable location like `~/dotfiles` or `~/Labs/Personal/Common/dotfiles`.

```bash
git clone https://github.com/chrisenytc/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

### 2. Run the setup

The `setup.sh` script is designed to be idempotent and safe to run on both macOS and Linux. It will verify dependencies, create your laboratory directory structure, and install essential tools.

```bash
./setup.sh
```

### 3. Finalize

After the script completes, restart your terminal or source your configuration:

```bash
source ~/.zshrc
```

## 🛠 Features

- **Automated Scaffolding:** Creates a structured `~/Labs` directory for organized development.
- **Shell Optimization:** Configures Zsh with Oh My Zsh and custom templates.
- **Toolchain Installation:** Sets up Homebrew, NVM (Node.js LTS), and Rustup.
- **Editor Ready:** Pre-configures Neovim using the LazyVim ecosystem.
- **Aesthetics:** Installs Nerd Fonts and sets up workspace wallpapers.

## 📄 License

This project is licensed under the [MIT License](LICENSE).
