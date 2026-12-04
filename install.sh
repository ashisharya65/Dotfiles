#!/usr/bin/env bash
set -e

export DEBIAN_FRONTEND=noninteractive

echo "=== Updating base packages ==="
sudo apt-get update -y
sudo apt-get install -y curl wget git unzip gnupg lsb-release ca-certificates

# 1. Rust (rustc & cargo)
echo "=== Installing Rust ==="
if ! command -v rustc &> /dev/null; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
fi

# 2. Golang (Latest Official Release)
echo "=== Installing Latest Go ==="
GO_VERSION=$(curl -sL 'https://go.dev/VERSION?m=text' | head -n 1)
ARCH=$(dpkg --print-architecture)
wget -q "https://go.dev/dl/${GO_VERSION}.linux-${ARCH}.tar.gz" -O /tmp/go.tar.gz
sudo rm -rf /usr/local/go
sudo tar -C /usr/local -xzf /tmp/go.tar.gz
rm -f /tmp/go.tar.gz

# 3. .NET SDK (Latest Release)
echo "=== Installing Latest .NET SDK ==="
curl -sSL https://dot.net/v1/dotnet-install.sh | bash /dev/stdin --version latest

# 4. Terraform (Official HashiCorp Repo)
echo "=== Installing Terraform ==="
wget -qO- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor --yes -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list > /dev/null
sudo apt-get update -y
sudo apt-get install -y terraform

# 5. Azure CLI
echo "=== Installing Azure CLI ==="
if ! command -v az &> /dev/null; then
    curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
fi

# 6. Azure Bicep (via Azure CLI + standalone PATH)
echo "=== Installing Azure Bicep ==="
az bicep install

# 7. Environment Variables & PATH Setup (Bash & Zsh)
PATH_CONFIG='
# Custom Cloud & Dev Tools PATH
[ -f "$HOME/.cargo/env" ] && source "$HOME/.cargo/env"
export DOTNET_ROOT="$HOME/.dotnet"
export PATH="$DOTNET_ROOT:$DOTNET_ROOT/tools:/usr/local/go/bin:$HOME/go/bin:$HOME/.azure/bin:$PATH"
'

for rc_file in "$HOME/.bashrc" "$HOME/.zshrc"; do
    if [ -f "$rc_file" ] && ! grep -q "Custom Cloud & Dev Tools PATH" "$rc_file"; then
        echo "$PATH_CONFIG" >> "$rc_file"
    fi
done

echo "=== Setup Complete! ==="
