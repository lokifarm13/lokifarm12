FROM debian:bookworm-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends fp-compiler \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY hello.pas ./
RUN fpc -FcUTF8 hello.pas

FROM debian:bookworm-slim
WORKDIR /app
COPY --from=build /src/hello ./hello
USER 65534:65534
CMD ["./hello"]
