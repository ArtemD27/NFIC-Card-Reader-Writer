function idx_p = find_packets(bits)

% Input: bits - array of bits
% Outputs: idx - array of indexes pointing to the beginning of each packet
% function will look for the preamble 0x1D 0b00011101 in the array of bits
% and will index their position in the array. 

preamble = [0 0 0 1 1 1 0 1];
L = length(preamble);
Np = 96;

b = 2*double(bits(:)) - 1;
p = 2*preamble(:) - 1;

c = filter(flipud(p), 1, b);

n_end = find(c == L);
idx_p = n_end - L + 1;

idx_p = idx_p(idx_p + Np - 1 <= length(bits));
end