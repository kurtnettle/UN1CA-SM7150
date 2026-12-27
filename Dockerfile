FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y curl gnupg && \
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | gpg --dearmor -o /usr/share/keyrings/githubcli-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null

    
RUN apt-get update && apt-get install -y \
    bash git gh sudo wget curl vim-common \
    build-essential clang lld cmake ninja-build pkg-config ccache kmod \
    openjdk-17-jdk libsmali-java apksigner \
    python3 python3-pip python3-venv shellcheck jq locales \
    attr libbrotli-dev libbz2-dev libgtest-dev libprotobuf-dev \
    libunwind-dev libpcre2-dev libzstd-dev liblz4-dev \
    ffmpeg webp file bc cpio rsync \
    p7zip-full brotli lz4 unzip zip zstd \
    protobuf-compiler patchelf \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*


# 3. Configure Locale
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8
RUN sed -i -e 's/# en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen && \
    locale-gen en_US.UTF-8 && \
    update-locale LANG=en_US.UTF-8    
    
# 4. JAVA
ENV JAVA_HOME=/usr/lib/jvm/default-java
ENV PATH=$JAVA_HOME/bin:$PATH

# 5. Default user with no pass root
RUN install -d -m 0755 /etc/sudoers.d && \
    printf '%s\n' 'ubuntu ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/custom-users && \
    chmod 0440 /etc/sudoers.d/custom-users && \
    visudo -cf /etc/sudoers.d/custom-users

WORKDIR /workspace