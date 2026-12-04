# Base image provides the dev toolchain (Node, Go, Python venv, docker daemon
# + CLI + compose plugin, gh, tmux, zsh, vim, bat/fd/fzf/direnv, etc.) plus its
# root-user dotfiles. See https://github.com/photodialectic/dev-wksp.
ARG DEV_WKSP_BASE=ghcr.io/photodialectic/dev-wksp:latest
FROM ${DEV_WKSP_BASE}

# dev-wksp runs as root and owns no "node" account. The rest of claudex
# (config volumes, harness installs, sudoers) relies on a non-root `node`
# user with uid 1000 and home /home/node, so recreate it here. Matching uid
# 1000 keeps existing named volumes (previously owned node:node) working.
USER root
RUN groupadd --gid 1000 --system node && \
    useradd --uid 1000 --gid 1000 --create-home --home-dir /home/node --shell /bin/bash node && \
    mkdir -p /usr/local/share/npm-global && \
    chown -R node:node /usr/local/share

# The firewall still needs ipset, the iproute2 family (iptables is present in
# the base), and dnsutils for `dig`; dev-wksp does not ship those.
RUN apt-get update && apt-get install -y --no-install-recommends \
        iptables \
        ipset \
        iproute2 \
        dnsutils \
    && rm -rf /var/lib/apt/lists/*

# dev-wksp manages its own dotfiles (via the tilde repo) and installs them
# under /root, along with its bashrc/zshrc. Claudex runs as the node user, so it
# mirrors whatever the base ships into /home/node rather than sourcing tilde
# itself. This keeps dotfiles governed entirely in dev-wksp; claudex just
# follows the base. vim-plug is included (no plugins fetched) for :PlugInstall.
RUN mkdir -p /home/node/.vim/autoload && \
    cp /root/.tilde/.vimrc /home/node/.vimrc && \
    cp /root/.tilde/.tmux.conf /home/node/.tmux.conf && \
    cp /root/.tilde/.screenrc /home/node/.screenrc && \
    cp /root/.vim/autoload/plug.vim /home/node/.vim/autoload/plug.vim && \
    cp /root/.bashrc /home/node/.bashrc && \
    cp /root/.zshrc /home/node/.zshrc && \
    chown -R node:node /home/node/.vim /home/node/.vimrc /home/node/.tmux.conf /home/node/.screenrc && \
    chown node:node /home/node/.bashrc /home/node/.zshrc

# dev-wksp's base ENV and /etc/profile.d/go.sh point GOPATH at /root/go, but
# the node user cannot (and should not) write there. Point Go's caches at the
# node user's home, and replace go.sh so even login shells (which source
# /etc/profile.d/*.sh) keep GOPATH under /home/node instead of /root.
ENV GOPATH=/home/node/go \
    GOCACHE=/home/node/.cache/go-build \
    GOMODCACHE=/home/node/go/pkg/mod
RUN printf '%s\n' \
      'export GOPATH=/home/node/go' \
      'export GOCACHE=/home/node/.cache/go-build' \
      'export GOMODCACHE=/home/node/go/pkg/mod' \
      > /etc/profile.d/go.sh && \
    mkdir -p /home/node/go /home/node/.cache/go-build /home/node/.local/bin && \
    chown -R node:node /home/node/go /home/node/.cache /home/node/.local

# Non-root user can write into its own home; keep /workspace and the agent
# instruction dir writable for the session.
RUN mkdir -p /workspace /context /home/node/instructions && \
    chown -R node:node /workspace /context /home/node/instructions

# Create agent config directories and set permissions (generated at build time
# from the harness registry mount targets; see internal/harness.RenderDockerfileMountDirs).
# CLAUDEX_HARNESS_DIRS

# ~/.claude.json is backed by a named volume mounted at /home/node/.claude-state
# (volumes are directories, so a file mountpoint is served via symlink).
RUN ln -sfn /home/node/.claude-state/claude.json /home/node/.claude.json

# Persist bash history outside the container image.
RUN mkdir /commandhistory && \
    touch /commandhistory/.bash_history && \
    chown -R node /commandhistory

# Set up non-root user
USER node

# The bashrc copied from dev-wksp sources env.sh + git-prompt.sh for
# non-login shells. Add claudex's history persistence on top.
RUN echo "export PROMPT_COMMAND='history -a' && export HISTFILE=/commandhistory/.bash_history" >> /home/node/.bashrc

# Install global packages
ENV NPM_CONFIG_PREFIX=/usr/local/share/npm-global
ENV PATH=/home/node/.local/bin:/usr/local/share/npm-global/bin:/home/node/go/bin:$PATH

# Install CLI toolchain; one ARG+RUN layer per tool, generated at build time
# from the harness registry (see internal/harness.RenderDockerfileLayers).
# CLAUDEX_HARNESS_LAYERS

COPY CLAUDEX.md /workspace/CLAUDE.md
COPY CLAUDEX.md /workspace/AGENTS.md
COPY CLAUDEX.md /workspace/GEMINI.md

# Copy and set up firewall script
COPY init-firewall.sh /usr/local/bin/
USER root
RUN chmod +x /usr/local/bin/init-firewall.sh && \
    printf '%s\n' \
      'node ALL=(ALL) NOPASSWD: /usr/bin/docker' \
      'node ALL=(root) NOPASSWD: /usr/local/bin/init-firewall.sh' \
      'node ALL=(root) NOPASSWD: /usr/sbin/update-ca-certificates' \
      > /etc/sudoers.d/node-firewall && \
    chmod 0440 /etc/sudoers.d/node-firewall
USER node

WORKDIR /workspace
