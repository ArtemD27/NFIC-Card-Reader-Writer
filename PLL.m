function [bits, idx] = PLL(nrz, Tb, a)

%Inputs:
%nrz      -    and array NRZ signal samples 
%Tb       -    the length of symbol in samples
%a        -    0<a<1 nudge factor. Lower is faster

%Outputs:
%bits     -    array of decoded bits based on sign
%idx      -    array sorting the index of sampling locations

N = length(nrz);
Nmax = ceil(N/Tb) + 1;

bits = zeros(Nmax, 1);
idx = zeros(Nmax, 1);
k = 0;

counter = int16(0);

for n = 2:N
    if sign(nrz(n)) ~= sign(nrz(n-1))
        counter = int16(double(counter) * a);
    end

    [counter, overflow] = incInt16(counter, Tb);

    if overflow
        k = k + 1;
        bits(k) = nrz(n) > 0;
        idx(k)  = n;
    end
end

bits = bits(1:k);
idx  = idx(1:k);
end