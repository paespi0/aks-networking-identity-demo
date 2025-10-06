#!/bin/bash
# utils.sh
# Common utility functions for AKS demo scripts

set -euo pipefail

# Color codes for output formatting
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly BLUE='\033[0;34m'
readonly NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

# Error handling
error_exit() {
    log_error "$1"
    exit 1
}

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Verify required tools are installed
check_prerequisites() {
    log_info "Checking prerequisites..."
    
    if ! command_exists az; then
        error_exit "Azure CLI is not installed. Please install it from https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    fi
    
    if ! command_exists kubectl; then
        error_exit "kubectl is not installed. Please install it from https://kubernetes.io/docs/tasks/tools/install-kubectl/"
    fi
    
    # Check if logged into Azure
    if ! az account show >/dev/null 2>&1; then
        error_exit "Not logged into Azure. Please run 'az login'"
    fi
    
    log_success "Prerequisites check passed"
}

# Load environment variables if .env file exists
load_env_if_exists() {
    local env_file="${SCRIPT_DIR}/../env/.env"
    if [[ -f "$env_file" ]]; then
        log_info "Loading environment variables from .env file"
        # Export variables from .env file, ignoring comments and empty lines
        set -a
        source "$env_file"
        set +a
    else
        log_warning ".env file not found at $env_file"
        log_info "Using default values for environment variables"
    fi
}

# Generate random suffix for resource names
generate_random_suffix() {
    echo $(date +%s | tail -c 6)
}