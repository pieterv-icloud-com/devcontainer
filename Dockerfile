# Note: You can use any Debian/Ubuntu based image you want. 
ARG VARIANT="bookworm"
FROM mcr.microsoft.com/devcontainers/base:dev-${VARIANT}

RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
    && apt-get -y install --no-install-recommends make build-essential curl wget python3 python3-pip cmake coreutils jp2a dnsutils

# Switch User to the user we will be running the devcontainer as
ARG USERNAME=vscode
USER $USERNAME
RUN sudo chown -R $USERNAME:$USERNAME /home/$USERNAME \
    && sudo mkdir -p /home/$USERNAME/bin \
    && sudo mkdir -p /home/$USERNAME/.local/state \
    && sudo mkdir -p /home/$USERNAME/.local/share \
    && sudo chown -R $USERNAME:$USERNAME /home/$USERNAME/.local/share \
    && sudo chown -R $USERNAME:$USERNAME /home/$USERNAME/.local/state

# mkdocs
# Workaround: https://www.jeffgeerling.com/blog/2023/how-solve-error-externally-managed-environment-when-installing-pip3
COPY requirements.txt .
RUN sudo rm /usr/lib/python*/EXTERNALLY-MANAGED \
    && sudo pip install --no-cache-dir --no-input -r requirements.txt

# bash history
ARG USERNAME=vscode
RUN SNIPPET="export PROMPT_COMMAND='history -a' && export HISTFILE=/commandhistory/.bash_history" \
    && echo $SNIPPET >> "/home/$USERNAME/.bashrc"   

# eksctl
ARG TARGETPLATFORM
ARG USERNAME=vscode
RUN if [ "$TARGETPLATFORM" = "linux/amd64" ]; then ARCHITECTURE="amd64"; elif [ "$TARGETPLATFORM" = "linux/arm/v7" ]; then ARCHITECTURE="arm"; elif [ "$TARGETPLATFORM" = "linux/arm64" ]; then ARCHITECTURE="arm64"; else ARCHITECTURE="amd64"; fi \
    && sudo curl -sLO "https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_Linux_$ARCHITECTURE.tar.gz" \
    && sudo tar -xzf eksctl_Linux_$ARCHITECTURE.tar.gz -C /tmp  \
    && sudo rm eksctl_Linux_$ARCHITECTURE.tar.gz \
    && sudo chmod +x /tmp/eksctl \
    && sudo mv /tmp/eksctl /home/${USERNAME}/bin   
    
# crossplane cli
ARG TARGETPLATFORM
ARG USERNAME=vscode
RUN if [ "$TARGETPLATFORM" = "linux/amd64" ]; then ARCHITECTURE="amd64"; elif [ "$TARGETPLATFORM" = "linux/arm64" ]; then ARCHITECTURE="arm64"; else ARCHITECTURE="amd64"; fi \
&& sudo curl -L https://releases.crossplane.io/stable/current/bin/linux_${ARCHITECTURE}/crank -o /home/${USERNAME}/bin/crossplane \
&& sudo chmod +x /home/${USERNAME}/bin/crossplane   

# kcl
RUN wget -q https://kcl-lang.io/script/install-cli.sh -O - | /bin/bash

# kcl language server
RUN wget -q https://kcl-lang.io/script/install-kcl-lsp.sh -O - | /bin/bash

# crdoc
ARG TARGETPLATFORM
ARG USERNAME=vscode
RUN if [ "$TARGETPLATFORM" = "linux/amd64" ]; then ARCHITECTURE="x86_64"; elif [ "$TARGETPLATFORM" = "linux/arm64" ]; then ARCHITECTURE="arm64"; else ARCHITECTURE="x86_64"; fi \
&& sudo curl -sLO "https://github.com/fybrik/crdoc/releases/latest/download/crdoc_Linux_${ARCHITECTURE}.tar.gz" \
&& sudo tar -xzf crdoc_Linux_${ARCHITECTURE}.tar.gz -C /tmp \
&& sudo rm crdoc_Linux_${ARCHITECTURE}.tar.gz \
&& sudo mv /tmp/crdoc /home/${USERNAME}/bin/crdoc \
&& sudo chmod +x /home/${USERNAME}/bin/crdoc
