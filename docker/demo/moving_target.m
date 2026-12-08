function moving_target(N, maxstep, seed)
% Headless re-run of comparison_of_four_cases_for_moving_target_tracking/
% mainselfperiKFglocal.m: one random initial configuration, the moving
% target (KF.m, circle) tracked by the four strategies; the upstream
% functions are called unchanged. Prints the total convergence error
% sum_i |theta_i - Voronoi midpoint_i| over time for each strategy.
  set(0, 'defaultfigurevisible', 'off');
  rand('seed', seed); rand('state', seed);
  initheta = round(sort(360*rand(N,1)));
  printf('[demo] moving target: N=%d, steps=%d, initial angles %s\n', N, maxstep, mat2str(initheta'));
  names = {'periodic + centralized KF', 'periodic + decentralized KF', ...
           'self-triggered + centralized KF', 'self-triggered + decentralized KF'};
  fns = {@periconvexKFcentrafun, @periconvexKFdistrifun, @selfconvexKFcentrafun, @selfKFdistri2fun};
  printf('%-36s %9s %9s %9s %9s %14s %11s\n', 'strategy', 'Cerr k=2', 'k=500', 'k=1000', 'k=end', 'mean k>=1000', 'first<0.1N');
  for j = 1:4
    tic; Con = fns{j}(N, initheta, maxstep); e = sum(Con); dt = toc;
    kc = find(e(2:end) < 0.1*N, 1, 'first') + 1; if isempty(kc), kc = NaN; end
    printf('%-36s %9.2f %9.2f %9.2f %9.2f %14.2f %11g  (%.1fs)\n', names{j}, e(2), e(min(500,end)), ...
           e(min(1000,end)), e(end), mean(e(min(1000,end):end)), kc, dt);
    if any(~isfinite(e)), printf('[demo] WARNING: non-finite error in %s\n', names{j}); end
  end
end
