# Build stage
FROM golang:1.21.1-bookworm AS builder

WORKDIR /source
COPY . . 

RUN useradd -u 1000 service                                                     \
 && apt-get update && apt-get -y --no-install-recommends install                \
        cmake                                                                   \
 && ./build.sh -b                                                               \
 && ./build.sh -f                                                               \
 && mkdir -p /build/usr/bin                                                     \
 && cp -r /source/models /build/models                                          \
 && cp /source/bin/service  /build/usr/bin/                                     \
 && ldd /build/usr/bin/service | tr -s '[:blank:]' '\n'                         \
  | grep '^/' | xargs -I % sh -c 'mkdir -p /build/$(dirname %); cp % /build/%;'

# Final stage
FROM scratch

COPY --from=builder --chown=1000:1000 /build /
COPY --from=builder /etc/passwd /etc/passwd

USER 1000:1000

EXPOSE 9999 9999

CMD [ "/usr/bin/service", "-m", "/models/7B/ggml-model-q4_0.bin" ]
