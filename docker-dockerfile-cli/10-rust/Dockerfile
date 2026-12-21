FROM rust:1-slim-bookworm AS build
WORKDIR /build
COPY Cargo.toml Cargo.lock ./
COPY src/ ./src/
RUN cargo build --locked --release

FROM debian:bookworm-slim
RUN useradd --create-home appuser
WORKDIR /home/appuser
COPY --from=build /build/target/release/rust-app ./rust-app
USER appuser
CMD ["./rust-app"]
