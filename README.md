# Geospatial Dev Container

A short Podman-based development setup for GPU-accelerated geospatial work with RAPIDS, JupyterLab, Streamlit, and common ML/data tools. The image is built from a `Containerfile`, configured with an env file, and started with `podman compose`.

## Files

- `compose.yaml` defines the `dev` service, ports, volumes, GPU access, and runtime options.
- `container.env.example` provides example variables for image name, ports, and host paths.
- `Containerfile` builds on NVIDIA RAPIDS and installs extra CLI tools plus the conda environment.

## Configure

Copy the example env file to `.env` and update the host paths for your workspace, data, and optional config directories. Default host ports are `8888` for JupyterLab, `8501` for Streamlit, `8787` for the Dask dashboard, and `8786` for the Dask scheduler.

```bash
cp container.env.example .env
nano .env
```

## Start

Build and start the container in the background:

```bash
podman compose up --build -d
```

JupyterLab listens on `127.0.0.1:8888` by default and the container command starts it without a token or password.

## Use

Open JupyterLab at `http://127.0.0.1:8888`. Your host workspace is mounted at `/home/rapids/workspace` and your data directory is mounted at `/home/rapids/data`.

To open a shell inside the container:

```bash
podman compose exec dev bash
```

## Stop

```bash
podman compose down
```

## Notes

This setup expects NVIDIA GPU access and requests `nvidia.com/gpu=all`. The volume mounts use `:Z`, which is useful on SELinux-enabled systems.
