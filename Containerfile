FROM docker.io/library/debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    bison build-essential ca-certificates clang curl file flex gawk \
    gettext git jq libelf-dev libncurses-dev libssl-dev python3 python3-setuptools \
    rsync unzip wget xz-utils zlib1g-dev zstd
RUN useradd -m -d /work builder
WORKDIR /work
