# Replication image for raaslab/Self-triggered-mechanism
# (L. Zhou, P. Tokekar, "Active target tracking with self-triggered
#  communications", ICRA 2017). The original code is MATLAB; here it runs
# unchanged in GNU Octave 9.4 (no MATLAB licence needed, no shims required).
#
# Build:  docker build -t osrr/raaslab__self-triggered-mechanism:demo .
# Demo:   docker run --rm --cpus=3 -v $PWD/out:/out osrr/raaslab__self-triggered-mechanism:demo
#         (reduced sweep N=3:3:30 x 10 trials + moving-target four-case run, ~10 min)
# Paper setting of mainselfper.m (N=3..30, 30 trials, ~25 min on 3 cores):
#         docker run --rm --cpus=3 -e FULL=1 -v $PWD/out:/out osrr/raaslab__self-triggered-mechanism:demo
# Env: NLIST, TRIALS, JOBS (default 3), SEED, OUT. Results/CSV/PNG go to /out.
# Not covered: gazebo_pioneer/ (MATLAB Robotics System Toolbox + ROS/Gazebo
# and real Pioneer robots) and the interactive plotting scripts.
FROM gnuoctave/octave:9.4.0
ENV DEBIAN_FRONTEND=noninteractive
COPY . /repo
RUN chmod +x /repo/docker/demo/run_demo.sh
WORKDIR /repo
CMD ["/repo/docker/demo/run_demo.sh"]
