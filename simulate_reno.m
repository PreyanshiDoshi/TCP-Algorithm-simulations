function [cwnd_log, throughput, retx_count, recovery_time] = simulate_reno(loss_prob, rtt, bandwidth, max_time)
cwnd = 1;
ssthresh = 64;
cwnd_log = zeros(1, max_time);
retx_count = 0;
total_data = 0;
recovery_time = 0;
dup_ack_count = 0;
in_recovery = false;
recovery_start = 0;

for t = 1:max_time
    cwnd_log(t) = cwnd;
    
    lost = rand() < loss_prob;
    timeout = rand() < (loss_prob * 0.3);  % Timeouts are less frequent
    
    if timeout
        retx_count = retx_count + 1;
        ssthresh = max(floor(cwnd / 2), 1);
        cwnd = 1;
        dup_ack_count = 0;
        if ~in_recovery
            in_recovery = true;
            recovery_start = t;
        end
    elseif lost
        dup_ack_count = dup_ack_count + 1;
        if dup_ack_count >= 3
            retx_count = retx_count + 1;
            ssthresh = max(floor(cwnd / 2), 1);
            cwnd = ssthresh;  % Reno: set to ssthresh (not 1)
            dup_ack_count = 0;
            if ~in_recovery
                in_recovery = true;
                recovery_start = t;
            end
        end
    else
        dup_ack_count = 0;
        if in_recovery
            recovery_time = recovery_time + (t - recovery_start);
            in_recovery = false;
        end
        total_data = total_data + min(cwnd, bandwidth);
        
        if cwnd < ssthresh
            cwnd = cwnd * 2;
        else
            cwnd = cwnd + 1;
        end
        cwnd = min(cwnd, bandwidth);
    end
end

throughput = total_data / (max_time * rtt);
end