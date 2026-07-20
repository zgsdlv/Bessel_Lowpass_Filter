%% Bessel high-pass + low-pass cascade: signed Q31 coefficient generator
%
% Designs:
%   1. 8th-order Bessel high-pass filter at 50 kHz
%   2. 8th-order Bessel low-pass filter at 75 kHz
%
% The two filters produce eight second-order sections in total. Their
% combined gain is applied to the numerator of the first section. Every SOS
% coefficient is divided by two before Q31 quantization. The C processing
% loop must therefore compensate with a 30-bit shift instead of the normal
% 31-bit Q31 shift.
%
% Output SOS column order:
%   {b0, b1, b2, a0, a1, a2}
%
% Negative coefficients are written as signed decimal int32_t constants,
% so the C code does not need to reinterpret hexadecimal bit patterns.

clear;
clc;

%% System specifications
fs = 500000;          % Sampling frequency (Hz)
order = 8;            % Order of each Bessel filter
fc_highpass = 50000;  % High-pass cutoff frequency (Hz)
fc_lowpass = 75000;   % Low-pass cutoff frequency (Hz)

wc_hp_rad = 2 * pi * fc_highpass;
wc_lp_rad = 2 * pi * fc_lowpass;

%% Design the 8th-order high-pass Bessel filter
[z_hp, p_hp, k_hp] = besselap(order);
[A_hp, B_hp, C_hp, D_hp] = zp2ss(z_hp, p_hp, k_hp);
[A_hp, B_hp, C_hp, D_hp] = ...
    lp2hp(A_hp, B_hp, C_hp, D_hp, wc_hp_rad);
[Ad_hp, Bd_hp, Cd_hp, Dd_hp] = ...
    bilinear(A_hp, B_hp, C_hp, D_hp, fs);
[sos_hp, gain_hp] = ss2sos(Ad_hp, Bd_hp, Cd_hp, Dd_hp);

%% Design the 8th-order low-pass Bessel filter
[z_lp, p_lp, k_lp] = besselap(order);
[A_lp, B_lp, C_lp, D_lp] = zp2ss(z_lp, p_lp, k_lp);
[A_lp, B_lp, C_lp, D_lp] = ...
    lp2lp(A_lp, B_lp, C_lp, D_lp, wc_lp_rad);
[Ad_lp, Bd_lp, Cd_lp, Dd_lp] = ...
    bilinear(A_lp, B_lp, C_lp, D_lp, fs);
[sos_lp, gain_lp] = ss2sos(Ad_lp, Bd_lp, Cd_lp, Dd_lp);

%% Combine the filters into one eight-biquad cascade
master_sos = [sos_hp; sos_lp];
master_gain = gain_hp * gain_lp;

% Apply the complete cascade gain to the first section's numerator.
master_sos(1, 1:3) = master_sos(1, 1:3) * master_gain;

%% Prescale and quantize to signed Q31
coefficient_scale = 0.5;
q31_scale = 2^31;
q31_min = -2^31;
q31_max = 2^31 - 1;

scaled_sos = master_sos * coefficient_scale;
quantized_sos = round(scaled_sos * q31_scale);
quantized_sos = max(min(quantized_sos, q31_max), q31_min);
quantized_sos = int64(quantized_sos);

%% Display the floating-point and quantized coefficients
fprintf('Floating-point SOS coefficients after division by two:\n');
disp(scaled_sos);

fprintf('Signed Q31 SOS coefficients:\n');
disp(quantized_sos);

%% Write a C-ready header
script_directory = fileparts(mfilename('fullpath'));
header_path = fullfile(script_directory, 'biquads_q31_generated.h');
fid = fopen(header_path, 'w');

if fid == -1
    error('Could not create output header: %s', header_path);
end

cleanup_file = onCleanup(@() fclose(fid));

fprintf(fid, '#ifndef BIQUADS_Q31_GENERATED_H\n');
fprintf(fid, '#define BIQUADS_Q31_GENERATED_H\n\n');
fprintf(fid, '#include <stdint.h>\n\n');
fprintf(fid, '/* Column order: b0, b1, b2, a0, a1, a2 */\n');
fprintf(fid, '/* Coefficients are Q1.31 values pre-divided by two. */\n');
fprintf(fid, 'static const int32_t biquads_q31[8][6] = {\n');

for row = 1:size(quantized_sos, 1)
    fprintf(fid, '    {');

    for column = 1:size(quantized_sos, 2)
        write_int32_constant(fid, quantized_sos(row, column));

        if column < size(quantized_sos, 2)
            fprintf(fid, ', ');
        end
    end

    if row < size(quantized_sos, 1)
        fprintf(fid, '},\n');
    else
        fprintf(fid, '}\n');
    end
end

fprintf(fid, '};\n\n');
fprintf(fid, '#endif\n');

fprintf('Generated C header:\n%s\n', header_path);

%% Local helper
function write_int32_constant(fid, value)
    if value == -2147483648
        % Avoid a non-portable unsuffixed -2147483648 C literal.
        fprintf(fid, '(-INT32_C(2147483647) - 1)');
    else
        fprintf(fid, 'INT32_C(%d)', value);
    end
end
