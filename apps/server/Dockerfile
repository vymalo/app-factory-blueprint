FROM lukemathwalker/cargo-chef:0.1.78-rust-1.98.1-bookworm AS chef
WORKDIR /src

FROM chef AS planner
COPY schema /src/schema
COPY s.contracts.lock /src/s.contracts.lock
COPY apps/server /src/apps/server
WORKDIR /src/apps/server
RUN cargo chef prepare --recipe-path /src/recipe.json

FROM chef AS build
WORKDIR /src/apps/server
COPY --from=planner /src/recipe.json /src/apps/server/recipe.json
RUN cargo chef cook --release --locked --recipe-path recipe.json --package app-server
COPY schema /src/schema
COPY s.contracts.lock /src/s.contracts.lock
COPY apps/server /src/apps/server
RUN cargo build --release --locked --package app-server

FROM gcr.io/distroless/cc-debian12:nonroot
COPY --from=build /src/apps/server/target/release/app-server /app-server
USER 65532:65532
ENV LISTEN_ADDR=0.0.0.0:8080
EXPOSE 8080
ENTRYPOINT ["/app-server"]
