#!/bin/bash
set -e

# Bash history
sudo touch /commandhistory/.bash_history
sudo chown -R vscode /commandhistory

# Running inside docker
if ! [ -f "/.dockerenv" ]
then
    echo "Error: This script must be run inside a docker container"
    exit 1
fi

# Git Configuration
git config --global --add safe.directory ${WORKSPACE_FOLDER}

git config --global user.name "${GITHUB_USER}"
git config --global user.email "${GITHUB_EMAIL}"

git config pull.rebase false

# Create the default aws config file
mkdir -p ~/.aws
cat > ~/.aws/config <<EOF
[sso-session administratoraccess]
sso_region = us-east-1
sso_start_url = https://d-9067b70e93.awsapps.com/start
# Set session duration to 12 hours (43200 seconds) - maximum allowed
sso_max_attempts = 3
sso_session_duration = 43200
sso_registration_scopes = sso:account:access

[profile default]
sso_session = administratoraccess
sso_account_id = 735283066345
sso_role_name = AdministratorAccess

[profile span-development]
sso_session = administratoraccess
sso_account_id = 306210408395
sso_role_name = AdministratorAccess

[profile span-operations]
sso_session = administratoraccess
sso_account_id = 215534818256
sso_role_name = AdministratorAccess

[profile span-staging]
sso_session = administratoraccess
sso_account_id = 566849586110
sso_role_name = AdministratorAccess

[profile span-production]
sso_session = administratoraccess
sso_account_id = 571600869266
sso_role_name = AdministratorAccess

[profile span-shared-services]
sso_session = administratoraccess
sso_account_id = 708791792919
sso_role_name = AdministratorAccess
EOF

# in case we do not have profiles for bash and zsh
touch ~/.bashrc
touch ~/.zshrc

# markdown tooling
npm install --global cspell markdownlint-cli

# Install Ruler for AI agent instruction management
npm install -g @intellectronica/ruler

# Ensure .local directory exists with correct permissions
sudo mkdir -p ~/.local
sudo chown -R vscode:vscode ~/.local
chmod -R u+w ~/.local

# Install spec-kit using pip with system packages flag
pip install --break-system-packages git+https://github.com/github/spec-kit.git

# Zot
./scripts/zot-init.sh

# Helm
./scripts/helm-init.sh

# pwsh setup
pwsh ./.devcontainer/setup.ps1



