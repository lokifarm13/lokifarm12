FROM gcc:14-bookworm AS build
WORKDIR /app
COPY hello.cpp .
RUN g++ -static -O2 -o hello hello.cpp

FROM alpine:3.22
COPY --from=build /app/hello /usr/local/bin/hello
CMD ["hello"]
