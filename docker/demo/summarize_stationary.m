function ok = summarize_stationary(csvfiles, outpng)
% Aggregates the CSVs from stationary_sweep.m, prints the table behind the
% paper's Fig. 8 (convergence steps, messages per robot per step, direction
% switches, wrong-direction motion) and checks the paper's claims.
  D = [];
  for k = 1:numel(csvfiles)
    D = [D; dlmread(csvfiles{k}, ',', 1, 0)];
  end
  Ns = unique(D(:,1))';
  printf('\n[demo] Stationary target: self-triggered vs periodic (mean +- std over trials)\n');
  printf('%4s %6s | %15s %15s | %13s | %11s %11s | %11s %11s\n', 'N', 'trials', ...
         'conv self', 'conv periodic', 'msgs self', 'switch self', 'switch per', 'wrong self', 'wrong per');
  R = [];
  for N = Ns
    d = D(D(:,1)==N, :);
    sc = d(:,3); pc = d(:,8); sm = d(:,4);
    printf('%4d %6d | %7.1f +- %5.1f %7.1f +- %5.1f | %5.3f +- %5.3f | %11.2f %11.2f | %11.2f %11.2f\n', ...
      N, rows(d), mean(sc), std(sc), mean(pc), std(pc), mean(sm), std(sm), ...
      mean(d(:,5)), mean(d(:,9)), mean(d(:,7)), mean(d(:,11)));
    R = [R; N mean(sc) std(sc) mean(pc) std(pc) mean(sm) std(sm) mean(d(:,7)) mean(d(:,11))];
  end
  % Reference curves of the paper's Fig. 8, read from the authors' own MATLAB
  % figures in self-triggered_simulation&video/{constep,com,wrd}.fig (N = 3..30)
  refN = 3:30;
  ref_conv_per  = [100.3 105.7 113.7 111 109.8 117.9 109.8 120.3 118.7 118.6 121.6 112.2 129.5 117.6 122.8 131.7 118.7 116.1 114.4 114.8 138.1 101.3 118.2 109.5 102 117 78.2 91.83];
  ref_conv_self = [101.5 108 117 114.6 114.1 122 114.2 125.6 123.7 124.3 127.4 115.4 134 119.4 123.4 133.1 116.3 113.2 109.1 109 130.9 93.33 104.2 100.1 91.13 98.9 69.53 77.03];
  ref_msgs_self = [0.2724 0.333 0.3691 0.4114 0.4493 0.4822 0.5217 0.5464 0.5596 0.5938 0.6099 0.6301 0.6568 0.6678 0.6756 0.6882 0.7081 0.7037 0.7176 0.7269 0.7498 0.7238 0.7474 0.7469 0.7384 0.7672 0.7435 0.7522];
  printf('\n[demo] Comparison with the authors'' Fig. 8 data (.fig files in the repo)\n');
  printf('%4s | %10s %10s | %10s %10s | %10s %10s\n', 'N', 'conv per', 'paper', 'conv self', 'paper', 'msgs self', 'paper');
  dm = []; 
  for r = 1:rows(R)
    j = find(refN == R(r,1));
    if isempty(j), continue; end
    printf('%4d | %10.1f %10.1f | %10.1f %10.1f | %10.3f %10.3f\n', R(r,1), R(r,4), ref_conv_per(j), ...
           R(r,2), ref_conv_self(j), R(r,6), ref_msgs_self(j));
    dm = [dm; R(r,6) - ref_msgs_self(j)];
  end
  printf('[demo] messages self-triggered: mean |ours - paper fig| = %.3f\n', mean(abs(dm)));
  printf('[demo] CHECK "Fig. 8b messages curve reproduced (mean abs diff < 0.05)": %s\n', ifelse_str(mean(abs(dm)) < 0.05));
  nfail = sum(any(isnan(D(:,[3 4 8])), 2));
  msgs = D(:,4); msgs = msgs(~isnan(msgs));
  faster = R(:,2) < R(:,4);
  printf('\n[demo] runs: %d, non-converged (2000 steps): %d\n', rows(D), nfail);
  printf('[demo] self-triggered messages per robot per step (periodic = 1): mean %.3f, min %.3f, max %.3f\n', ...
         mean(msgs), min(msgs), max(msgs));
  printf('[demo] N values where self-triggered converges faster on average: %s\n', mat2str(R(faster,1)'));
  printf('[demo] mean conv. steps ratio self/periodic: %.3f\n', mean(R(:,2)./R(:,4)));
  claim_comm = mean(msgs) < 0.30;
  printf('[demo] CLAIM (paper text) "communications < 30%% of constant strategy": %s (mean %.1f%%; authors'' own Fig. 8b: 27-77%%)\n', ...
         ifelse_str(claim_comm), 100*mean(msgs));
  claim_fast = any(faster);
  printf('[demo] CLAIM "in some cases self-triggered converges faster": %s\n', ifelse_str(claim_fast));
  ok = (nfail == 0) && (mean(msgs) < 1);
  if nargin > 1 && ~isempty(outpng)
    try
      warning('off', 'all'); graphics_toolkit('gnuplot'); h = figure('visible', 'off');
      subplot(1,2,1); hold on;
      errorbar(R(:,1), R(:,4), R(:,5), 'r'); errorbar(R(:,1), R(:,2), R(:,3), 'b');
      legend('Periodic', 'Self-triggered'); xlabel('Number of robots'); ylabel('Convergence steps');
      subplot(1,2,2); hold on;
      plot(R(:,1), ones(size(R(:,1))), 'r'); errorbar(R(:,1), R(:,6), R(:,7), 'b');
      legend('Periodic', 'Self-triggered'); xlabel('Number of robots'); ylabel('Avg. communications');
      print(h, outpng, '-dpng'); printf('[demo] figure written: %s\n', outpng);
    catch err
      printf('[demo] (figure not written: %s)\n', err.message);
    end
  end
end
function s = ifelse_str(b)
  if b, s = 'MET'; else, s = 'NOT MET'; end
end
