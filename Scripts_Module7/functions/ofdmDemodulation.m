function symbols = ofdmDemodulation(rOFDM, nFFT, nOFDMsymbols, nCP, osf)
    %OFDMDEMODULATION Performs OFDM demodulation on the input signal.
    %
    % Input:
    %   rOFDM           Complex baseband OFDM signal.
    %   nFFT            Number of subcarriers (FFT length).
    %   nOFDMsymbols    Number of OFDM symbols.
    %   nCP             Cyclic prefix length.
    %   osf             Oversampling factor.
    %
    % Output:
    %   symbols         Complex-valued symbols.

    nFFTosf = nFFT * osf;
    nCPosf = nCP * osf;

    % Serial-to-Parallel Converter (S/P).
    %B5%%%%%
    ofdmGridTimeCP = reshape(rOFDM, nFFTosf + nCPosf, nOFDMsymbols);
    %B5%%%%%

    % Remove cyclic prefix.
    %B6%%%%%
    ofdmGridTime = ofdmGridTimeCP(nCPosf + 1 : end, :);
    %B6%%%%%

    % Perform FFT.
    %B7%%%%%
    x = fft(ofdmGridTime, [], 1);
    %B7%%%%%
    ofdmGridFreqOversampled = fftshift(x, 1);

    % Downsampling is achieved by removing the null subcarriers.
    %B8%%%%%
    ofdmGridFreqDCNull = ofdmGridFreqOversampled(nFFTosf/2 + 1 + (-nFFT/2 : nFFT/2 - 1), :);
    %B8%%%%%

    % Remove DC null.
    %B9%%%%%
    symbols = ofdmGridFreqDCNull([1 : nFFT/2, nFFT/2 + 2 : nFFT], :);
    %B9%%%%%

end
