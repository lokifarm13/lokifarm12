FROM ubuntu:22.04 AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential cmake ninja-build libfltk1.3-dev libxft-dev libxext-dev \
    libxinerama-dev libxcursor-dev libxrender-dev libxfixes-dev libgl-dev \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY CMakeLists.txt main.cpp ./
RUN cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release \
    && cmake --build build --parallel 2

FROM ubuntu:22.04 AS app
ENV LANG=C.UTF-8
RUN apt-get update && apt-get install -y --no-install-recommends \
    libfltk1.3 libxft2 fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /app/build/fltk_demo /usr/local/bin/fltk_demo
CMD ["fltk_demo"]

FROM app AS evidence
RUN apt-get update && apt-get install -y --no-install-recommends \
    imagemagick x11-apps x11-utils xauth xvfb \
    && rm -rf /var/lib/apt/lists/*
COPY capture.sh /usr/local/bin/capture
RUN chmod 755 /usr/local/bin/capture
CMD ["xvfb-run", "-a", "-s", "-screen 0 640x480x24 -nolisten tcp", "/usr/local/bin/capture", "fltk_demo", "300x180"]

FROM app AS final
