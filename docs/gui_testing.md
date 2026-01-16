# GUI Test + X11 Docker Notes

## Local X11 passthrough
Build the container and run QuakePrism with host X11:

```bash
docker build -t quakeprism-x11 .

xhost +local:root

docker run --rm \
  -e DISPLAY=$DISPLAY \
  -v /tmp/.X11-unix:/tmp/.X11-unix \
  quakeprism-x11
```

## BDD test run (with Xvfb)
Run the GUI BDD test and record artifacts:

```bash
docker run --rm \
  -e USE_XVFB=1 \
  -v "$PWD/artifacts":/workspace/artifacts \
  quakeprism-x11 \
  ./scripts/run_bdd.sh
```
