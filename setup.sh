#!/usr/bin/env bash

# ==============================================================================
# Dotfiles Setup Script
# ==============================================================================
# Description: Production-grade, battle-tested setup script for developer environment.
# Author: Christopher Enytc
# License: MIT
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. FAIL-FAST MECHANISMS
# ------------------------------------------------------------------------------

# -e: Exit immediately if a command exits with a non-zero status.
# -u: Treat unset variables as an error and exit immediately.
# -o pipefail: The return value of a pipeline is the status of the last command to
#    exit with a non-zero status, or zero if all commands exit successfully.
set -euo pipefail

# ------------------------------------------------------------------------------
# 2. GLOBAL VARIABLES & CONFIGURATION
# ------------------------------------------------------------------------------

# Colors for terminal output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m' # No Color

# Base Paths
readonly DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly LABS_PATH="$HOME/Labs"
readonly WALLPAPER_TARGET="$HOME/Pictures/Wallpapers"

# ------------------------------------------------------------------------------
# 3. LOGGING UTILITIES
# ------------------------------------------------------------------------------

# Function to log informational messages
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

# Function to log success messages
log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

# Function to log warning messages
log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Function to log error messages and exit
log_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
    exit 1
}

# ------------------------------------------------------------------------------
# 4. ERROR HANDLING & CLEANUP
# ------------------------------------------------------------------------------

# Trap to handle unexpected exits
cleanup() {
    local exit_code=$?
    if [ $exit_code -ne 0 ]; then
        log_error "Setup failed with exit code $exit_code. Check the logs above."
    fi
}
trap cleanup EXIT

# ------------------------------------------------------------------------------
# 5. PRE-FLIGHT CHECKS
# ------------------------------------------------------------------------------

check_dependencies() {
    log_info "Verifying core dependencies..."
    local deps=("curl" "git" "zsh")
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            log_error "Dependency '$dep' is missing. Please install it before running this script."
        fi
    done
    log_success "All core dependencies found."
}

# ------------------------------------------------------------------------------
# 6. CORE TASKS
# ------------------------------------------------------------------------------

setup_directories() {
    log_info "Creating directory structure in $LABS_PATH..."
    
    # Define directory tree
    local dirs=(
        "$LABS_PATH/Personal/Common"
        "$LABS_PATH/Personal/Node"
        "$LABS_PATH/Enytc/Shell"
        "$LABS_PATH/Enytc/Node"
        "$LABS_PATH/Enytc/Go"
        "$LABS_PATH/Enytc/Rust"
        "$LABS_PATH/Enytc/Ocaml"
        "$LABS_PATH/Enytc/Mobile/Swift"
        "$LABS_PATH/Enytc/Mobile/ReactNative"
        "$LABS_PATH/Enytc/Mobile/Android"
        "$WALLPAPER_TARGET"
    )

    for dir in "${dirs[@]}"; do
        if [ ! -d "$dir" ]; then
            mkdir -p "$dir"
            log_info "Created: $dir"
        else
            log_warn "Skipped: $dir already exists"
        fi
    done
    
    log_success "Directory structure initialized."
}

setup_symlinks() {
    log_info "Configuring dotfile symlinks..."
    
    local templates=("gitconfig" "npmrc" "zshrc")
    
    for template in "${templates[@]}"; do
        local target="$HOME/.$template"
        local source="$DOTFILES_DIR/templates/$template"
        
        # Backup existing file if it's not a symlink
        if [ -f "$target" ] && [ ! -L "$target" ]; then
            log_warn "Backing up existing $target to $target.bak"
            mv "$target" "$target.bak"
        fi
        
        # Create symlink (force overwrite if it's already a symlink)
        ln -sf "$source" "$target"
        log_info "Linked: $source -> $target"
    done

    # Create secret zsh config file if missing
    local zsh_secret="$HOME/.zsh-secret-configs"
    if [ ! -f "$zsh_secret" ]; then
        touch "$zsh_secret"
        log_info "Created: $zsh_secret"
    fi

    log_success "Dotfiles symlinked successfully."
}

setup_wallpapers() {
    log_info "Setting up wallpapers..."
    local wallpaper_src="$DOTFILES_DIR/wallpapers/default.jpg"
    
    if [ -f "$wallpaper_src" ]; then
        cp "$wallpaper_src" "$WALLPAPER_TARGET/default.jpg"
        log_info "Copied default wallpaper to $WALLPAPER_TARGET"
    else
        log_warn "Wallpaper source not found at $wallpaper_src"
    fi
}

