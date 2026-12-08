---
venue: ICRA
year: 2017
repo: raaslab__Self-triggered-mechanism
url: https://github.com/raaslab/Self-triggered-mechanism
commit: 3a97a56
paper: Active target tracking with self-triggered communications
languages: MATLAB (run in GNU Octave 9.4)
ros: none (gazebo_pioneer/ uses the MATLAB ROS toolbox; not replicated)
upstream_docker: none
replication_files: CLAUDE.md, Dockerfile, .dockerignore, docker/demo/run_demo.sh, docker/demo/stationary_sweep.m, docker/demo/summarize_stationary.m, docker/demo/moving_target.m
base_image: gnuoctave/octave:9.4.0
gpu_required: "no"
data: synthetic (random initial robot angles; simulated moving target with range measurements)
demo: "upstream selffun.m/periodicfun.m run headless for N robots x trials (paper Fig. 8: convergence steps, messages per robot per step), compared with the authors' own .fig data; plus the 4 moving-target strategies (periodic/self-triggered x centralized/decentralized KF, N=6)"
run_command: docker build -t osrr/raaslab__self-triggered-mechanism:demo . && docker run --rm --cpus=3 -e FULL=1 -v $PWD/out:/out osrr/raaslab__self-triggered-mechanism:demo
result: partial
result_detail: "Fig. 8 reproduced (840 runs, N=3..30 x 30 trials, all converged): self-triggered messages/robot/step 0.25-0.75, mean |diff| 0.007 vs the authors' com.fig; self-triggered converges faster for N>=19 as in constep.fig; but the text claim 'communications < 30% of constant strategy' holds only at N=3 (mean 61.7%, the authors' own figure shows 27-77% too)"
fixes: none to upstream code (runs unchanged in Octave, no shims); headless wrappers replacing the interactive mainselfper.m / mainselfperiKFglocal.m (figure visibility off, CSV output, 3 parallel Octave processes); authors' Fig. 8 data extracted from the .fig files for comparison
image_size: 4.41 GB (almost all the gnuoctave base image)
build_minutes: 1
work_minutes: 45
date: "2026-12-08"
---

## Summary

The repository holds the MATLAB simulations of Zhou and Tokekar's ICRA 2017 paper (self-triggered vs periodic communication for robots tracking a target on a convex boundary), plus MATLAB-ROS scripts for Gazebo and real Pioneer robots. The README is only a title. The simulation code runs **unchanged in GNU Octave 9.4**, with no MATLAB-only functions to shim (`rng` and `atan2d` exist in Octave).

The Docker demo runs the paper's stationary-target study (Fig. 8) headlessly by calling the upstream `selffun.m` and `periodicfun.m`. The repo ships the authors' own MATLAB figures (`self-triggered_simulation&video/com.fig`, `constep.fig`, `wrd.fig`), which hold the plotted data. I extracted that data and compare against it.

With the paper's setting (N = 3..30 robots, 30 trials each, 840 runs), the self-triggered message rate matches the authors' curve within 0.007 on average (0.248 vs 0.272 at N=3, 0.754 vs 0.752 at N=30). Convergence steps match within trial noise. As in the paper, self-triggered converges faster than periodic for large teams (N >= 19 here).

However, the text claim that self-triggered needs "less than 30%" of the constant strategy's communications holds only for N=3, in both our runs and the authors' own figure. Over all N the mean is about 62%. The claim was checked against the arXiv extended version (1704.07475v1), because the ICRA text was not available. Because this headline claim is not met, the result is `partial`, even though the code and figures reproduce.

## Repository

