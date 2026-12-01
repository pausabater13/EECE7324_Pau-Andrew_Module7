function x = iqModulation(s, fc, Fs)
    %IQMODULATION Generates the samples of the modulated RF signal.
    %
    % Input:
    %   s     Complex baseband samples.
    %   fc    Carrier frequency (RF or IF).
    %   Fs    Sampling frequency.
    %
    % Output:
    %   x     Samples of the IF signal.

    n = (0 : numel(s) - 1).';                 % Sample vector.
    x = real(s .* exp(1j * 2 * pi * fc * n / Fs)); % IQ modulation.
end