setup_shell() {
    log_info "Configuring Zsh as default shell..."
    
    local current_shell
    current_shell=$(basename "$SHELL")
    
    if [ "$current_shell" != "zsh" ]; then
        log_info "Changing shell to zsh..."
        chsh -s "$(which zsh)"
    else
        log_warn "Zsh is already the default shell."
    fi

    # Install Oh My Zsh if not already present
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        log_info "Installing Oh My Zsh..."
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
        log_success "Oh My Zsh installed."
    else
        log_warn "Oh My Zsh already installed. Skipping."
    fi
}

setup_homebrew() {
    log_info "Checking for Homebrew..."
    
    if ! command -v brew &> /dev/null; then
        log_info "Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        
        # Setup path based on OS
        if [[ "$OSTYPE" == "linux-gnu"* ]]; then
            test -d /home/linuxbrew/.linuxbrew && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
        elif [[ "$OSTYPE" == "darwin"* ]]; then
            test -d /opt/homebrew/bin && eval "$(/opt/homebrew/bin/brew shellenv)"
        fi
        log_success "Homebrew installed."
    else
        log_warn "Homebrew is already installed."
    fi
    
    # Update brew and install essential packages
    log_info "Installing CLI utilities via Brew..."
    local packages=("wget" "vim" "neovim" "ngrok")
    for pkg in "${packages[@]}"; do
        if ! brew list "$pkg" &> /dev/null; then
            log_info "Installing $pkg..."
            brew install "$pkg"
        else
            log_warn "$pkg is already installed."
        fi
    done
}

setup_languages() {
    log_info "Installing programming languages..."

    # Node.js via NVM
    if [ ! -d "$HOME/.nvm" ]; then
        log_info "Installing NVM..."
        curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh | bash
        
        # Load NVM for current session
        export NVM_DIR="$HOME/.nvm"
        [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
        
        log_info "Installing Node LTS..."
        nvm install --lts
        nvm use --lts
        nvm install-latest-npm
        log_success "Node.js $(node -v) installed."
    else
        log_warn "NVM already installed. Skipping Node setup."
    fi

    # Rust
    if ! command -v rustup &> /dev/null; then
        log_info "Installing Rust..."
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
        log_success "Rust installed."
    else
        log_warn "Rust is already installed."
    fi
}

setup_neovim_config() {
    log_info "Configuring Neovim (LazyVim)..."
    
    # Ensure tree-sitter-cli is available for Neovim
    if command -v npm &> /dev/null; then
        log_info "Installing tree-sitter-cli globally..."
        npm install -g tree-sitter-cli
    fi

    local nvim_config="$HOME/.config/nvim"
    if [ ! -d "$nvim_config" ]; then
        log_info "Cloning LazyVim starter..."
        git clone https://github.com/LazyVim/starter "$nvim_config"
        log_success "LazyVim configured."
    else
        log_warn "Neovim configuration already exists at $nvim_config"
    fi
}

# ------------------------------------------------------------------------------
# 7. MAIN EXECUTION
# ------------------------------------------------------------------------------

main() {
    clear
    echo -e "${BLUE}"
    echo "================================================================================"
    echo "          🚀 DOTFILES BATTLE-TESTED SETUP ENGINE STARTING 🚀                   "
    echo "================================================================================"
    echo -e "${NC}"

    # 1. Verify environment
    check_dependencies
    
    # 2. Filesystem initialization
    setup_directories
    setup_symlinks
    setup_wallpapers
    
    # 3. Environment & Tools
    setup_shell
    setup_homebrew
    setup_languages
    setup_neovim_config

    # 4. Finalization
    echo -e "\n${GREEN}================================================================================"
    echo "                      🎉 SETUP COMPLETED SUCCESSFULLY! 🎉                      "
    echo "================================================================================"
    echo -e "${NC}"
    
    log_info "NEXT STEPS:"
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo -e "1. Run: ${YELLOW}xcode-select --install${NC}"
        echo -e "2. Run: ${YELLOW}sudo xcodebuild -license${NC}"
    fi
    echo -e "3. Restart your terminal or run: ${YELLOW}source ~/.zshrc${NC}"
    echo -e "4. Happy coding!\n"
}

# Invoke main function
main "$@"
