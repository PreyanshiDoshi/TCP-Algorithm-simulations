function [cwnd_log, throughput, retx_count, recovery_time] = simulate_newreno(loss_prob, rtt, bandwidth, max_time)
cwnd = 1;
ssthresh = 64;
cwnd_log = zeros(1, max_time);
retx_count = 0;
total_data = 0;
recovery_time = 0;
dup_ack_count = 0;
in_fast_recovery = false;
recovery_start = 0;
partial_ack_count = 0;

for t = 1:max_time
    cwnd_log(t) = cwnd;
    
    lost = rand() < loss_prob;
    timeout = rand() < (loss_prob * 0.2);
    
    if timeout
        retx_count = retx_count + 1;
        ssthresh = max(floor(cwnd / 2), 1);
        cwnd = 1;
        dup_ack_count = 0;
        in_fast_recovery = false;
        partial_ack_count = 0;
        if ~in_fast_recovery
            recovery_start = t;
        end
    elseif lost
        if in_fast_recovery
            % Partial ACK: another packet lost in same window
            partial_ack_count = partial_ack_count + 1;
            cwnd = cwnd - 1 + 1;  % Inflate by 1 for each partial ACK
            retx_count = retx_count + 1;
        else
            dup_ack_count = dup_ack_count + 1;
            if dup_ack_count >= 3
                retx_count = retx_count + 1;
                ssthresh = max(floor(cwnd / 2), 1);
                cwnd = ssthresh + 3;  % New Reno: inflate
                in_fast_recovery = true;
                recovery_start = t;
                dup_ack_count = 0;
            end
        end
    else
        if in_fast_recovery
            if partial_ack_count == 0
                % Full ACK received — exit fast recovery
                cwnd = ssthresh;
                recovery_time = recovery_time + (t - recovery_start);
                in_fast_recovery = false;
            else
                partial_ack_count = partial_ack_count - 1;
            end
        else
            dup_ack_count = 0;
            total_data = total_data + min(cwnd, bandwidth);
            
            if cwnd < ssthresh
                cwnd = cwnd * 2;
            else
                cwnd = cwnd + 1;
            end
            cwnd = min(cwnd, bandwidth);
        end
    end
end

throughput = total_data / (max_time * rtt);
end