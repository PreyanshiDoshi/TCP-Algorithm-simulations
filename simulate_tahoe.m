function [cwnd_log, throughput, retx_count, recovery_time] = simulate_tahoe(loss_prob, rtt, bandwidth, max_time)
cwnd = 1;
ssthresh = 64;
cwnd_log = zeros(1, max_time);
retx_count = 0;
total_data = 0;
recovery_time = 0;
in_recovery = false;
recovery_start = 0;

for t = 1:max_time
    cwnd_log(t) = cwnd;
    
    %simulating  packet loss
    lost = rand() < loss_prob;
    
    if lost
        retx_count = retx_count + 1;
        ssthresh = max(floor(cwnd / 2), 1);
        cwnd = 1;  % Tahoe always resets to 1
        if ~in_recovery
            in_recovery = true;
            recovery_start = t;
        end
    else
        if in_recovery
            recovery_time = recovery_time + (t - recovery_start);
            in_recovery = false;
        end
        total_data = total_data + min(cwnd, bandwidth);
        
        % Slow start or congestion avoidance
        if cwnd < ssthresh
            cwnd = cwnd * 2;  % Slow start: exponential
        else
            cwnd = cwnd + 1;  % Congestion avoidance: linear
        end
        cwnd = min(cwnd, bandwidth);
    end
end

throughput = total_data / (max_time * rtt);
end