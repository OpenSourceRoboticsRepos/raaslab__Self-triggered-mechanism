# CLAUDE.md

## What this is

MATLAB code for L. Zhou and P. Tokekar, "Active target tracking with self-triggered communications", ICRA 2017 (DOI 10.1109/ICRA.2017.7989244; extended version arXiv:1704.07475, T-ASE 2018). A team of robots moves on a convex boundary around a target; positions are mapped to angles on a unit circle and each robot moves towards the midpoint of its (guaranteed) Voronoi segment. In the **self-triggered** strategy a robot only asks its neighbours for their positions when its prediction of their motion becomes too uncertain; the baseline is **periodic/constant** communication (every step). The target is estimated with a (centralized or decentralized) Kalman filter from range measurements.

The upstream README is a single title line; there are no instructions.

## Layout

- `comparison_self&periodic_different_number_robots/` - paper Fig. 8 (stationary target). `mainselfper.m` sweeps N = 3..30 robots, 30 random trials each, calling `selffun.m` (self-triggered) and `periodicfun.m` (periodic); outputs convergence steps, messages per robot per step, direction switches, control effort, wrong-direction motion; plots with `errorbar`.
- `comparison_of_four_cases_for_moving_target_tracking/` - moving target on a circle (`KF.m`, range measurements, sigma 0.2). `mainselfperiKFglocal.m` runs `periconvexKFcentrafun`, `periconvexKFdistrifun`, `selfconvexKFcentrafun`, `selfKFdistri2fun` (N=6, 2000 steps) and plots the summed convergence error. `*_fun`-less scripts are older interactive/animated variants. Boundary: fixed quadrilateral (`angulartopositionfun.m`).
- `mapping_convex_boundary_self&periodic/` - animated scripts mapping the circle back to the convex boundary.
- `self-triggered_simulation&video/` - figures (.fig/.eps), videos (.avi), older scripts.
- `gazebo_pioneer/` - MATLAB Robotics System Toolbox + ROS scripts for Gazebo / real Pioneer 3DX robots (rosinit, rossubscriber, timers). Not runnable without MATLAB + ROS toolbox + the Gazebo world (not in the repo).

## Build / run

No build. Runs unchanged in GNU Octave 9.4 (`rng`, `atan2d` exist in Octave; no shims needed). Run scripts from inside their folder (functions are resolved from the current directory).

## Docker (replication)

- `Dockerfile` (FROM `gnuoctave/octave:9.4.0`) copies the repo to `/repo`; `.dockerignore` drops `.git`, videos and macOS `._*` files.
- `docker/demo/run_demo.sh` (default CMD): part 1 calls the upstream `selffun.m`/`periodicfun.m` through `docker/demo/stationary_sweep.m` (JOBS=3 parallel Octave processes, CSV per process), then `summarize_stationary.m` prints the Fig. 8 table, the claim checks and writes `fig8_stationary.png`; part 2 runs `moving_target.m` (four strategies, N=6). Ends with `[demo] RESULT: PASS|FAIL`.
- Env: `FULL=1` (paper setting N=3..30, 30 trials), `NLIST`, `TRIALS`, `JOBS`, `SEED`, `OUT` (default `/out`).

```
docker build -t osrr/raaslab__self-triggered-mechanism:demo .
docker run --rm --cpus=3 -v $PWD/out:/out osrr/raaslab__self-triggered-mechanism:demo
docker run --rm --cpus=3 -e FULL=1 -v $PWD/out:/out osrr/raaslab__self-triggered-mechanism:demo
```