- `comparison_self&periodic_different_number_robots/`: `mainselfper.m` (sweep N=3..30, 30 trials; interactive `errorbar` plots), `selffun.m` (self-triggered), `periodicfun.m` (periodic). Stationary target, unit circle, T=0.5, omega_max=1 deg/step, convergence threshold 0.1N.
- `comparison_of_four_cases_for_moving_target_tracking/`: `mainselfperiKFglocal.m` runs four strategies (periodic/self-triggered x centralized/decentralized KF) on a target moving on a circle (`KF.m`, range measurements sigma 0.2). The robots live on a fixed quadrilateral boundary.
- `mapping_convex_boundary_self&periodic/`, `self-triggered_simulation&video/`: animated variants, .fig/.eps figures and .avi videos.
- `gazebo_pioneer/`: MATLAB Robotics System Toolbox + ROS scripts (rosinit, subscribers, timers) for Gazebo and real Pioneer 3DX robots. The Gazebo world/launch files are not in the repo.

## Steps

1. Read the code: no instructions, but the entry points are clear (`mainselfper.m`, `mainselfperiKFglocal.m`). There are no toolbox dependencies outside `gazebo_pioneer/`.
2. Tried `selffun`/`periodicfun` for N=10 in `gnuoctave/octave:9.4.0`. Both run as-is (about 1-2 s each). `selffun.m` calls `plot()`, so the wrappers set `defaultfigurevisible` off.
3. Wrote `docker/demo/stationary_sweep.m`. It follows the loop of `mainselfper.m`, calls the upstream functions unchanged, and writes one CSV row per run (a non-converged run would be recorded as NaN; there were none). `run_demo.sh` splits the N values over JOBS=3 Octave processes. `summarize_stationary.m` prints the Fig. 8 table, the claim checks and a PNG.
4. Wrote `docker/demo/moving_target.m`, which follows `mainselfperiKFglocal.m` (N=6, 2000 steps, four upstream functions) and prints the summed convergence error over time.
5. The default run (N=3:3:30, 10 trials) took 3 min 10 s (load average 2.9 -> 3.5 on a 16-core host). `FULL=1` (the paper's 840 runs) took 22 min 45 s (load average 2.8 -> 3.7; part 1 took 1349 s on 3 cores).
6. The communication rate (about 0.6) looked far above the paper's "< 30%". I loaded the authors' `com.fig`/`constep.fig`/`wrd.fig` with Octave `load -mat` and extracted the YData. Their own curves give 0.27-0.77, which is what we get. I added these reference arrays to the summary, with a CHECK line.
7. No upstream file was modified; the added files are untracked.

## Result

Full run (`FULL=1`, seed 1), excerpt:

```
   N |   conv per      paper |  conv self      paper |  msgs self      paper
   3 |      115.4      100.3 |      116.8      101.5 |      0.248      0.272
   6 |      119.3      111.0 |      122.8      114.6 |      0.417      0.411
  10 |      118.0      120.3 |      122.8      125.6 |      0.540      0.546
  15 |      129.8      129.5 |      134.0      134.0 |      0.655      0.657
  20 |      128.2      116.1 |      125.4      113.2 |      0.708      0.704
  25 |      101.0      118.2 |       88.2      104.2 |      0.744      0.747
  30 |      101.9       91.8 |       88.4       77.0 |      0.754      0.752
[demo] messages self-triggered: mean |ours - paper fig| = 0.007
[demo] CHECK "Fig. 8b messages curve reproduced (mean abs diff < 0.05)": MET
[demo] runs: 840, non-converged (2000 steps): 0
[demo] self-triggered messages per robot per step (periodic = 1): mean 0.617, min 0.101, max 0.856
[demo] N values where self-triggered converges faster on average: [19 20 21 22 23 24 25 26 27 28 29 30]
[demo] mean conv. steps ratio self/periodic: 0.980
[demo] CLAIM (paper text) "communications < 30% of constant strategy": NOT MET (mean 61.7%; authors' own Fig. 8b: 27-77%)
[demo] CLAIM "in some cases self-triggered converges faster": MET

[demo] moving target: N=6, steps=2000, initial angles [48 92 162 178 275 305]
strategy                              Cerr k=2     k=500    k=1000     k=end   mean k>=1000  first<0.1N
periodic + centralized KF                91.41     21.22     35.36      8.28          16.85         NaN
periodic + decentralized KF              99.27     20.54     35.13     11.75          19.69         NaN
self-triggered + centralized KF          90.70     31.28     52.14     11.14          26.59         NaN
self-triggered + decentralized KF        94.64    239.03    230.41     24.98         135.78         NaN
[demo] RESULT: PASS (code runs; see CLAIM lines for the paper's quantitative claims)
```

The wrong-direction metric (`wrd.fig`) shows the same pattern as in the paper: periodic is 0 at N=3 and the curves cross at large N. In our runs, self-triggered has less wrong-direction motion than periodic for N >= 16.

The moving-target part is qualitatively consistent with the extended paper. Both periodic strategies perform alike. Self-triggered + centralized KF is close to them. Self-triggered + decentralized KF "performs the worst". The ICRA paper's own moving-target numbers are not available to compare against.

## How to reproduce

```
git clone -b osrr-replication https://github.com/OpenSourceRoboticsRepos/raaslab__Self-triggered-mechanism.git
cd raaslab__Self-triggered-mechanism
docker build --progress=plain -t osrr/raaslab__self-triggered-mechanism:demo .
# reduced sweep (N=3:3:30 x 10 trials) + moving target, ~3 min on 3 cores
docker run --rm --cpus=3 -v $PWD/out:/out osrr/raaslab__self-triggered-mechanism:demo
# paper setting (N=3..30 x 30 trials), ~23 min on 3 cores
docker run --rm --cpus=3 -e FULL=1 -v $PWD/out:/out osrr/raaslab__self-triggered-mechanism:demo
```

The outputs go to `out/`: `stationary_*.csv`, `summary.txt`, `fig8_stationary.png` and `moving_target.txt`. The environment variables `NLIST`, `TRIALS`, `JOBS` and `SEED` tune the run.

## Comparison with Try to Start It! (2018)

- Table I (2018): listed as Matlab only, with no OS, middleware or dependency information. That is still true; the README is still just the title, and the repo has had no commits since Nov 2017.
- Table II (2018): problem "No instructions", fixed: yes. In 2018 the demonstration scripts were identified by hand and run in MATLAB R2015a (Ubuntu 14.04). Following the paper's method, MATLAB code was not dockerized, so there was no Docker image.
- Now: the "no instructions" problem still exists, and the entry points still have to be found by hand. What is new: the code runs unchanged in free GNU Octave 9.4 in Docker, with no MATLAB licence and no shims. The demo is headless and self-terminating, and the paper's Fig. 8 is quantitatively reproduced against the authors' own figure data. A further finding is that the paper's "< 30% communication" statement is not supported by the authors' own Fig. 8 for N > 3.
- Not covered then or now: `gazebo_pioneer/` (MATLAB ROS toolbox, Gazebo world not provided, real Pioneer robots).

## Limitations / notes

- The ICRA paper PDF was not available here. The quantitative claims ("< 30%", "in some cases converges faster") and the figure semantics come from the arXiv extended version 1704.07475v1, which says the ICRA version is a preliminary version of it without pairing or Gazebo. The comparison is therefore mainly against the authors' own `.fig` files shipped in the repo.
- The code uses T=0.5 and omega_max=1 (deg); the extended paper states Delta t = 0.1 s and omega_max = pi/180 rad/s. We kept the code's values, which reproduce the authors' figures.
- Random initial angles differ from the authors' runs (unseeded in upstream), so convergence-step curves agree only within trial noise (std about 30-50 steps).
- Moving-target metric: the summed angular error never drops below 0.1N because the target keeps moving. There is no paper number to compare against; `selfconvexKFcentrafun.m` does not return its communication record, so message counts for the moving case are not reported.
- `gazebo_pioneer/` needs MATLAB with the Robotics System Toolbox, ROS and a Gazebo world that is not in the repo, so it is not replicable as is.
- Octave prints a harmless "gnuplot toolkit is discouraged" warning in part 1 (`selffun.m` calls `plot`).
