function app()

    %Parameters
    P.f_0 = 1;
    P.Fs = 2400000;
    P.gain = 20;
    P.M_dec = 20;
    P.Fs_d = P.Fs/P.M_dec;
    P.Bitrate = 2500;
    P.fc = 125000;
    P.Tb = P.Fs_d/P.Bitrate;
    P.f_Mark = 12500;
    P.f_Space = 15625;
    P.a = 0.75;

    P.MIN_HITS = 2;

    %Filters
    %Two hanning window filters, one for Marks
    %and one for Spaces
    n = (0:P.Tb-1).';
    w = hanning(P.Tb);
    P.h_mark  = w .* exp(1j*2*pi*P.f_Mark *n/P.Fs_d);
    P.h_space = w .* exp(1j*2*pi*P.f_Space*n/P.Fs_d);
    [P.b_hp, P.a_hp] = butter(1, 10/(P.Fs_d/2), 'high');

    sound = [sin(1:.6:400), sin(1:.7:400), sin(1:.4:400)];

    %FSM states
    NO_CARD = 0;
    CARD_PRESENT = 1;

    state = NO_CARD;
    last_card = [];

    disp('Card reader running. Present a card...');

    while true
        y = Read_RTLSDR(P.f_0, P.Fs, 1e5, 96, P.gain);

        [card, p] = decode_capture(y, P);

        switch state
            case NO_CARD
                if ~isempty(card)
                    show_card(card, p, sound);
                    last_card = card;
                    state = CARD_PRESENT;
                end

            case CARD_PRESENT
                if isempty(card)
                    disp('Card removed.');
                    disp(' ');
                    last_card = [];
                    state = NO_CARD;
                elseif ~isequal(card, last_card)
                    show_card(card, p, sound);
                    last_card = card;
                end
        end
    end
end


function [card, p] = decode_capture(y, P) %runs all recieving stuff

    card = [];
    p = 0;

    y = y(:);
    t = (0:length(y)-1).' / P.Fs;
    y_d = y .* exp(-1j*2*pi*P.fc*t);

    y_dec = decimate(y_d, P.M_dec);

    y_m = abs(fftfilt(P.h_mark, y_dec));
    y_s = abs(fftfilt(P.h_space, y_dec));

    y_out = y_m - y_s;
    y_outf = filter(P.b_hp, P.a_hp, y_out);

    [bits, ~] = PLL(y_outf, P.Tb, P.a);

    idx_p = find_packets(bits);
    if isempty(idx_p)
        return;
    end

    %Manchester Decoding and Verification
    %verify_packet() completes a parity check and
    %returns if it is 35 or 26 bit and valid
    keys = {};
    types = [];
    for k = 1:length(idx_p)
        packet = bits(idx_p(k):idx_p(k)+95);
        first = packet(9:2:end);
        second = packet(10:2:end);

        if any(first == second)
            continue;
        end

        packet_data = (first - second) > 0;
        pk = verify_packet(packet_data);
        if pk
            keys{end+1} = char(double(packet_data(:)') + '0');
            types(end+1) = pk;
        end
    end

    if isempty(keys)
        return;
    end

    [u, ~, ic] = unique(keys);
    counts = accumarray(ic(:), 1);
    [best, i] = max(counts);

    if best >= P.MIN_HITS
        card = u{i} - '0';
        p = types(find(ic == i, 1));
    end
end


function show_card(packet_data, p, sound) %logic for outputting data

    soundsc(sound, 22050);

    packet_t = reshape(packet_data, [4,11])';
    packet_c = char(packet_t + '0');
    packet_d = bin2dec(packet_c);
    packet_hex = dec2hex(packet_d);

    disp(['--- Card detected ---']);

    if p == 35
        ID_t = reshape(packet_data(12:43), [4,8])';
        ID_c = char(ID_t + '0');
        ID_d = bin2dec(ID_c);
        ID_h = dec2hex(ID_d);
        fprintf('35bit Hex: 0x%s\n', packet_hex');
        fprintf('Facility: %d, Card Code: %d\n', hex2dec(ID_h(1:3)'), hex2dec(ID_h(4:8)'));

    elseif p == 26
        ID_t = reshape(packet_data(20:43), [4,6])';
        ID_c = char(ID_t + '0');
        ID_d = bin2dec(ID_c);
        ID_h = dec2hex(ID_d);
        fprintf('26bit Hex: 0x%s\n', packet_hex');
        fprintf('Facility: %d, Card Code: %d\n', hex2dec(ID_h(1:2)'), hex2dec(ID_h(3:6)'));
    end
    disp(' ');
end