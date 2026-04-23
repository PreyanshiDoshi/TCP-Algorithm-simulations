clc; clear; close all;

%parameters
max_time   = 200;          
bandwidth  = 64;           
loss_probs = [0.01, 0.05, 0.10];   
rtt_values = [0.05, 0.1, 0.2];     
base_loss  = 0.05;
base_rtt   = 0.1;

rng(42);  

%congestion window increments (base conditions)
[cwnd_tahoe,   tp_t, rx_t, rec_t] = simulate_tahoe(base_loss, base_rtt, bandwidth, max_time);
[cwnd_reno,    tp_r, rx_r, rec_r] = simulate_reno(base_loss, base_rtt, bandwidth, max_time);
[cwnd_newreno, tp_n, rx_n, rec_n] = simulate_newreno(base_loss, base_rtt, bandwidth, max_time);

figure('Name','CWND Evolution','Position',[100 100 1000 350]);
t = 1:max_time;
plot(t, cwnd_tahoe,   'r-',  'LineWidth', 1.5); hold on;
plot(t, cwnd_reno,    'b--', 'LineWidth', 1.5);
plot(t, cwnd_newreno, 'g-.', 'LineWidth', 1.5);
xlabel('Time (RTT rounds)'); ylabel('Congestion Window (cwnd)');
title('Congestion Window Evolution — Tahoe vs Reno vs New Reno (Loss=5%, RTT=100ms)');
legend('TCP Tahoe','TCP Reno','TCP New Reno','Location','northwest');
grid on;
saveas(gcf, 'cwnd_evolution.png');

%throughput vs packet loss
thr_tahoe = zeros(1,3); thr_reno = zeros(1,3); thr_newreno = zeros(1,3);
for i = 1:length(loss_probs)
    [~, thr_tahoe(i),   ~, ~] = simulate_tahoe(loss_probs(i),   base_rtt, bandwidth, max_time);
    [~, thr_reno(i),    ~, ~] = simulate_reno(loss_probs(i),    base_rtt, bandwidth, max_time);
    [~, thr_newreno(i), ~, ~] = simulate_newreno(loss_probs(i), base_rtt, bandwidth, max_time);
end

figure('Name','Throughput vs Packet Loss','Position',[100 100 700 400]);
x = categorical({'1%','5%','10%'});
bar(x, [thr_tahoe; thr_reno; thr_newreno]');
xlabel('Packet Loss Probability'); ylabel('Throughput (segments/s)');
title('Throughput vs Packet Loss Rate');
legend('TCP Tahoe','TCP Reno','TCP New Reno');
grid on;
saveas(gcf, 'throughput_vs_loss.png');

%throughput vs round trip time
thr_t2 = zeros(1,3); thr_r2 = zeros(1,3); thr_n2 = zeros(1,3);
for i = 1:length(rtt_values)
    [~, thr_t2(i), ~, ~] = simulate_tahoe(base_loss,   rtt_values(i), bandwidth, max_time);
    [~, thr_r2(i), ~, ~] = simulate_reno(base_loss,    rtt_values(i), bandwidth, max_time);
    [~, thr_n2(i), ~, ~] = simulate_newreno(base_loss, rtt_values(i), bandwidth, max_time);
end

figure('Name','Throughput vs RTT','Position',[100 100 700 400]);
x2 = categorical({'50ms','100ms','200ms'});
bar(x2, [thr_t2; thr_r2; thr_n2]');
xlabel('Round Trip Time (RTT)'); ylabel('Throughput (segments/s)');
title('Throughput vs RTT');
legend('TCP Tahoe','TCP Reno','TCP New Reno');
grid on;
saveas(gcf, 'throughput_vs_rtt.png');

%retransmission count
rx_t_all = zeros(1,3); rx_r_all = zeros(1,3); rx_n_all = zeros(1,3);
for i = 1:length(loss_probs)
    [~, ~, rx_t_all(i), ~] = simulate_tahoe(loss_probs(i),   base_rtt, bandwidth, max_time);
    [~, ~, rx_r_all(i), ~] = simulate_reno(loss_probs(i),    base_rtt, bandwidth, max_time);
    [~, ~, rx_n_all(i), ~] = simulate_newreno(loss_probs(i), base_rtt, bandwidth, max_time);
end

figure('Name','Retransmissions vs Loss','Position',[100 100 700 400]);
bar(x, [rx_t_all; rx_r_all; rx_n_all]');
xlabel('Packet Loss Probability'); ylabel('Retransmission Count');
title('Retransmission Count vs Packet Loss');
legend('TCP Tahoe','TCP Reno','TCP New Reno');
grid on;
saveas(gcf, 'retransmissions_vs_loss.png');

%recovery time
rec_t_all = zeros(1,3); rec_r_all = zeros(1,3); rec_n_all = zeros(1,3);
for i = 1:length(loss_probs)
    [~, ~, ~, rec_t_all(i)] = simulate_tahoe(loss_probs(i),   base_rtt, bandwidth, max_time);
    [~, ~, ~, rec_r_all(i)] = simulate_reno(loss_probs(i),    base_rtt, bandwidth, max_time);
    [~, ~, ~, rec_n_all(i)] = simulate_newreno(loss_probs(i), base_rtt, bandwidth, max_time);
end

figure('Name','Recovery Time vs Loss','Position',[100 100 700 400]);
bar(x, [rec_t_all; rec_r_all; rec_n_all]');
xlabel('Packet Loss Probability'); ylabel('Total Recovery Time (RTT rounds)');
title('Recovery Time vs Packet Loss');
legend('TCP Tahoe','TCP Reno','TCP New Reno');
grid on;
saveas(gcf, 'recovery_time_vs_loss.png');

%individual cwnd subplots
figure('Name','Individual CWNDs','Position',[100 100 1100 800]);
subplot(3,1,1);
plot(1:max_time, cwnd_tahoe, 'r-', 'LineWidth', 1.4);
title('TCP Tahoe — cwnd Evolution'); xlabel('Time'); ylabel('cwnd'); grid on;

subplot(3,1,2);
plot(1:max_time, cwnd_reno, 'b-', 'LineWidth', 1.4);
title('TCP Reno — cwnd Evolution'); xlabel('Time'); ylabel('cwnd'); grid on;

subplot(3,1,3);
plot(1:max_time, cwnd_newreno, 'g-', 'LineWidth', 1.4);
title('TCP New Reno — cwnd Evolution'); xlabel('Time'); ylabel('cwnd'); grid on;

saveas(gcf, 'individual_cwnd_subplots.png');

%print output
fprintf('\n PERFORMANCE SUMMARY (Loss=5%%, RTT=100ms)\n');
fprintf('%-20s %-15s %-20s %-15s\n','Algorithm','Throughput','Retransmissions','Recovery Time');
fprintf('%-20s %-15.4f %-20d %-15d\n','TCP Tahoe',   tp_t, rx_t, rec_t);
fprintf('%-20s %-15.4f %-20d %-15d\n','TCP Reno',    tp_r, rx_r, rec_r);
fprintf('%-20s %-15.4f %-20d %-15d\n','TCP New Reno',tp_n, rx_n, rec_n);



