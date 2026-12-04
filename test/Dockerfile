# Full shell setup (the Mac's, not server/setup.sh) on Ubuntu, with Homebrew on Linux.
# From the repo folder (colima start first):
#   docker build -f test/Dockerfile -t dotfiles-shell .
#   docker run --rm -it dotfiles-shell     # try the shell yourself
FROM ubuntu:24.04

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
      build-essential curl git zsh sudo locales procps file ca-certificates util-linux \
    && locale-gen en_US.UTF-8 && rm -rf /var/lib/apt/lists/*
ENV LANG=en_US.UTF-8 TERM=xterm-256color

# Homebrew refuses to run as root: a normal user with sudo, zsh as login shell
RUN useradd -m -s /bin/zsh dev && echo 'dev ALL=(ALL) NOPASSWD:ALL' >/etc/sudoers.d/dev
USER dev
WORKDIR /home/dev
ENV SHELL=/bin/zsh

RUN NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
ENV BREW=/home/linuxbrew/.linuxbrew/bin/brew

# Brewfile formulas only (casks are macOS apps)
COPY --chown=dev Brewfile /tmp/Brewfile
RUN eval "$($BREW shellenv)" && grep -E '^brew ' /tmp/Brewfile | brew bundle --file=-

# The repo's .zprofile only knows /opt/homebrew and /usr/local; ~/.zprofile is its hook for extras
RUN echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh)"' >~/.zprofile

COPY --chown=dev . /home/dev/dotfiles
RUN eval "$($BREW shellenv)" && ./dotfiles/setup.sh oh_my_zsh links neovim

CMD ["zsh", "-l"]
