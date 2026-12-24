FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        dpkg \
        fakeroot \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --shell /bin/bash builder \
    && mkdir -p /work /output \
    && chown builder:builder /work /output

USER builder
WORKDIR /work

CMD ["/bin/bash"]
