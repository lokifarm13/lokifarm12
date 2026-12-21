FROM ubuntu:22.04 AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential cmake ninja-build qt6-base-dev qt6-base-dev-tools libgl-dev \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY CMakeLists.txt main.cpp ./
RUN cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release \
    && cmake --build build --parallel 2

FROM ubuntu:22.04 AS app
ENV LANG=C.UTF-8
ENV QT_QPA_PLATFORM=xcb QT_X11_NO_MITSHM=1
RUN apt-get update && apt-get install -y --no-install-recommends \
    libqt6widgets6 qt6-qpa-plugins libxkbcommon-x11-0 libxcb-cursor0 fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /app/build/qt6_demo /usr/local/bin/qt6_demo
CMD ["qt6_demo"]

FROM app AS evidence
RUN apt-get update && apt-get install -y --no-install-recommends \
    imagemagick x11-apps x11-utils xauth xvfb \
    && rm -rf /var/lib/apt/lists/*
COPY capture.sh /usr/local/bin/capture
RUN chmod 755 /usr/local/bin/capture
CMD ["xvfb-run", "-a", "-s", "-screen 0 640x480x24 -nolisten tcp", "/usr/local/bin/capture", "qt6_demo", "400x200"]

FROM app AS final
