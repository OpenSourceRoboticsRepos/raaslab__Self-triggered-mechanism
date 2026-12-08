function stationary_sweep(Nlist, num_trials, seed, outcsv)
% Headless re-run of comparison_self&periodic_different_number_robots/mainselfper.m
% (stationary target, Fig. 8 of the paper): for each number of robots N and
% each trial, draw random initial angles on the circle and run the UPSTREAM
% selffun.m (self-triggered) and periodicfun.m (constant/periodic
% communication) unchanged, with the same convergence threshold 0.1*N.
% Writes one CSV row per (N, trial).
  set(0, 'defaultfigurevisible', 'off');   % selffun.m calls plot()
  rand('seed', seed); rand('state', seed);
  fid = fopen(outcsv, 'w');
  fprintf(fid, 'N,trial,self_conv,self_msgs,self_switch,self_absu,self_wrong,per_conv,per_switch,per_absu,per_wrong\n');
  for N = Nlist
    for t = 1:num_trials
      initheta = round(sort(360*rand(N,1)));
      s = nan(1,5); p = nan(1,4);
      try
        [s(1),s(2),s(3),s(4),s(5)] = selffun(N, initheta, 0.1*N);
      catch err
        fprintf(2, '[demo] self N=%d trial=%d did not converge: %s\n', N, t, err.message);
      end
      try
        [p(1),p(2),p(3),p(4)] = periodicfun(N, initheta, 0.1*N);
      catch err
        fprintf(2, '[demo] periodic N=%d trial=%d did not converge: %s\n', N, t, err.message);
      end
      close all;
      fprintf(fid, '%d,%d,%g,%g,%g,%g,%g,%g,%g,%g,%g\n', N, t, s, p);
      fflush(fid);
    end
    printf('[demo] N=%d done (%d trials)\n', N, num_trials); fflush(stdout);
  end
  fclose(fid);
end
