FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    build-essential \
    chrpath \
    cpio \
    debianutils \
    diffstat \
    file \
    gawk \
    gcc \
    git \
    iputils-ping \
    libacl1 \
    liblz4-tool \
    locales \
    python3 \
    python3-git \
    python3-jinja2 \
    python3-pexpect \
    python3-pip \
    python3-subunit \
    socat \
    texinfo \
    unzip \
    wget \
    xz-utils \
    zstd \
    sudo \
    && rm -rf /var/lib/apt/lists/*

RUN locale-gen en_US.UTF-8

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

RUN groupmod -n schneios-creator ubuntu && \
    usermod -l schneios-creator \
            -d /home/schneios-creator \
            -m ubuntu

# Mount points
RUN mkdir -p \
    /project \
    /work \
    /downloads \
    /sstate && \
    chown -R schneios-creator:schneios-creator \
    /project \
    /work \
    /downloads \
    /sstate

RUN usermod -aG sudo schneios-creator && \
    echo "schneios-creator ALL=(ALL) NOPASSWD:ALL" \
    > /etc/sudoers.d/schneios-creator && \
    chmod 0440 /etc/sudoers.d/schneios-creator

USER schneios-creator

# Suppress Ubuntu's interactive sudo hint after the OE configuration output.
RUN touch /home/schneios-creator/.hushlogin

ENV OE_CORE=/project/layers/openembedded-core
ENV BUILD_DIR=/work/build
ENV TEMPLATECONF=$OE_CORE/meta/conf/templates/default

WORKDIR /work

# Copy configuration only, never host build outputs or caches. Keep command
# arguments intact so the same entrypoint supports interactive and smoke checks.
ENTRYPOINT ["bash", "-lc", "mkdir -p \"$BUILD_DIR/conf\" && cp -a /project/build/conf/. \"$BUILD_DIR/conf/\" && exec \"$@\"", "--"]
CMD ["bash"]
