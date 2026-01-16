FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    git \
    pkg-config \
    libsdl2-dev \
    libsdl2-image-dev \
    libglew-dev \
    libglm-dev \
    libgl1-mesa-dev \
    libglu1-mesa-dev \
    python3 \
    python3-pip \
    xvfb \
    xauth \
    x11-utils \
    xdotool \
    ffmpeg \
    imagemagick \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace
COPY . /workspace

RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
    && cmake --build build -j"$(nproc)"

RUN pip3 install --no-cache-dir behave

ENV DISPLAY=:0

CMD ["./build/QuakePrism"]
