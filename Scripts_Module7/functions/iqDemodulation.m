function r = iqDemodulation(y, fc, Fs, B)
    %IQDEMODULATION Generates the samples of the baseband signal.
    %
    % Input:
    %   y     Samples of the (RF or IF) signal.
    %   fc    Carrier frequency (RF or IF).
    %   Fs    Sampling frequency.
    %   B     Passband bandwidth.
    %
    % Output:
    %   r     Complex baseband samples.

    n = (0 : numel(y) - 1).';         % Sample vector.
    B = B / (Fs/2);                   % One-sided cutoff = B (2x the band edge B/2): margin against edge distortion.
                                      % Normalized to Fs/2. The FFT (null-bin discarding) removes the remaining out-of-band noise.
    r = lowpass(2 * y .* exp(-1j * 2 * pi * fc * n / Fs), B); % IQ demodulation.
end
