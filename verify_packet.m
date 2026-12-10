function p = verify_packet(packet_data)
%will return p=35, if a 35bit format and parity checks pass

%will return p=26, if a 26bit format and parity checks pass

%will return p=0 if the format does not match or parity fails. 

d = double(packet_data(:)).';
p = 0;

if length(d) ~= 44
    return;
end

hdr26 = [0 0 0 0 0 0 1 0 0 0 0 0 0 0 0 0 0 1];
hdr35 = [0 0 0 0 0 0 1 0 1];

if isequal(d(1:18), hdr26) %26 bit format

    b = d(19:44);
    even_ok = mod(sum(b(1:13)),  2) == 0;
    odd_ok = mod(sum(b(14:26)), 2) == 1;
    if even_ok && odd_ok
        p = 26;
    end

elseif isequal(d(1:9), hdr35) %35 bit format
    b = d(10:44);

    idx2  = [2 3 4 6 7 9 10 12 13 15 16 18 19 21 22 24 25 27 28 30 31 33 34];
    idx35 = [2 3 5 6 8 9 11 12 14 15 17 18 20 21 23 24 26 27 29 30 32 33 35];

    p2_ok = mod(sum(b(idx2)),  2) == 0;
    p35_ok = mod(sum(b(idx35)), 2) == 1;
    p1_ok = mod(sum(b(1:35)),  2) == 1;
    
    if p2_ok && p35_ok && p1_ok
        p = 35;
    end
end
end