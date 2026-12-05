FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV HOME=/root
ENV DOTFILES_TEST_CONTAINER=1

RUN apt-get update && apt-get install -y \
    bash \
    fish \
    git \
    curl \
    openssh-client \
    util-linux \
    && rm -rf /var/lib/apt/lists/*

# Stub: brew — exits 1 for list (not installed), 0 for everything else
RUN cat > /usr/local/bin/brew <<'EOF'
#!/usr/bin/env bash
case "$*" in
  "list --cask "*|"list "*) exit 1 ;;
  *) exit 0 ;;
esac
EOF
RUN chmod +x /usr/local/bin/brew

COPY . /dotfiles
WORKDIR /dotfiles

# Config transfers use Git's ignore matching; host Git metadata is excluded.
RUN git init -q

RUN chmod +x install.sh scripts/brew.sh scripts/tools.sh scripts/shell.sh

CMD ["bash", "install.sh"]
